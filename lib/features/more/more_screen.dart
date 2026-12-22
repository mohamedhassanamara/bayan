import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/prayer.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../home/home_screen.dart' show clockText, prayerName;

/// Everything else. The daily tools come first and look like tools.
class MoreScreen extends ConsumerWidget {
  const MoreScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = context.c;
    final p = ref.watch(prayerProvider);
    Widget icon(IconData i) => Icon(i, color: c.progress, size: 24);
    Widget tool(IconData i, String t, String s, String go) => Expanded(
      child: Pressable(
        onTap: () => context.push(go),
        child: Container(
          constraints: const BoxConstraints(minHeight: 118), padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(Gap.card)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Icon(i, size: 28, color: c.progress), const SizedBox(height: 14), Text(t, style: context.t.titleMedium), if (s.isNotEmpty) Text(s, style: context.t.bodySmall)]),
        ),
      ),
    );
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
          children: [
            Text(l.moreTitle, style: context.t.displayMedium),
            const SizedBox(height: 18),
            Pressable(
              onTap: () => context.push(p.real ? '/prayer' : '/prayer/place'),
              child: Container(
                padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: const Color(0xFF193326), borderRadius: BorderRadius.circular(Gap.card)),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(l.prayerTimes, style: context.t.labelLarge!.copyWith(color: const Color(0xD9FDF8EA))),
                          Text(p.real ? '${prayerName(l, p.next.id)}  ${clockText(context, p.local(p.next.at))}' : l.setCityTitle, style: context.t.titleLarge!.copyWith(color: const Color(0xFFFDF8EA))),
                        ],
                      ),
                    ),
                    const Icon(Icons.chevron_right_rounded, color: Color(0xFFFDF8EA)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [tool(Icons.blur_circular_rounded, l.tasbih, '', '/tasbih'), const SizedBox(width: 12), tool(Icons.explore_outlined, l.qibla, '', '/qibla')])),
            const SizedBox(height: 12),
            RowGroup(children: [RowItem(leading: icon(Icons.volunteer_activism_outlined), title: l.duaAdhkar, chevron: true, onTap: () => context.push('/adhkar')), RowItem(leading: icon(Icons.notifications_none_rounded), title: l.reminders, chevron: true, onTap: () => context.push('/reminders'))]),
            SectionTitle(l.moreLearn),
            RowGroup(children: [RowItem(leading: icon(Icons.insights_rounded), title: l.statsTitle, chevron: true, onTap: () => context.push('/stats')), RowItem(leading: icon(Icons.palette_outlined), title: l.academyTitle, chevron: true, onTap: () => context.push('/academy'))]),
            SectionTitle(l.moreApp),
            RowGroup(
              children: [
                RowItem(leading: icon(Icons.tune_rounded), title: l.settings, chevron: true, onTap: () => context.push('/settings')),
                RowItem(leading: icon(Icons.flag_outlined), title: l.reportIssue, chevron: true, onTap: () => context.push('/report')),
                RowItem(leading: icon(Icons.info_outline_rounded), title: l.aboutBayan, chevron: true, onTap: () => context.push('/about')),
                if (kDebugMode) RowItem(leading: icon(Icons.construction_rounded), title: 'Developer', chevron: true, onTap: () => context.push('/dev')),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
