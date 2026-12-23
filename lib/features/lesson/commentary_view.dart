import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/commentary.dart';
import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/commentary.dart';
import '../../domain/quran/text.dart';
import '../../domain/srs.dart';

/// Commentary text with quoted words taken from the Quran by index.
class QuotedText extends ConsumerWidget {
  const QuotedText(this.text, {super.key, this.style});
  final String text;
  final TextStyle? style;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = ref.watch(quranProvider);
    final st = style ?? context.t.bodyLarge!;
    final parts = resolveQuotes(text, (s, a, f, t) => q.isValid(s, a) ? sliceWords(ayahWords(q.surah(s).text(a)).words, f, t) : null);
    return Text.rich(TextSpan(
      style: st,
      children: [
        for (final p in parts)
          p.quote
              ? TextSpan(text: '\u2068${p.text}\u2069', style: verseStyle(context, (st.fontSize ?? 16) * 1.25, height: 1.8))
              : TextSpan(text: context.d(p.text)),
      ],
    ));
  }
}

/// The commentary of one ayah. How it is written is told in About.
class CommentaryView extends ConsumerWidget {
  const CommentaryView({super.key, required this.ayah, this.reading = false});
  final AyahRef ayah;

  /// In the reader: with the suggestions a lesson shows in its own steps, and
  /// a plain note where nothing is written yet.
  final bool reading;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final ar = context.isArabic;
    final async = ref.watch(cardProvider((surah: ayah.surah, ayah: ayah.ayah)));
    if (async.isLoading) return const SizedBox(height: 40);
    final card = async.value;
    if (card == null && reading) {
      return Container(
        width: double.infinity, padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(color: context.c.card, borderRadius: BorderRadius.circular(Gap.card)),
        child: Row(children: [Icon(Icons.hourglass_empty_rounded, color: context.c.goldInk), const SizedBox(width: 12), Expanded(child: Text(l.commentarySoon, style: context.t.bodyLarge))]),
      );
    }
    if (card == null) {
      final q = [l.genericQ1, l.genericQ2, l.genericQ3, l.genericQ4][(ayah.surah * 31 + ayah.ayah) % 4];
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Thought(label: l.reflectionLabel, child: Text(q, style: context.t.titleMedium)),
          Padding(padding: const EdgeInsets.only(top: 10), child: Text(l.noCardNote, style: context.t.bodySmall)),
        ],
      );
    }
    Widget part(String title, Bi? b) => b == null
        ? const SizedBox()
        : Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: context.t.labelLarge!.copyWith(color: context.c.progress, fontWeight: FontWeight.w700)), const SizedBox(height: 4), QuotedText(b.of(ar))]),
          );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        part(l.themeLabel, card.theme),
        part(l.languageNote, card.note),
        part(l.similarNote, card.similar),
        if (card.reflection != null) _Thought(label: '${l.reflectionLabel} · ${l.suggestionTag}', child: QuotedText(card.reflection!.of(ar), style: context.t.titleMedium)),
        if (reading && (card.action ?? card.prayer) != null) ...[
          const SizedBox(height: 18),
          part('${l.reportPAction} · ${l.suggestionTag}', card.action),
          part('${l.reportPPrayer} · ${l.suggestionTag}', card.prayer),
        ] else
          const SizedBox(height: 16),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            Text(l.foundMistake, style: context.t.bodySmall),
            Pressable(
              onTap: () => context.push('/report?s=${ayah.surah}&a=${ayah.ayah}&field=commentary'),
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 13), child: Text(l.reportIt, style: context.t.bodySmall!.copyWith(color: context.c.progress, fontWeight: FontWeight.w700))),
            ),
          ],
        ),
        for (final s in card.sources) Text(context.d('${s.name.of(ar)}, ${s.reference}'), style: context.t.bodySmall),
      ],
    );
  }
}

class _Thought extends StatelessWidget {
  const _Thought({required this.label, required this.child});
  final String label;
  final Widget child;
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsetsDirectional.fromSTEB(18, 14, 18, 16),
    decoration: BoxDecoration(color: context.c.progressSoft, borderRadius: BorderRadius.circular(Gap.card)),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(label, style: context.t.bodySmall), const SizedBox(height: 4), child]),
  );
}
