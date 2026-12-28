import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../data/published.dart';
import '../domain/config.dart';

/// Longer tafsirs the reader chose to download. One file per work; it counts
/// only once its SHA-256 is the one the app expects.
class TafsirState {
  const TafsirState({this.ready = false, this.done = const {}, this.active = const {}, this.failed = const {}});
  final bool ready;
  final Set<String> done, failed; // source ids
  final Map<String, double> active;
  TafsirState copyWith({bool? ready, Set<String>? done, Map<String, double>? active, Set<String>? failed}) =>
      TafsirState(ready: ready ?? this.ready, done: done ?? this.done, active: active ?? this.active, failed: failed ?? this.failed);
}

/// Overridden in tests.
final tafsirFolderProvider = FutureProvider<Directory>((_) async => Directory(p.join((await getApplicationSupportDirectory()).path, 'tafsirs'))..createSync(recursive: true));
final tafsirClientProvider = Provider<http.Client>((ref) {
  final c = http.Client();
  ref.onDispose(c.close);
  return c;
});
final tafsirBaseProvider = Provider<String>((_) => ContentConfig.packBase);

class TafsirStore extends Notifier<TafsirState> {
  final _stop = <String>{};

  @override
  TafsirState build() {
    unawaited(_look());
    return const TafsirState();
  }

  Future<File> _file(TafsirWork w) async => File(p.join((await ref.read(tafsirFolderProvider.future)).path, w.file));

  Future<void> _look() async {
    try {
      final works = (await ref.watch(sourcesProvider.future)).works;
      final done = {for (final w in works) if ((await _file(w)).existsSync()) w.source};
      if (ref.mounted) state = state.copyWith(ready: true, done: done);
    } on Object {
      if (ref.mounted) state = state.copyWith(ready: true);
    }
  }

  Future<void> download(TafsirWork w) async {
    if (state.active.containsKey(w.source)) return;
    _stop.remove(w.source);
    state = state.copyWith(active: {...state.active, w.source: 0}, failed: {...state.failed}..remove(w.source));
    final f = await _file(w), part = File('${f.path}.part');
    var ok = false;
    try {
      final r = await ref.read(tafsirClientProvider).send(http.Request('GET', Uri.parse('${ref.read(tafsirBaseProvider)}/${w.file}'))).timeout(ContentConfig.timeout);
      if (r.statusCode == 200) {
        final out = part.openWrite();
        var n = 0, shown = 0;
        await for (final chunk in r.stream.timeout(ContentConfig.timeout)) {
          if (_stop.contains(w.source) || (n += chunk.length) > w.bytes) break;
          out.add(chunk);
          final pc = n * 100 ~/ w.bytes;
          if (pc != shown && ref.mounted) {
            shown = pc;
            state = state.copyWith(active: {...state.active, w.source: n / w.bytes});
          }
        }
        await out.close();
        ok = n == w.bytes && '${await sha256.bind(part.openRead()).first}' == w.sha256;
      }
      if (ok) {
        part.renameSync(f.path);
        // an older edition of the same work
        for (final o in f.parent.listSync().whereType<File>()) {
          if (p.basename(o.path).startsWith('${w.source}-') && o.path != f.path) o.deleteSync();
        }
      }
    } on Object {
      ok = false;
    }
    if (part.existsSync()) part.deleteSync();
    if (!ref.mounted) return;
    final stopped = _stop.remove(w.source);
    state = state.copyWith(
      active: {...state.active}..remove(w.source),
      done: ok ? {...state.done, w.source} : null,
      failed: !ok && !stopped ? {...state.failed, w.source} : null,
    );
  }

  void cancel(TafsirWork w) => _stop.add(w.source);

  Future<void> remove(TafsirWork w) async {
    final f = await _file(w);
    if (f.existsSync()) f.deleteSync();
    state = state.copyWith(done: {...state.done}..remove(w.source));
  }
}

final tafsirProvider = NotifierProvider<TafsirStore, TafsirState>(TafsirStore.new);

/// One surah of a downloaded work, by ayah - 1. The file is read in part only.
Future<List<String?>> readTafsir(File f, int surah) async {
  final r = await f.open();
  try {
    final head = await r.read(16384), nl = head.indexOf(10);
    final [int from, int n] = ((jsonDecode(utf8.decode(head.sublist(0, nl))) as Map)['parts'] as List)[surah - 1] as List;
    await r.setPosition(nl + 1 + from);
    return (jsonDecode(utf8.decode(gzip.decode(await r.read(n)))) as List).cast<String?>();
  } finally {
    await r.close();
  }
}

final tafsirTextsProvider = FutureProvider.autoDispose.family<List<SourceText?>, ({String source, int surah})>((ref, k) async {
  if (!ref.watch(tafsirProvider.select((s) => s.done.contains(k.source)))) return const [];
  final src = await ref.watch(sourcesProvider.future);
  final w = src.works.firstWhere((w) => w.source == k.source);
  final texts = await readTafsir(File(p.join((await ref.watch(tafsirFolderProvider.future)).path, w.file)), k.surah);
  return [for (final (i, t) in texts.indexed) src.text(k.source, '${k.surah}:${i + 1}', t)];
});
