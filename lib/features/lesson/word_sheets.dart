import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/commentary.dart';
import '../../data/quran.dart';
import '../../data/settings.dart';
import '../../design/tokens.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/quran/text.dart';
import '../../domain/srs.dart';
import '../../domain/tajweed/tajweed.dart';
import '../../services/audio.dart';

/// Meaning, root and base form of one word.
Future<void> showWordSheet(BuildContext context, AyahRef r, int word) => showBayanSheet(
  context,
  builder: (context) => Consumer(
    builder: (context, ref, _) {
      final l = context.l;
      final ar = context.isArabic;
      final text = ref.watch(quranProvider).text(r);
      final info = ref.watch(wordInfoProvider(r.surah)).value?[r.ayah - 1];
      final w = info != null && word < info.length ? info[word] : null;
      final note = ref.watch(cardProvider((surah: r.surah, ayah: r.ayah))).value?.vocab.where((v) => v.word == word).firstOrNull;
      final meaning = note?.meaning.of(ar) ?? w?.gloss;
      final timed = ref.watch(timingsProvider((reciter: ref.pref(Prefs.reciter), surah: r.surah))).value?.containsKey(r.ayah) ?? false;
      Widget line(String a, String? b, {bool verse = false}) => b == null || b.isEmpty
          ? const SizedBox()
          : Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(children: [SizedBox(width: 110, child: Text(a, style: context.t.bodySmall)), Expanded(child: Text(b, style: verse ? verseStyle(context, 22, height: 1.7) : context.t.bodyLarge))]),
            );
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: Text(coreWords(text)[word], textDirection: TextDirection.rtl, style: verseStyle(context, 44))),
          line(l.meaningLabel, meaning),
          line(l.root, (note?.root ?? w?.root)?.split('').join(' ') ?? l.noRoot),
          line(l.lemma, w?.lemma, verse: true),
          const SizedBox(height: 14),
          if (timed) BayanButton(l.navLearnHear, kind: ButtonKind.soft, icon: Icons.volume_up_rounded, onTap: () => ref.read(recitationProvider.notifier).playAyah(r, fromWord: word, speed: ref.readPref(Prefs.speed))),
        ],
      );
    },
  ),
);

/// The rule behind a coloured letter, with steps through the ayah's other rules.
Future<void> showRuleSheet(BuildContext context, AyahRef r, List<TajweedSpan> spans, TajweedSpan first, {ValueChanged<TajweedSpan?>? onSelect}) async {
  await showBayanSheet<void>(
    context,
    builder: (context) => _RuleSheet(r: r, spans: spans, first: first, onSelect: onSelect),
  );
  onSelect?.call(null);
}

class _RuleSheet extends ConsumerStatefulWidget {
  const _RuleSheet({required this.r, required this.spans, required this.first, this.onSelect});
  final AyahRef r;
  final List<TajweedSpan> spans;
  final TajweedSpan first;
  final ValueChanged<TajweedSpan?>? onSelect;
  @override
  ConsumerState<_RuleSheet> createState() => _RuleSheetState();
}

class _RuleSheetState extends ConsumerState<_RuleSheet> {
  late var i = widget.spans.indexOf(widget.first);
  void _go(int d) {
    setState(() => i = (i + d) % widget.spans.length);
    widget.onSelect?.call(widget.spans[i]);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ar = context.isArabic;
    final s = widget.spans[i];
    final g = ref.watch(tajweedGuideProvider);
    final rule = g.rules[s.cls]!, color = g.colors[s.category]!;
    final text = ref.watch(quranProvider).text(widget.r);
    final words = ayahWords(text).words;
    final part = sliceWords(words, s.fromWord, s.toWord)!;
    final shown = TajweedSpan(s.cls, 0, s.fromCluster, s.toWord - s.fromWord, s.toCluster);
    Widget block(String t, String b) => Padding(padding: const EdgeInsets.only(top: 14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: context.t.bodySmall), Text(b, style: context.t.bodyLarge)]));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Container(width: 16, height: 16, decoration: BoxDecoration(color: color.reading(context.isDark), shape: BoxShape.circle)),
            const SizedBox(width: 10),
            Expanded(child: Text(rule.name(ar), style: context.t.titleLarge)),
          ],
        ),
        const SizedBox(height: 6),
        VerseText(part, size: 42, spans: [shown], underline: true),
        block(l.ruleLength, rule.counts(ar)),
        block(l.ruleHowTo, rule.mechanism(ar)),
        block(l.ruleMistake, rule.mistake(ar)),
        const SizedBox(height: 16),
        if (widget.spans.length > 1)
          Row(
            children: [
              IconTap(Icons.arrow_back_rounded, label: l.back, onTap: () => _go(-1)),
              Expanded(child: Text(context.d(l.ruleInAyah(i + 1, widget.spans.length)), textAlign: TextAlign.center, style: context.t.labelLarge)),
              IconTap(Icons.arrow_forward_rounded, label: l.next, onTap: () => _go(1)),
            ],
          ),
        BayanButton(l.ruleMore, kind: ButtonKind.soft, onTap: () {
          Navigator.pop(context);
          GoRouter.of(context).push('/academy/${s.category.name}');
        }),
      ],
    );
  }
}
