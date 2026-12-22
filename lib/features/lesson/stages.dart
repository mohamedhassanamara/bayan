import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:just_audio/just_audio.dart' as ja;
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import '../../data/commentary.dart';
import '../../data/prayer.dart';
import '../../data/quran.dart';
import '../../data/settings.dart';
import '../../design/board.dart';
import '../../design/tokens.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/config.dart';
import '../../domain/prayer/times.dart';
import '../../domain/quran/fading.dart';
import '../../domain/quran/scramble.dart';
import '../../domain/quran/text.dart';
import '../../domain/srs.dart';
import '../../domain/tajweed/tajweed.dart';
import '../../services/audio.dart';
import '../../services/feedback.dart';
import '../../domain/reminders.dart';
import '../../services/reminders.dart';
import '../home/home_screen.dart' show clockText, prayerName;
import '../reminders/reminders_screen.dart' show setReminders;
import 'commentary_view.dart';
import 'draft.dart';
import '../reader/reader_sheets.dart' show ReciterList;
import 'word_sheets.dart';

/// Larger ayahs get smaller tiles, so the board fits the screen.
double boardSize(int words) => words > 24 ? 22 : (words > 12 ? 25 : (words > 8 ? 29 : 34));

class StageTitle extends StatelessWidget {
  const StageTitle(this.title, this.help, {super.key, this.soft});
  final String title, help;

  /// Takes the place of the help line after a wrong tile.
  final String? soft;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 18),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: context.t.titleLarge),
        AnimatedSwitcher(
          duration: context.motion(Motion.base),
          layoutBuilder: (now, before) => Stack(alignment: AlignmentDirectional.topStart, children: [...before, ?now]),
          child: Semantics(key: ValueKey(soft ?? help), liveRegion: soft != null, child: Text(soft ?? help, style: context.t.bodyLarge!.copyWith(color: soft == null ? context.c.inkSoft : context.c.goldInk))),
        ),
      ],
    ),
  );
}

// ---- 1 meaning -------------------------------------------------------------

class MeaningStage extends ConsumerStatefulWidget {
  const MeaningStage({super.key, required this.r});
  final AyahRef r;
  @override
  ConsumerState<MeaningStage> createState() => _MeaningState();
}

class _MeaningState extends ConsumerState<MeaningStage> {
  TajweedSpan? _sel;
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final r = widget.r;
    final q = ref.watch(quranProvider);
    final text = q.text(r);
    final colour = ref.pref(Prefs.tajweed);
    final spans = ref.watch(spansProvider(r.surah)).value?[r.ayah - 1] ?? const <TajweedSpan>[];
    final en = ref.watch(translationProvider).value?[r.surah - 1][r.ayah - 1];
    final play = ref.watch(recitationProvider);
    final info = ref.watch(wordInfoProvider(r.surah)).value?[r.ayah - 1];
    final card = ref.watch(cardProvider((surah: r.surah, ayah: r.ayah))).value;
    final words = coreWords(text);
    final n = words.length;
    final base = verseSizes[ref.pref(Prefs.verseSize).clamp(0, 3)];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Center(
          child: VerseText(
            text,
            size: n > 40 ? math.min(base, 26) : base,
            ayah: r.ayah,
            spans: colour ? spans : const [],
            underline: ref.pref(Prefs.underline),
            selectedSpan: _sel,
            highlightWord: play.isOn(r) && play.word >= 0 ? play.word : null,
            onSpanTap: colour
                ? (s) {
                    setState(() => _sel = s);
                    showRuleSheet(context, r, spans, s, onSelect: (x) => mounted ? setState(() => _sel = x) : null);
                  }
                : null,
            onWordTap: (w) => showWordSheet(context, r, w),
            onWordLongPress: (w) => ref.read(recitationProvider.notifier).playAyah(r, fromWord: w, speed: ref.readPref(Prefs.speed)),
          ),
        ),
        const SizedBox(height: 14),
        Text(en ?? '', style: context.t.bodyLarge!.copyWith(fontSize: 17, height: 1.55), textDirection: TextDirection.ltr),
        const SizedBox(height: 14),
        Pill(l.tajweedColours, icon: colour ? Icons.palette_rounded : Icons.palette_outlined, selected: colour, onTap: () => ref.put(Prefs.tajweed, !colour)),
        if (colour && spans.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 14), child: _Legend(spans)),
        const SizedBox(height: 24),
        CommentaryView(ayah: r),
        SectionTitle(l.wordByWord),
        Directionality(
          textDirection: TextDirection.rtl,
          child: SizedBox(width: double.infinity, child: Wrap(
            spacing: 6,
            runSpacing: 12,
            children: [
              for (var i = 0; i < n; i++)
                Pressable(
                  onTap: () => showWordSheet(context, r, i),
                  onLongPress: () => ref.read(recitationProvider.notifier).playAyah(r, fromWord: i),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 64, maxWidth: 150),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(words[i], style: verseStyle(context, 25)),
                        const SizedBox(height: 4),
                        Text(card?.vocab.where((v) => v.word == i).firstOrNull?.meaning.of(context.isArabic) ?? info?[i].gloss ?? '', textDirection: context.isArabic ? TextDirection.rtl : TextDirection.ltr, textAlign: TextAlign.center, maxLines: 3, overflow: TextOverflow.ellipsis, style: context.t.bodySmall),
                      ],
                    ),
                  ),
                ),
            ],
          )),
        ),
      ],
    );
  }
}

/// The rules coloured in this ayah, the most frequent first.
class _Legend extends ConsumerWidget {
  const _Legend(this.spans);
  final List<TajweedSpan> spans;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final g = ref.watch(tajweedGuideProvider);
    return Wrap(
      spacing: 14,
      children: [
        for (final c in tajweedLegend(spans))
          Pressable(
            onTap: () => context.push('/academy/${c.name}'),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(width: 12, height: 12, decoration: BoxDecoration(color: g.colors[c]!.reading(context.isDark), shape: BoxShape.circle)),
                  const SizedBox(width: 7),
                  Flexible(child: Text(g.colors[c]!.label(context.isArabic), style: context.t.bodySmall)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

// ---- 2 order ---------------------------------------------------------------

class OrderStage extends ConsumerStatefulWidget {
  const OrderStage({super.key, required this.r, required this.d, required this.save});
  final AyahRef r;
  final LessonDraft d;
  final VoidCallback save;
  @override
  ConsumerState<OrderStage> createState() => _OrderState();
}

class _OrderState extends ConsumerState<OrderStage> {
  late final _words = splitWords(ref.read(quranProvider).text(widget.r));
  late final _core = coreWords(ref.read(quranProvider).text(widget.r));
  late final _rounds = planRounds(_words);
  int? _wrong, _hint;
  var _wrongN = 0, _soft = false;
  final _clock = Stopwatch()..start();
  Timer? _advance;

  LessonDraft get d => widget.d;
  Round get _round => _rounds[d.round.clamp(0, _rounds.length - 1)];

  @override
  void dispose() {
    _advance?.cancel();
    super.dispose();
  }

  void _tile(int id) {
    if (d.ordered) return;
    if (d.placed.contains(id)) {
      setState(() => d.placed = d.placed.sublist(0, d.placed.indexOf(id)));
      widget.save();
      return;
    }
    final want = _round.from + d.placed.length;
    // equal words are interchangeable
    if (want <= _round.to && _core[id] == _core[want]) {
      setState(() {
        if (id != want) _swap(id, want);
        d.placed = [...d.placed, want];
        _hint = null;
        _soft = false;
      });
      Feel.play(Sfx.tap);
      Feel.light();
      if (_round.isComplete(d.placed)) _roundDone();
    } else {
      setState(() {
        d.slips++;
        _soft = true;
        _wrong = id;
        _wrongN++;
      });
      Feel.wrong();
    }
    widget.save();
  }

  /// Bank order for this round; swapping two equal tiles keeps the touched one moving.
  late final _banks = {for (var i = 0; i < _rounds.length; i++) i: seededShuffle(_rounds[i].tiles, seedFor(widget.r.surah, widget.r.ayah, i))};
  void _swap(int a, int b) {
    final bank = _banks[d.round]!;
    final i = bank.indexOf(a), j = bank.indexOf(b);
    bank[i] = b;
    bank[j] = a;
  }

  void _roundDone() {
    d.seconds += _clock.elapsed.inSeconds;
    _clock.reset();
    Feel.correct();
    if (d.round < _rounds.length - 1) {
      _advance = Timer(const Duration(milliseconds: 1100), () {
        if (!mounted) return;
        setState(() {
          d.round++;
          d.placed = [];
        });
        widget.save();
      });
    } else {
      d.ordered = true;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final want = _round.from + d.placed.length;
    final complete = _round.isComplete(d.placed);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StageTitle(l.scrambleTitle, _rounds.length > 1 ? context.d(l.roundOf(d.round + 1, _rounds.length)) : l.scrambleHelp, soft: _soft ? l.softWrong : null),
        TileBoard(
          key: ValueKey(d.round),
          size: boardSize(_round.length * 2),
          items: [
            for (final p in d.placed) Slot(p, tile: p),
            if (!complete) Slot(want, active: true),
          ],
          tiles: {for (final t in _round.tiles) t: _core[t]},
          bank: _banks[d.round]!,
          onTile: _tile,
          wrong: _wrong,
          wrongCount: _wrongN,
          hinted: _hint,
          locked: complete,
          good: complete,
          answerMinLines: 2,
        ),
        const SizedBox(height: 14),
        SizedBox(
          height: 48,
          child: AnimatedSwitcher(
            duration: context.motion(Motion.base),
            child: complete
                ? Row(
                    key: const ValueKey('done'),
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check_circle_rounded, color: context.c.progress),
                      const SizedBox(width: 8),
                      Text(l.wellOrdered, style: context.t.titleMedium!.copyWith(color: context.c.progress)),
                    ],
                  )
                : Row(
                    key: const ValueKey('tools'),
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Pill(l.hint, icon: Icons.lightbulb_outline_rounded, onTap: () => setState(() => _hint = want)),
                      const SizedBox(width: 10),
                      Pill(
                        l.clear,
                        icon: Icons.undo_rounded,
                        onTap: () {
                          setState(() => d.placed = []);
                          widget.save();
                        },
                      ),
                    ],
                  ),
          ),
        ),
      ],
    );
  }
}

// ---- 3 memory --------------------------------------------------------------

/// The fading steps. Also used by reviews with a fixed start level.
class MemoryStage extends ConsumerStatefulWidget {
  const MemoryStage({super.key, required this.r, required this.d, required this.save, required this.onDone});
  final AyahRef r;
  final LessonDraft d;
  final VoidCallback save, onDone;
  @override
  ConsumerState<MemoryStage> createState() => _MemoryState();
}

class _MemoryState extends ConsumerState<MemoryStage> {
  late final _words = splitWords(ref.read(quranProvider).text(widget.r));
  LessonDraft get d => widget.d;

  /// Counts restarts, so repeating a level gets a fresh board.
  var _try = 0;
  int get _level => fadingLevels[d.level.clamp(0, 3)];

  void _finished(Rating rating) {
    d.ratings[_level] = rating;
    widget.save();
    if (_level == 100) {
      widget.onDone();
      return;
    }
    setState(() {});
  }

  void _to(int level) {
    setState(() {
      _try++;
      d.level = level;
      d.filled = {};
      d.levelSlips = 0;
    });
    widget.save();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final done = _level < 100 && d.ratings[_level] != null && d.filled.length == hiddenAt(widget.r.surah, widget.r.ayah, _words.length, _level).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StageTitle(_level == 100 ? l.fadingAll : l.fadingTitle, _level == 100 ? l.fadingAllHelp : l.fadingHelp),
        Row(
          children: [
            for (var i = 0; i < 4; i++) ...[
              if (i > 0) const SizedBox(width: 6),
              Expanded(
                child: Column(
                  children: [
                    ProgressBar(i < d.level || (i == d.level && done) ? 1 : (i == d.level ? .5 : 0), height: 6),
                    const SizedBox(height: 4),
                    Text(context.d('${fadingLevels[i]}%'), style: context.t.bodySmall!.copyWith(color: i == d.level ? context.c.ink : null)),
                  ],
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 18),
        AnimatedSwitcher(
          duration: context.motion(Motion.base),
          child: _level == 100
              ? ReciteCard(key: const ValueKey('recite'), r: widget.r, onRate: _finished)
              : FillBoard(
                  key: ValueKey('fill$_level.$_try'),
                  r: widget.r,
                  level: _level,
                  filled: d.filled,
                  slips: d.levelSlips,
                  onChange: (f, s) {
                    d
                      ..filled = f
                      ..levelSlips = s;
                    widget.save();
                  },
                  onDone: (slips) => _finished(slips == 0 ? Rating.good : Rating.hesitant),
                ),
        ),
        const SizedBox(height: 16),
        if (done) ...[BayanButton(l.levelNext, onTap: () => _to(d.level + 1)), const SizedBox(height: 8), BayanButton(l.levelAgain, kind: ButtonKind.text, onTap: () => _to(d.level))] else if (d.level > 0) BayanButton(l.levelBack, kind: ButtonKind.text, onTap: () => _to(d.level - 1)),
      ],
    );
  }
}

class FillBoard extends ConsumerStatefulWidget {
  const FillBoard({super.key, required this.r, required this.level, required this.onDone, this.filled = const {}, this.slips = 0, this.onChange});
  final AyahRef r;
  final int level, slips;
  final Map<int, int> filled;
  final void Function(Map<int, int> filled, int slips)? onChange;
  final ValueChanged<int> onDone;
  @override
  ConsumerState<FillBoard> createState() => _FillState();
}

class _FillState extends ConsumerState<FillBoard> {
  late final _text = ref.read(quranProvider).text(widget.r);
  late final _words = splitWords(_text), _core = coreWords(_text);
  late final _hidden = hiddenAt(widget.r.surah, widget.r.ayah, _words.length, widget.level).toList()..sort();

  /// Long ayahs are filled one section at a time, so the bank stays in view.
  late final _sections = planRounds(_words, max: 14, min: 5);
  late var _filled = {...widget.filled};
  late var _slips = widget.slips;
  int? _active, _wrong;
  var _wrongN = 0;

  int? get _target => _active != null && !_filled.containsKey(_active) ? _active : _hidden.where((h) => !_filled.containsKey(h)).firstOrNull;
  bool get _complete => _filled.length == _hidden.length;
  Round get _section {
    final t = _target;
    return t == null ? _sections.last : _sections.firstWhere((s) => t >= s.from && t <= s.to);
  }

  void _tile(int id) {
    if (_complete) return;
    if (_filled.containsValue(id)) {
      setState(() => _filled = {..._filled}..removeWhere((_, v) => v == id));
      widget.onChange?.call(_filled, _slips);
      return;
    }
    final t = _target!;
    if (_core[id] == _core[t]) {
      setState(() {
        _filled = {..._filled, t: id};
        _active = null;
      });
      Feel.play(Sfx.tap);
      Feel.light();
      widget.onChange?.call(_filled, _slips);
      if (_complete) {
        Feel.correct();
        widget.onDone(_slips);
      }
    } else {
      setState(() {
        _slips++;
        _wrong = id;
        _wrongN++;
      });
      Feel.wrong();
      widget.onChange?.call(_filled, _slips);
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = _section, k = _sections.indexOf(s);
    final mine = [
      for (final h in _hidden)
        if (h >= s.from && h <= s.to) h,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_sections.length > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Text(context.d(context.l.roundOf(k + 1, _sections.length)), style: context.t.bodySmall),
          ),
        TileBoard(
          key: ValueKey(k),
          size: boardSize(s.length),
          items: [for (var i = s.from; i <= s.to; i++) _hidden.contains(i) ? Slot(i, tile: _filled[i], active: _target == i) : FixedWord(_words[i])],
          tiles: {for (final h in mine) h: _core[h]},
          bank: seededShuffle(mine, seedFor(widget.r.surah, widget.r.ayah, widget.level + k)),
          onTile: _tile,
          onSlot: (s) => setState(() => _active = s),
          wrong: _wrong,
          wrongCount: _wrongN,
          locked: _complete,
          good: _complete,
        ),
      ],
    );
  }
}

/// Recite aloud, look, then say honestly how it went.
class ReciteCard extends ConsumerStatefulWidget {
  const ReciteCard({super.key, required this.r, required this.onRate, this.cue});
  final AyahRef r;
  final ValueChanged<Rating> onRate;
  final String? cue;
  @override
  ConsumerState<ReciteCard> createState() => _ReciteState();
}

class _ReciteState extends ConsumerState<ReciteCard> {
  var _shown = false;
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final text = ref.watch(quranProvider).text(widget.r);
    final n = splitWords(text).length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AnimatedSwitcher(
          duration: context.motion(Motion.base),
          child: _shown
              ? VerseText(text, key: const ValueKey('v'), size: n > 24 ? math.min(26, verseSizes[ref.pref(Prefs.verseSize).clamp(0, 3)]) : verseSizes[ref.pref(Prefs.verseSize).clamp(0, 3)], ayah: widget.r.ayah)
              : Directionality(
                  key: const ValueKey('h'),
                  textDirection: TextDirection.rtl,
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 14,
                    alignment: WrapAlignment.center,
                    children: [
                      for (var i = 0; i < n; i++)
                        Container(
                          width: 40.0 + (i * 13 % 30),
                          height: 30,
                          decoration: BoxDecoration(color: context.c.card, borderRadius: BorderRadius.circular(10)),
                        ),
                    ],
                  ),
                ),
        ),
        const SizedBox(height: 26),
        AnimatedSwitcher(
          duration: context.motion(Motion.base),
          child: !_shown
              ? BayanButton(l.showAyah, key: const ValueKey('b'), onTap: () => setState(() => _shown = true))
              : Column(
                  key: const ValueKey('r'),
                  children: [
                    Text(l.howWasIt, style: context.t.titleMedium),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        for (final (rating, label, icon, bg, fg) in [(Rating.missed, l.rateMissed, Icons.spa_outlined, context.c.card, context.c.ink), (Rating.hesitant, l.rateHesitant, Icons.water_drop_outlined, context.c.goldSoft, context.c.goldInk), (Rating.good, l.rateGood, Icons.wb_sunny_outlined, context.c.progressSoft, context.c.progress)]) ...[
                          if (rating != Rating.missed) const SizedBox(width: 10),
                          Expanded(
                            child: Pressable(
                              onTap: () => widget.onRate(rating),
                              child: Container(
                                constraints: const BoxConstraints(minHeight: 88),
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(Gap.card)),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(icon, color: fg),
                                    const SizedBox(height: 6),
                                    Text(
                                      label,
                                      textAlign: TextAlign.center,
                                      style: context.t.labelLarge!.copyWith(color: fg, fontWeight: FontWeight.w700),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}

// ---- 4 listen --------------------------------------------------------------

class ListenStage extends ConsumerStatefulWidget {
  const ListenStage({super.key, required this.r});
  final AyahRef r;
  @override
  ConsumerState<ListenStage> createState() => _ListenState();
}

class _ListenState extends ConsumerState<ListenStage> {
  /// null: not choosing. -1: waiting for the first word. Else the first word.
  int? _pick;

  void _play({(int, int)? range}) => ref.read(recitationProvider.notifier).playAyah(widget.r, repeats: ref.readPref(Prefs.repeats), speed: ref.readPref(Prefs.speed), gap: ref.readPref(Prefs.gap), range: range);

  void _word(int w) {
    if (_pick == null) {
      ref.read(recitationProvider.notifier).playAyah(widget.r, fromWord: w, speed: ref.readPref(Prefs.speed));
    } else if (_pick == -1) {
      setState(() => _pick = w);
    } else {
      final a = math.min(_pick!, w), b = math.max(_pick!, w);
      setState(() => _pick = null);
      _play(range: (a, b));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final r = widget.r;
    final text = ref.watch(quranProvider).text(r);
    final p = ref.watch(recitationProvider);
    final on = p.isOn(r);
    final reciter = ref.pref(Prefs.reciter);
    final timings = ref.watch(timingsProvider((reciter: reciter, surah: r.surah)));
    final timed = timings.value?.containsKey(r.ayah) ?? false;
    final all = ref.watch(spansProvider(r.surah)).value;
    final spans = all != null && ref.pref(Prefs.tajweed) ? all[r.ayah - 1] : const <TajweedSpan>[];
    final c = context.c;
    final rec = AudioRules.reciters.firstWhere((x) => x.id == reciter, orElse: () => AudioRules.reciters.first);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StageTitle(l.listenTitle, _pick == null ? l.listenHelp : (_pick == -1 ? l.loopPickFirst : l.loopPickLast)),
        VerseText(
          text,
          size: splitWords(text).length > 24 ? math.min(26, verseSizes[ref.pref(Prefs.verseSize).clamp(0, 3)]) : verseSizes[ref.pref(Prefs.verseSize).clamp(0, 3)],
          ayah: r.ayah,
          spans: spans,
          underline: ref.pref(Prefs.underline),
          highlightWord: _pick != null && _pick! >= 0 ? _pick : (on && p.word >= 0 ? p.word : null),
          highlightRange: on ? p.range : null,
          onWordTap: timed ? _word : null,
          onWordLongPress: timed ? (w) => ref.read(recitationProvider.notifier).playAyah(r, fromWord: w, speed: ref.readPref(Prefs.speed)) : null,
        ),
        const SizedBox(height: 20),
        Center(
          child: Pressable(
            label: on && p.active ? l.stopListening : l.listenAyah,
            scale: .94,
            sound: false,
            onTap: () => on && p.active ? ref.read(recitationProvider.notifier).stop() : _play(),
            child: Ring(
              !on ? 0 : (p.repeats == 0 ? (p.active ? 1 : 0) : (p.repeat + (p.active && !p.waiting ? .5 : 0)) / p.repeats),
              size: 96,
              stroke: 6,
              child: Container(
                width: 74,
                height: 74,
                decoration: BoxDecoration(color: c.primary, shape: BoxShape.circle),
                child: on && p.loading
                    ? Padding(
                        padding: const EdgeInsets.all(24),
                        child: CircularProgressIndicator(strokeWidth: 3, color: c.onPrimary),
                      )
                    : Icon(on && p.active ? Icons.stop_rounded : Icons.play_arrow_rounded, size: 38, color: c.onPrimary),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 48,
          child: Center(
            child: AnimatedSwitcher(
              duration: context.motion(Motion.base),
              child: on && p.failed
                  ? Pill(l.audioFailed, key: const ValueKey('f'), icon: Icons.refresh_rounded, background: c.claySoft, color: c.clay, onTap: () => _play(range: p.range))
                  : on && p.range != null
                  ? Pill('${l.loopOn} · ${l.loopStop}', key: const ValueKey('l'), icon: Icons.close_rounded, background: c.goldSoft, color: c.goldInk, onTap: () => ref.read(recitationProvider.notifier).stop())
                  : _pick != null
                  ? Pill(l.cancel, key: const ValueKey('c'), icon: Icons.close_rounded, onTap: () => setState(() => _pick = null))
                  : on && p.waiting
                  ? Text(
                      l.yourTurn,
                      key: const ValueKey('y'),
                      style: context.t.titleMedium!.copyWith(color: c.goldInk),
                    )
                  : timed
                  ? Pill(l.loopWords, key: const ValueKey('w'), icon: Icons.repeat_rounded, onTap: () => setState(() => _pick = -1))
                  : Text(timings.isLoading ? '' : l.noTimings, key: const ValueKey('n'), textAlign: TextAlign.center, style: context.t.bodySmall),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Center(
          child: Pill(
            context.isArabic ? rec.nameAr : rec.nameEn,
            icon: Icons.person_outline_rounded,
            onTap: () => showBayanSheet<void>(
              context,
              title: l.recitation,
              builder: (sheet) => Consumer(
                builder: (sheet, ref, _) => ReciterList(
                  value: ref.pref(Prefs.reciter),
                  onPick: (id) {
                    ref.read(recitationProvider.notifier).stop();
                    ref.put(Prefs.reciter, id);
                    Navigator.pop(sheet);
                  },
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        _Setting(l.repeats, Segmented<int>(values: {for (final x in AudioRules.repeatCounts) x: x == 0 ? '∞' : context.d(x)}, value: ref.pref(Prefs.repeats), onChanged: (v) => ref.put(Prefs.repeats, v))),
        _Setting(l.pauseBetween, Segmented<double>(values: {0.0: l.pauseNone, 1.0: '\u20661×\u2069', 2.0: '\u20662×\u2069', 3.0: '\u20663×\u2069'}, value: ref.pref(Prefs.gap), onChanged: (v) => ref.put(Prefs.gap, v))),
        _Setting(
          l.speed,
          Segmented<double>(
            values: {for (final x in AudioRules.speeds) x: speedLabel(x)},
            value: ref.pref(Prefs.speed),
            onChanged: (v) {
              ref.put(Prefs.speed, v);
              ref.read(recitationProvider.notifier).setSpeed(v);
            },
          ),
        ),
        const SizedBox(height: 10),
        RecordPanel(r: r),
      ],
    );
  }
}

class _Setting extends StatelessWidget {
  const _Setting(this.label, this.child);
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: context.t.bodySmall),
        const SizedBox(height: 6),
        child,
      ],
    ),
  );
}

/// Record and compare by ear. The file is temporary and deleted on leaving.
class RecordPanel extends ConsumerStatefulWidget {
  const RecordPanel({super.key, required this.r});
  final AyahRef r;
  @override
  ConsumerState<RecordPanel> createState() => _RecordState();
}

class _RecordState extends ConsumerState<RecordPanel> {
  AudioRecorder? _rec;
  ja.AudioPlayer? _player;
  StreamSubscription<Amplitude>? _sub;
  String? _file;
  var _on = false, _denied = false;
  final _levels = <double>[];

  @override
  void dispose() {
    unawaited(_sub?.cancel());
    // also when the page is left while still recording
    unawaited(() async {
      await _rec?.dispose();
      if (_file case final f?) File(f).delete().ignore();
    }());
    unawaited(_player?.dispose());
    super.dispose();
  }

  Future<void> _toggle() async {
    if (_on) {
      await _sub?.cancel();
      final f = await _rec!.stop();
      if (mounted) setState(() => (_on = false, _file = f ?? _file));
      return;
    }
    await ref.read(recitationProvider.notifier).stop();
    _rec ??= AudioRecorder();
    if (!await _rec!.hasPermission()) {
      if (mounted) setState(() => _denied = true);
      return;
    }
    final path = '${(await getTemporaryDirectory()).path}/recite.m4a';
    await _player?.stop();
    _file = path;
    await _rec!.start(const RecordConfig(), path: path);
    _levels.clear();
    _sub = _rec!.onAmplitudeChanged(const Duration(milliseconds: 90)).listen((a) {
      if (mounted) setState(() => _levels.add(((a.current + 48) / 48).clamp(.04, 1)));
    });
    if (mounted) setState(() => (_on = true, _denied = false));
  }

  Future<void> _playBack() async {
    await ref.read(recitationProvider.notifier).stop();
    _player ??= ja.AudioPlayer();
    await _player!.setFilePath(_file!);
    unawaited(_player!.play());
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.c;
    // one voice at a time
    ref.listen(recitationProvider.select((p) => p.active), (_, on) => on ? unawaited(_player?.pause()) : null);
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.recordTitle, style: context.t.titleMedium),
          Text(_denied ? l.micDenied : l.recordHelp, style: context.t.bodySmall),
          if (_on || _levels.isNotEmpty) SizedBox(height: 52, child: CustomPaint(painter: _LevelPainter(List.of(_levels), _on ? c.clay : c.progress))),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: BayanButton(_on ? l.recordStop : l.recordStart, dense: true, kind: ButtonKind.soft, color: _on ? c.clay : null, icon: _on ? Icons.stop_rounded : Icons.mic_none_rounded, onTap: _toggle),
              ),
              if (_file != null && !_on) ...[
                const SizedBox(width: 8),
                Expanded(
                  child: BayanButton(l.recordPlay, dense: true, kind: ButtonKind.soft, icon: Icons.play_arrow_rounded, onTap: _playBack),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _LevelPainter extends CustomPainter {
  _LevelPainter(this.v, this.color);
  final List<double> v;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final n = (size.width / 6).floor();
    final from = math.max(0, v.length - n);
    final p = Paint()
      ..color = color
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (var i = from; i < v.length; i++) {
      final x = (i - from) * 6 + 3.0, h = v[i] * size.height * .42;
      canvas.drawLine(Offset(x, size.height / 2 - h), Offset(x, size.height / 2 + h), p);
    }
  }

  @override
  bool shouldRepaint(_LevelPainter o) => true;
}

// ---- 5 live it -------------------------------------------------------------

class LiveStage extends ConsumerStatefulWidget {
  const LiveStage({super.key, required this.r, required this.d, required this.save});
  final AyahRef r;
  final LessonDraft d;
  final VoidCallback save;
  @override
  ConsumerState<LiveStage> createState() => _LiveState();
}

class _LiveState extends ConsumerState<LiveStage> {
  late final _text = TextEditingController(text: widget.d.journal);
  Timer? _wait;
  @override
  void dispose() {
    _wait?.cancel();
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, d = widget.d, c = context.c;
    final view = ref.watch(prayerProvider);
    final card = ref.watch(cardProvider((surah: widget.r.surah, ayah: widget.r.ayah))).value;
    final ar = context.isArabic;
    final acts = card?.action != null ? [card!.action!.of(ar)] : [l.actionDefault1, l.actionDefault2, l.actionDefault3];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StageTitle(l.liveTitle, card?.prayer != null ? '' : l.prayerAnchorHelp),
        if (card?.prayer case final p?) Padding(padding: const EdgeInsets.only(bottom: 16), child: QuotedText(p.of(ar))),
        Text(l.prayerAnchorTitle, style: context.t.titleMedium),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final p in PrayerId.values)
              Pill(
                view.real ? '${prayerName(l, p)}  ${clockText(context, view.local(view.day.of(p)))}' : prayerName(l, p),
                selected: d.prayer == p.name,
                onTap: () {
                  setState(() => d.prayer = d.prayer == p.name ? null : p.name);
                  widget.save();
                },
              ),
          ],
        ),
        AnimatedSize(
          duration: context.motion(Motion.base), curve: Motion.curve, alignment: Alignment.topCenter,
          child: d.prayer == null || !view.real
              ? const SizedBox(width: double.infinity)
              : Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: RowGroup(children: [SwitchRow(title: l.rmAnchorAsk(prayerName(l, PrayerId.values.byName(d.prayer!))), value: ref.watch(reminderConfigProvider).on(ReminderKind.anchor), onChanged: (v) => setReminders(ref, {'anchor.on': v}))]),
                ),
        ),
        SectionTitle(l.actionsTitle, trailing: card?.action != null ? Text(l.suggestionTag, style: context.t.bodySmall) : null),
        RowGroup(
          children: [
            for (final a in acts)
              Pressable(
                selected: d.actions.contains(a),
                scale: .99,
                onTap: () {
                  setState(() => d.actions.contains(a) ? d.actions.remove(a) : d.actions.add(a));
                  Feel.light();
                  widget.save();
                },
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      AnimatedContainer(
                        duration: context.motion(Motion.quick),
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: d.actions.contains(a) ? c.progress : c.raised,
                          border: Border.all(color: d.actions.contains(a) ? c.progress : c.line, width: 2),
                        ),
                        child: AnimatedScale(
                          scale: d.actions.contains(a) ? 1 : 0,
                          duration: context.motion(Motion.quick),
                          child: Icon(Icons.check_rounded, size: 18, color: c.onPrimary),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(child: QuotedText(a)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        SectionTitle(l.journalTitle),
        TextField(
          controller: _text,
          minLines: 3,
          maxLines: 8,
          maxLength: 2000,
          decoration: InputDecoration(hintText: l.journalHint, counterText: ''),
          onChanged: (v) {
            d.journal = v;
            _wait?.cancel();
            _wait = Timer(const Duration(milliseconds: 500), widget.save);
          },
        ),
      ],
    );
  }
}
