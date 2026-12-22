import 'dart:async';
import 'dart:io';

import 'package:audio_service/audio_service.dart';
import 'package:audio_session/audio_session.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/quran.dart';
import '../data/settings.dart';
import '../domain/audio/timings.dart';
import '../domain/config.dart';
import '../domain/srs.dart';
import 'feedback.dart';

String _nnn(int n) => n.toString().padLeft(3, '0');
String clipName(AyahRef r) => '${_nnn(r.surah)}${_nnn(r.ayah)}.mp3';

/// Source of recitations. Swap this one class to change the provider.
Uri clipUrl(String reciter, AyahRef r) => Uri.parse('https://everyayah.com/data/$reciter/${clipName(r)}');

enum PlayMode { none, lesson, read }

@immutable
class Playback {
  const Playback({this.mode = PlayMode.none, this.ref, this.word = -1, this.playing = false, this.loading = false, this.failed = false, this.repeat = 0, this.repeats = 1, this.range, this.sleepAt, this.waiting = false, this.surahEnd = false});
  final PlayMode mode;
  final AyahRef? ref;

  /// Word being recited, -1 when unknown.
  final int word;
  final bool playing, loading, failed;
  final int repeat, repeats;

  /// Loop range in words, inclusive.
  final (int, int)? range;
  final DateTime? sleepAt;

  /// Silent pause between two repeats.
  final bool waiting;

  /// Sleep timer set to the end of the surah.
  final bool surahEnd;
  bool get active => mode != PlayMode.none && (playing || loading || waiting);
  bool isOn(AyahRef r) => mode != PlayMode.none && ref == r;

  Playback copyWith({PlayMode? mode, AyahRef? ref, int? word, bool? playing, bool? loading, bool? failed, int? repeat, int? repeats, (int, int)? Function()? range, DateTime? Function()? sleepAt, bool? waiting, bool? surahEnd}) => Playback(
    mode: mode ?? this.mode, ref: ref ?? this.ref, word: word ?? this.word, playing: playing ?? this.playing, loading: loading ?? this.loading,
    failed: failed ?? this.failed, repeat: repeat ?? this.repeat, repeats: repeats ?? this.repeats, range: range == null ? this.range : range(),
    sleepAt: sleepAt == null ? this.sleepAt : sleepAt(), waiting: waiting ?? this.waiting, surahEnd: surahEnd ?? this.surahEnd,
  );
}

/// Lock-screen and headset controls, forwarded to [Recitation].
class BayanAudioHandler extends BaseAudioHandler with SeekHandler {
  Recitation? target;
  @override
  Future<void> play() async => target?.resume();
  @override
  Future<void> pause() async => target?.pause();
  @override
  Future<void> stop() async => target?.stop();
  @override
  Future<void> skipToNext() async => target?.skip(1);
  @override
  Future<void> skipToPrevious() async => target?.skip(-1);
}

/// Null in tests and when the platform service is missing.
final audioHandlerProvider = Provider<BayanAudioHandler?>((_) => null);
final audioFolderProvider = Provider<String>((_) => '');

Future<(BayanAudioHandler, String)> initAudio() async {
  final session = await AudioSession.instance;
  await session.configure(const AudioSessionConfiguration.speech());
  final h = await AudioService.init(
    builder: BayanAudioHandler.new,
    config: const AudioServiceConfig(androidNotificationChannelId: 'app.bayan.bayan.audio', androidNotificationChannelName: 'Recitation', androidNotificationOngoing: true),
  );
  final dir = p.join((await getApplicationSupportDirectory()).path, 'audio');
  return (h, dir);
}

/// "1×", "0.75×", kept left to right inside Arabic.
String speedLabel(double x) => '\u2066${x == x.roundToDouble() ? x.toInt() : x}×\u2069';

final recitationProvider = NotifierProvider<Recitation, Playback>(Recitation.new);

class Recitation extends Notifier<Playback> {
  AudioPlayer? _p;
  final _subs = <StreamSubscription<Object?>>[];
  List<AyahRef> _queue = const [];
  Map<int, WordTimings> _timings = const {};
  int _timingSurah = 0;
  String _timingReciter = '';
  Timer? _gap, _sleep;
  int _generation = 0;
  double _gapFactor = 1;

  @override
  Playback build() {
    ref.watch(audioHandlerProvider)?.target = this;
    ref.onDispose(() {
      _gap?.cancel();
      _sleep?.cancel();
      for (final s in _subs) {
        s.cancel();
      }
      _p?.dispose();
    });
    listenSelf((_, s) {
      Feel.reciting = s.active;
      _publish(s);
    });
    return const Playback();
  }

  String get _reciter => ref.read(settingsProvider)(Prefs.reciter);

  AudioPlayer _player() {
    if (_p case final x?) return x;
    final x = _p = AudioPlayer();
    _subs
      ..add(x.createPositionStream(minPeriod: const Duration(milliseconds: 40), maxPeriod: const Duration(milliseconds: 80)).listen(_onPosition))
      ..add(x.currentIndexStream.listen(_onIndex))
      ..add(x.playerStateStream.listen(_onState))
      ..add(x.errorStream.listen((_) => _fail()));
    return x;
  }

  AudioSource _source(AyahRef r) {
    final f = File(p.join(ref.read(audioFolderProvider), _reciter, clipName(r)));
    return f.existsSync() ? AudioSource.file(f.path) : AudioSource.uri(clipUrl(_reciter, r));
  }

  Future<void> _loadTimings(int surah) async {
    if (_timingSurah == surah && _timingReciter == _reciter) return;
    _timings = const {};
    _timingSurah = surah;
    _timingReciter = _reciter;
    _timings = await ref.read(timingsProvider((reciter: _reciter, surah: surah)).future);
  }

  WordTimings? get _now => state.ref?.surah == _timingSurah ? _timings[state.ref?.ayah] : null;
  bool hasTimings(AyahRef r) => r.surah == _timingSurah && _timings.containsKey(r.ayah);

  /// One ayah, repeated. [repeats] 0 is endless.
  Future<void> playAyah(AyahRef r, {int repeats = 1, double speed = 1, double gap = 0, (int, int)? range, int? fromWord}) async {
    final g = ++_generation;
    _gap?.cancel();
    _queue = [r];
    _gapFactor = gap;
    state = Playback(mode: PlayMode.lesson, ref: r, loading: true, repeats: repeats, range: range);
    try {
      await _loadTimings(r.surah);
      final x = _player();
      final start = _now == null ? null : (range != null ? _now!.start(range.$1) : (fromWord != null ? _now!.start(fromWord) : null));
      await x.setAudioSource(_source(r), initialPosition: start);
      if (g != _generation) return;
      await x.setSpeed(speed);
      unawaited(x.play());
    } on Object {
      if (g == _generation) _fail();
    }
  }

  /// Continuous recitation from [r] to the end of its surah, then onwards.
  Future<void> playFrom(AyahRef r) async {
    final g = ++_generation;
    _gap?.cancel();
    final q = ref.read(quranProvider);
    _queue = [for (var a = r.ayah; a <= q.surah(r.surah).count; a++) (surah: r.surah, ayah: a)];
    state = Playback(mode: PlayMode.read, ref: r, loading: true, sleepAt: state.sleepAt, surahEnd: state.surahEnd);
    try {
      await _loadTimings(r.surah);
      final x = _player();
      await x.setSpeed(1);
      await x.setAudioSources([for (final a in _queue) _source(a)]);
      if (g != _generation) return;
      unawaited(x.play());
    } on Object {
      if (g == _generation) _fail();
    }
  }

  void _fail() {
    _gap?.cancel();
    state = state.copyWith(playing: false, loading: false, failed: true, waiting: false, word: -1);
  }

  void _onIndex(int? i) {
    if (state.mode != PlayMode.read || i == null || i >= _queue.length) return;
    if (state.ref != _queue[i]) state = state.copyWith(ref: _queue[i], word: -1);
  }

  void _onPosition(Duration d) {
    if (state.mode == PlayMode.none || !state.playing) return;
    final t = _now;
    if (t == null) return;
    if (state.range case final range? when d >= t.end(range.$2)) {
      unawaited(_nextRepeat());
      return;
    }
    final w = t.wordAt(d.inMilliseconds);
    if (w != state.word) state = state.copyWith(word: w);
  }

  void _onState(PlayerState s) {
    if (state.mode == PlayMode.none || state.failed) return;
    if (s.processingState == ProcessingState.completed) {
      if (state.mode == PlayMode.lesson) {
        if (!state.waiting) unawaited(_nextRepeat());
      } else {
        _surahFinished();
      }
      return;
    }
    final loading = s.processingState == ProcessingState.loading || s.processingState == ProcessingState.buffering;
    if (!state.waiting) state = state.copyWith(playing: s.playing && !loading, loading: loading && s.playing);
  }

  Future<void> _nextRepeat() async {
    final x = _p!;
    if (state.waiting) return;
    final next = state.repeat + 1;
    if (!hasNextRepeat(next, state.repeats)) {
      state = state.copyWith(playing: false, word: -1, repeat: next);
      await x.pause();
      await x.seek(Duration.zero);
      state = state.copyWith(mode: PlayMode.none);
      return;
    }
    final g = _generation;
    final t = _now;
    final range = state.range;
    final clip = range != null && t != null ? t.end(range.$2) - t.start(range.$1) : (x.duration ?? Duration.zero);
    state = state.copyWith(waiting: true, playing: false, repeat: next, word: -1);
    await x.pause();
    await x.seek(range != null && t != null ? t.start(range.$1) : Duration.zero);
    _gap = Timer(repeatGap(clip, x.speed, _gapFactor), () {
      if (g != _generation) return;
      state = state.copyWith(waiting: false, playing: true);
      unawaited(x.play());
    });
  }

  void _surahFinished() {
    final last = state.ref!;
    if (state.surahEnd || last.surah >= 114) {
      unawaited(stop());
      return;
    }
    unawaited(playFrom((surah: last.surah + 1, ayah: 1)));
  }

  Future<void> pause() async {
    _gap?.cancel();
    state = state.copyWith(playing: false, waiting: false, loading: false);
    await _p?.pause();
  }

  Future<void> resume() async {
    if (state.mode == PlayMode.none || _p == null) return;
    if (state.failed) {
      final r = state.ref!;
      return state.mode == PlayMode.read ? playFrom(r) : playAyah(r, repeats: state.repeats, gap: _gapFactor, range: state.range);
    }
    unawaited(_p!.play());
  }

  Future<void> toggle() => state.active ? pause() : resume();

  Future<void> stop() async {
    if (!ref.mounted) return;
    _generation++;
    _gap?.cancel();
    _sleep?.cancel();
    state = const Playback();
    await _p?.stop();
  }

  Future<void> skip(int by) async {
    if (state.mode != PlayMode.read || _p == null) return;
    final i = (_p!.currentIndex ?? 0) + by;
    if (i >= 0 && i < _queue.length) {
      await _p!.seek(Duration.zero, index: i);
    } else {
      final r = by > 0 ? ref.read(quranProvider).next(state.ref!) : ref.read(quranProvider).previous(state.ref!);
      if (r != null) await playFrom(r);
    }
  }

  Future<void> seekWord(int word) async {
    if (_now case final t? when _p != null) {
      await _p!.seek(t.start(word), index: _p!.currentIndex);
      unawaited(_p!.play());
    }
  }

  void setSpeed(double v) => unawaited(_p?.setSpeed(v));

  /// Minutes until recitation pauses; 0 clears, -1 means end of the surah.
  void sleepIn(int minutes) {
    _sleep?.cancel();
    if (minutes <= 0) {
      state = state.copyWith(sleepAt: () => null, surahEnd: minutes < 0);
      return;
    }
    state = state.copyWith(sleepAt: () => DateTime.now().add(Duration(minutes: minutes)), surahEnd: false);
    _sleep = Timer(Duration(minutes: minutes), () async {
      final x = _p;
      if (x != null && x.playing) {
        for (var v = 1.0; v > 0; v -= .1) {
          await x.setVolume(v);
          await Future<void>.delayed(const Duration(milliseconds: 250));
        }
        await stop();
        await x.setVolume(1);
      }
    });
  }

  void _publish(Playback s) {
    final h = ref.read(audioHandlerProvider);
    if (h == null) return;
    if (s.mode == PlayMode.none) {
      h.playbackState.add(PlaybackState());
      return;
    }
    final r = s.ref!;
    final ar = ref.read(settingsProvider)(Prefs.locale) == 'ar';
    final name = AudioRules.reciters.firstWhere((x) => x.id == _reciter, orElse: () => AudioRules.reciters.first);
    final item = MediaItem(id: clipName(r), title: '${ref.read(quranProvider).surah(r.surah).name(ar)} ${r.ayah}', artist: ar ? name.nameAr : name.nameEn, duration: _p?.duration);
    if (h.mediaItem.value != item) h.mediaItem.add(item);
    h.playbackState.add(PlaybackState(
      controls: [if (s.mode == PlayMode.read) MediaControl.skipToPrevious, s.active ? MediaControl.pause : MediaControl.play, if (s.mode == PlayMode.read) MediaControl.skipToNext, MediaControl.stop],
      androidCompactActionIndices: s.mode == PlayMode.read ? const [0, 1, 2] : const [0, 1],
      processingState: s.loading ? AudioProcessingState.buffering : AudioProcessingState.ready,
      playing: s.active, updatePosition: _p?.position ?? Duration.zero, speed: _p?.speed ?? 1,
    ));
  }
}

// ---- downloads -----------------------------------------------------------

@immutable
class Downloads {
  const Downloads({this.done = const {}, this.active = const {}, this.failed = const {}});

  /// `reciter/surah` keys.
  final Set<String> done;
  final Map<String, double> active;
  final Set<String> failed;
}

final downloadsProvider = NotifierProvider<DownloadStore, Downloads>(DownloadStore.new);

class DownloadStore extends Notifier<Downloads> {
  static String key(String reciter, int surah) => '$reciter/$surah';
  final _cancelled = <String>{};

  @override
  Downloads build() {
    final dir = Directory(ref.watch(audioFolderProvider));
    final done = <String>{};
    if (dir.path.isNotEmpty && dir.existsSync()) {
      final q = ref.read(quranProvider);
      for (final d in dir.listSync().whereType<Directory>()) {
        final per = <int, int>{};
        for (final f in d.listSync()) {
          final n = p.basename(f.path);
          if (n.endsWith('.mp3')) per.update(int.parse(n.substring(0, 3)), (v) => v + 1, ifAbsent: () => 1);
        }
        for (final e in per.entries) {
          if (e.value >= q.surah(e.key).count) done.add(key(p.basename(d.path), e.key));
        }
      }
    }
    return Downloads(done: done);
  }

  void _set(String k, {double? progress, bool? done, bool failed = false}) {
    final a = {...state.active}..remove(k);
    if (progress != null) a[k] = progress;
    final f = {...state.failed}..remove(k);
    if (failed) f.add(k);
    final d = {...state.done};
    if (done == true) d.add(k);
    if (done == false) d.remove(k);
    state = Downloads(done: d, active: a, failed: f);
  }

  Future<void> download(String reciter, int surah) async {
    final k = key(reciter, surah);
    if (state.active.containsKey(k) || state.done.contains(k)) return;
    _cancelled.remove(k);
    _set(k, progress: 0);
    final n = ref.read(quranProvider).surah(surah).count;
    final dir = Directory(p.join(ref.read(audioFolderProvider), reciter));
    final client = http.Client();
    try {
      await dir.create(recursive: true);
      var finished = 0;
      final todo = [for (var a = 1; a <= n; a++) (surah: surah, ayah: a)];
      Future<void> worker() async {
        while (todo.isNotEmpty && !_cancelled.contains(k)) {
          final r = todo.removeAt(0);
          final f = File(p.join(dir.path, clipName(r)));
          if (!f.existsSync()) {
            final res = await client.get(clipUrl(reciter, r)).timeout(const Duration(seconds: 60));
            if (res.statusCode != 200 || res.bodyBytes.length < 1000) throw HttpException('status ${res.statusCode}');
            final part = File('${f.path}.part');
            await part.writeAsBytes(res.bodyBytes, flush: true);
            await part.rename(f.path);
          }
          _set(k, progress: ++finished / n);
        }
      }

      await Future.wait([for (var i = 0; i < 4; i++) worker()]);
      _cancelled.contains(k) ? _set(k) : _set(k, done: true);
    } on Exception {
      _set(k, failed: true);
    } finally {
      client.close();
    }
  }

  void cancel(String reciter, int surah) => _cancelled.add(key(reciter, surah));

  Future<void> remove(String reciter, int surah) async {
    final dir = Directory(p.join(ref.read(audioFolderProvider), reciter));
    for (var a = 1; a <= ref.read(quranProvider).surah(surah).count; a++) {
      final f = File(p.join(dir.path, clipName((surah: surah, ayah: a))));
      if (f.existsSync()) await f.delete();
    }
    _set(key(reciter, surah), done: false);
  }
}
