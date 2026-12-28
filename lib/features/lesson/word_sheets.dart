import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/quran/text.dart';
import '../../domain/srs.dart';
import '../../domain/tajweed/tajweed.dart';

/// The English translation.
class TranslationLine extends ConsumerWidget {
  const TranslationLine({super.key, required this.r, this.style});
  final AyahRef r;
  final TextStyle? style;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Text(ref.watch(translationProvider).value?[r.surah - 1][r.ayah - 1] ?? '', textDirection: TextDirection.ltr, style: style ?? context.t.bodyLarge);
  }
}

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
