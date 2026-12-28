import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/published.dart';
import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../domain/report.dart';
import '../reader/ayah_sheet.dart';
import 'source_text.dart';

/// What the published sources say about a surah as a whole. Before the first
/// lesson of a surah [onStart] leads on to the lesson.
class SurahIntroScreen extends ConsumerWidget {
  const SurahIntroScreen({super.key, required this.surah, this.onStart});
  final int surah;
  final VoidCallback? onStart;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, ar = context.isArabic, q = ref.watch(quranProvider), s = q.surah(surah);
    final r = (surah: surah, ayah: 1);
    final reasons = [for (final e in (ref.watch(reasonsProvider).value ?? const {}).keys) if (e.surah == surah) e.ayah];
    Widget fact(String big, String small) => Expanded(
      child: Column(children: [Text(context.d(big), textAlign: TextAlign.center, style: context.t.headlineMedium ?? context.t.titleLarge), Text(small, textAlign: TextAlign.center, style: context.t.bodySmall)]),
    );
    return Scaffold(
      appBar: BayanAppBar(close: onStart != null, actions: const [TextSizeButton()]),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text(s.name(ar), style: context.t.displayMedium),
          if (!ar) Text(s.en, style: context.t.bodyLarge!.copyWith(color: context.c.inkSoft)),
          const SizedBox(height: 18),
          TextSlot(ref.watch(surahInfoProvider(surah)), (v) {
            void open(SourceText t, String part, String title) => Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => TextPage(t, r: r, field: ReportField.surah, part: part, title: title)));
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [fact(v.place == 'مكية' ? l.meccan : l.medinan, l.introPlace), fact('${v.order}', l.introOrder), fact('${s.count}', l.introAyahs)]),
                if (v.goals case final t?) ...[SectionTitle(l.introAims), SourceTextView(t, r: r, field: ReportField.surah, part: 'goals', collapse: false)],
                SectionTitle(l.introMore, trailing: ar ? null : const ArabicOnly()),
                RowGroup(
                  children: [
                    if (v.names case final t?) RowItem(title: l.introNames, leading: const Icon(Icons.label_outline_rounded), chevron: true, onTap: () => open(t, 'names', l.introNames)),
                    if (v.revelation case final t?) RowItem(title: l.introRevelation, leading: const Icon(Icons.schedule_rounded), chevron: true, onTap: () => open(t, 'revelation', l.introRevelation)),
                    if (v.virtues case final t?) RowItem(title: l.introVirtues, leading: const Icon(Icons.auto_awesome_outlined), chevron: true, onTap: () => open(t, 'virtues', l.introVirtues)),
                  ],
                ),
              ],
            );
          }),
          if (reasons.isNotEmpty) ...[
            SectionTitle(l.reasonsTitle, trailing: ar ? null : const ArabicOnly()),
            Wrap(spacing: 8, runSpacing: 8, children: [for (final a in reasons) Pill(context.d(l.ayahN(a)), onTap: () => showAyahSheet(context, (surah: surah, ayah: a), tab: AyahTab.more))]),
          ],
        ],
      ),
      bottomNavigationBar: onStart == null ? null : SafeArea(child: Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 12), child: BayanButton(l.introStart, onTap: onStart))),
    );
  }
}
