import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/srs.dart';
import '../../domain/tajweed/tajweed.dart';
import '../../services/audio.dart';
import '../../services/feedback.dart';
import '../lesson/word_sheets.dart';

List<String> classesOf(TajweedCategory c) => [for (final e in sourceClassToCategory.entries) if (e.value == c) e.key];

class AcademyScreen extends ConsumerWidget {
  const AcademyScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, ar = context.isArabic;
    final g = ref.watch(tajweedGuideProvider);
    return Scaffold(
      appBar: BayanAppBar(title: l.academyTitle),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
        children: [
          Text(l.academyIntro, style: context.t.bodyLarge),
          const SizedBox(height: 18),
          RowGroup(
            children: [
              for (final c in TajweedCategory.values)
                RowItem(
                  leading: Container(width: 34, height: 34, decoration: BoxDecoration(color: g.colors[c]!.reading(context.isDark), borderRadius: BorderRadius.circular(12))),
                  title: g.colors[c]!.label(ar), chevron: true, onTap: () => context.push('/academy/${c.name}'),
                ),
            ],
          ),
          const SizedBox(height: 14),
          Text(l.academyNote, style: context.t.bodySmall),
        ],
      ),
    );
  }
}

/// A real verse the source tags with a rule.
class TajweedItem {
  const TajweedItem(this.r, this.text, this.spans, this.span);
  final AyahRef r;
  final String text;
  final List<TajweedSpan> spans;
  final TajweedSpan span;
}

final tajweedItemsProvider = FutureProvider.family<List<TajweedItem>, TajweedCategory>((ref, c) async {
  final g = ref.watch(tajweedGuideProvider);
  final q = ref.watch(quranProvider);
  final out = <TajweedItem>[];
  final per = c == TajweedCategory.qalqalah ? 8 : 3;
  for (final cls in classesOf(c)) {
    for (final r in (g.examples[cls] ?? const <AyahRef>[]).take(per)) {
      final spans = (await ref.watch(spansProvider(r.surah).future))[r.ayah - 1];
      final s = spans.where((x) => x.cls == cls).firstOrNull;
      if (s != null) out.add(TajweedItem(r, q.text(r), spans, s));
    }
  }
  return out;
});

class CategoryScreen extends ConsumerWidget {
  const CategoryScreen({super.key, required this.category});
  final TajweedCategory category;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, ar = context.isArabic;
    final g = ref.watch(tajweedGuideProvider);
    final color = g.colors[category]!.reading(context.isDark);
    final items = ref.watch(tajweedItemsProvider(category)).value;
    final classes = category == TajweedCategory.tafkheemRaa ? const ['r'] : classesOf(category);
    final play = ref.watch(recitationProvider);
    final a = ref.read(recitationProvider.notifier);
    final q = ref.watch(quranProvider);
    // spread over the rules, not three of the first one
    final shown = <TajweedItem>[];
    for (final it in items ?? const <TajweedItem>[]) {
      if (shown.where((x) => x.span.cls == it.span.cls).length < (classes.length > 2 ? 1 : 3) && it.text.length < 260) shown.add(it);
    }
    Widget para(String t, String b) => Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: context.t.titleMedium), const SizedBox(height: 4), Text(b, style: context.t.bodyLarge)]),
    );
    return Scaffold(
      appBar: const BayanAppBar(),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Container(width: 64, height: 8, margin: const EdgeInsetsDirectional.only(bottom: 14), alignment: AlignmentDirectional.centerStart, child: Container(width: 64, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)))),
          Text(g.colors[category]!.label(ar), style: context.t.displayMedium),
          const SizedBox(height: 20),
          for (final c in classes)
            if (g.rules[c] case final r?) ...[
              Text(r.name(ar), style: context.t.titleMedium!.copyWith(color: color)),
              const SizedBox(height: 4),
              Text(r.mechanism(ar), style: context.t.bodyLarge),
              const SizedBox(height: 6),
              Text.rich(TextSpan(children: [TextSpan(text: '${l.ruleLength}: ', style: const TextStyle(fontWeight: FontWeight.w700)), TextSpan(text: r.counts(ar))]), style: context.t.bodyLarge),
              Text.rich(TextSpan(children: [TextSpan(text: '${l.ruleMistake}: ', style: const TextStyle(fontWeight: FontWeight.w700)), TextSpan(text: r.mistake(ar))]), style: context.t.bodyLarge!.copyWith(color: context.c.inkSoft)),
              const SizedBox(height: 22),
            ],
          if (category == TajweedCategory.qalqalah) ...[para(l.qalLetters, l.qalLettersBody), para(l.qalLevels, l.qalLevelsBody), para(l.qalHow, l.qalHowBody)],
          if (category == TajweedCategory.tafkheemRaa) Text(l.academyNoExamples, style: context.t.bodyLarge!.copyWith(color: context.c.inkSoft)),
          if (shown.isNotEmpty) SectionTitle(l.academyExamples),
          for (final it in shown)
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  VerseText(it.text, size: 27, ayah: it.r.ayah, align: TextAlign.start, spans: it.spans, onSpanTap: (s) => showRuleSheet(context, it.r, it.spans, s), highlightWord: play.isOn(it.r) && play.word >= 0 ? play.word : null),
                  Row(
                    children: [
                      Expanded(child: Text('${q.surah(it.r.surah).name(ar)} ${it.r.surah}:${it.r.ayah}', style: context.t.bodySmall)),
                      IconTap(play.isOn(it.r) && play.active ? Icons.stop_rounded : Icons.volume_up_rounded, label: play.isOn(it.r) && play.active ? l.stopListening : l.listenAyah, onTap: () => play.isOn(it.r) && play.active ? a.stop() : a.playAyah(it.r)),
                    ],
                  ),
                ],
              ),
            ),
          if (items != null && items.isNotEmpty) ...[
            SectionTitle(category == TajweedCategory.qalqalah ? l.qalQuiz : l.academyQuiz),
            Panel(child: TajweedQuiz(items: items, letters: category == TajweedCategory.qalqalah)),
            if (category == TajweedCategory.qalqalah) Padding(padding: const EdgeInsets.only(top: 10), child: Text(l.qalNote, style: context.t.bodySmall)),
          ],
        ],
      ),
    );
  }
}

typedef _Q = ({TajweedItem it, TajweedSpan mark, String answer, List<String> options});

/// Rule quiz with four choices, or for qalqalah a yes/no letter quiz.
class TajweedQuiz extends ConsumerStatefulWidget {
  const TajweedQuiz({super.key, required this.items, required this.letters});
  final List<TajweedItem> items;
  final bool letters;
  @override
  ConsumerState<TajweedQuiz> createState() => _QuizState();
}

class _QuizState extends ConsumerState<TajweedQuiz> {
  var _round = 0, _i = 0, _right = 0;
  String? _picked;
  late List<_Q> _qs = _make();

  List<_Q> _make() {
    if (widget.letters) {
      final out = <_Q>[];
      for (final it in widget.items) {
        out.add((it: it, mark: it.span, answer: 'yes', options: const ['yes', 'no']));
        final neg = qalqalahNegatives(it.text, it.spans);
        if (neg.isNotEmpty) {
          final (w, c) = neg[_round % neg.length];
          out.add((it: it, mark: TajweedSpan('q', w, c, w, c), answer: 'no', options: const ['yes', 'no']));
        }
      }
      int key(_Q x) => (x.it.r.surah * 31 + x.it.r.ayah * 7 + (x.answer == 'yes' ? 13 : 0) + _round * 37) % 101;
      out.sort((a, b) => key(a).compareTo(key(b)));
      return out.take(6).toList();
    }
    final pool = ref.read(tajweedGuideProvider).examples.keys.toList();
    final n = widget.items.length;
    return [
      for (var i = 0; i < n && i < 5; i++)
        () {
          final it = widget.items[(i * (n > 5 ? 2 : 1) + _round) % n];
          return (it: it, mark: it.span, answer: it.span.cls, options: makeOptions(it.span.cls, pool, it.r.surah * 131 + it.r.ayah * 7 + i + _round * 997));
        }(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.c, ar = context.isArabic;
    final g = ref.watch(tajweedGuideProvider);
    String name(String k) => widget.letters ? (k == 'yes' ? l.qalYes : l.qalNo) : g.rules[k]!.name(ar);
    if (_i >= _qs.length) {
      return Column(
        children: [
          Text(l.academyScore(_right, _qs.length), style: context.t.titleLarge),
          const SizedBox(height: 14),
          BayanButton(l.academyAgain, dense: true, onTap: () => setState(() {
            _round++;
            _i = 0;
            _right = 0;
            _picked = null;
            _qs = _make();
          })),
        ],
      );
    }
    final q = _qs[_i];
    return AnimatedSize(
      duration: context.motion(Motion.base), curve: Motion.curve, alignment: Alignment.topCenter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('${_i + 1}/${_qs.length}', textDirection: TextDirection.ltr, textAlign: ar ? TextAlign.right : TextAlign.left, style: context.t.bodySmall),
          Text(widget.letters ? l.qalQuiz : l.academyQuestion, style: context.t.bodyLarge),
          VerseText(q.it.text, size: q.it.text.length > 200 ? 22 : 26, selectedSpan: q.mark),
          const SizedBox(height: 12),
          for (final o in q.options)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Pressable(
                onTap: _picked != null ? null : () {
                  final ok = o == q.answer;
                  ok ? Feel.correct() : Feel.wrong();
                  setState(() {
                    _picked = o;
                    if (ok) _right++;
                  });
                },
                child: AnimatedContainer(
                  duration: context.motion(Motion.quick),
                  constraints: const BoxConstraints(minHeight: 50), alignment: AlignmentDirectional.centerStart, padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: _picked != null && o == q.answer ? c.progressSoft : c.raised, borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _picked == null ? c.line : (o == q.answer ? c.progress : (o == _picked ? c.clay : c.line)), width: 1.5),
                  ),
                  child: Text(name(o), style: context.t.bodyLarge),
                ),
              ),
            ),
          if (_picked != null) ...[
            Semantics(liveRegion: true, child: Text(_picked == q.answer ? l.qRight : l.academyWrong(name(q.answer)), style: context.t.titleMedium!.copyWith(color: _picked == q.answer ? c.progress : c.ink))),
            const SizedBox(height: 10),
            BayanButton(l.next, dense: true, onTap: () => setState(() {
              _i++;
              _picked = null;
            })),
          ],
        ],
      ),
    );
  }
}
