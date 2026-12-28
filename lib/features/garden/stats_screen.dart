import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../data/clock.dart';
import '../../data/course.dart';
import '../../data/progress.dart';
import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../domain/dates.dart';
import '../../domain/gamification.dart';
import '../lesson/complete.dart' show badgeName, dayText;

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = context.c;
    final p = ref.watch(progressProvider);
    final today = ref.watch(todayProvider);
    final streak = ref.watch(streakProvider);
    final counts = ref.watch(quranProvider).counts;
    final learned = ref.watch(learnedCountsProvider), mastered = ref.watch(masteredCountsProvider);
    final lv = levelFor(p.nur);
    final best = streak.longest > p.longestBefore ? streak.longest : p.longestBefore;
    final pages = p.days.values.fold(0, (a, d) => a + d.pages);
    final surahs = [for (var i = 0; i < 114; i++) if (learned[i] >= counts[i]) i].length;
    // whole weeks, today in the last row
    final end = addDays(today, 6 - dayToLocal(today).weekday % 7);
    final days = [for (var i = 27; i >= 0; i--) addDays(end, -i)];
    final rest = streak.restDays.toSet();
    final wd = DateFormat('EEEEE', context.isArabic ? 'ar' : 'en');
    final excusedToday = p.days[today]?.excused ?? false;
    return Scaffold(
      appBar: BayanAppBar(title: l.statsTitle),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 32),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              CountUp(streak.current, from: 0, style: context.t.displayLarge!.copyWith(fontSize: 72, height: 1.05, fontWeight: FontWeight.w700, color: c.goldInk)),
              const SizedBox(width: 14),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l.streakLabel, style: context.t.titleMedium), Text(l.statsStreakBest(best), style: context.t.bodySmall)]),
                ),
              ),
            ],
          ),
          Text(l.statsRest(streak.restLeft), style: context.t.bodyLarge!.copyWith(color: c.inkSoft)),
          SectionTitle(l.statsLast4),
          Row(children: [for (final d in days.take(7)) Expanded(child: Center(child: Text(wd.format(dayToLocal(d)), textScaler: TextScaler.noScaling, style: context.t.bodySmall)))]),
          const SizedBox(height: 6),
          for (var w = 0; w < 4; w++)
            Row(
              children: [
                for (final d in days.skip(w * 7).take(7))
                  Expanded(
                    child: () {
                      final a = p.days[d];
                      final future = d.compareTo(today) > 0;
                      final done = a?.active ?? false, ex = a?.excused ?? false, r = rest.contains(d);
                      return Pressable(
                        label: '${dayText(context, d)}. ${done ? l.legendDone : (ex ? l.legendExcused : (r ? l.legendRest : ''))}', scale: .9,
                        onTap: done || future && d.compareTo(addDays(today, 6)) > 0 ? null : () => ref.read(progressProvider.notifier).setExcused(d, !ex),
                        child: SizedBox(
                          height: 46,
                          child: Center(
                            child: AnimatedContainer(
                              duration: context.motion(Motion.base), width: 36, height: 36, alignment: Alignment.center,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: done ? c.gold : (ex ? c.progressSoft : (r ? c.goldSoft : c.card.withValues(alpha: future ? .4 : 1))),
                                border: Border.all(color: d == today ? c.gold : Colors.transparent, width: 2),
                              ),
                              child: ex && !done
                                  ? Icon(Icons.spa_outlined, size: 18, color: c.progress)
                                  : Text('${dayToLocal(d).day}', textScaler: TextScaler.noScaling, style: context.t.bodySmall!.copyWith(color: done ? const Color(0xFF193326) : (future ? c.inkSoft.withValues(alpha: .6) : c.inkSoft), fontWeight: FontWeight.w600)),
                            ),
                          ),
                        ),
                      );
                    }(),
                  ),
              ],
            ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 18, runSpacing: 6,
            children: [
              for (final (col, t) in [(c.gold, l.legendDone), (c.goldSoft, l.legendRest), (c.progressSoft, l.legendExcused)])
                Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 14, height: 14, decoration: BoxDecoration(color: col, shape: BoxShape.circle)), const SizedBox(width: 6), Text(t, style: context.t.bodySmall)]),
            ],
          ),
          const SizedBox(height: 14),
          RowGroup(children: [SwitchRow(title: l.excusedToday, subtitle: l.excusedBody, value: excusedToday, onChanged: (v) => ref.read(progressProvider.notifier).setExcused(today, v))]),
          SectionTitle(l.statsLevel(lv.level), trailing: Text('${p.nur} ${l.nurGained}', style: context.t.labelLarge!.copyWith(color: c.goldInk, fontWeight: FontWeight.w700))),
          ProgressBar(lv.into / lv.span, color: c.gold, height: 12),
          const SizedBox(height: 6),
          Text(l.statsToNext(lv.span - lv.into), style: context.t.bodySmall),
          const SizedBox(height: 26),
          Wrap(
            runSpacing: 18,
            children: [
              for (final (n, t) in [(p.understood.length, l.statsUnderstood), (p.ayahs.length, l.statsAyahs), (mastered.fold(0, (a, b) => a + b), l.statsMastered), (surahs, l.statsSurahs), (pages, l.statsPages)])
                FractionallySizedBox(widthFactor: .5, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [CountUp(n, from: 0, style: context.t.displayMedium), Text(t, style: context.t.bodySmall)])),
            ],
          ),
          SectionTitle(l.badgesTitle),
          for (final b in BadgeId.values)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: MergeSemantics(
                child: Row(
                  children: [
                    CustomPaint(size: const Size.square(40), painter: _Seal(p.badges.containsKey(b), c)),
                    const SizedBox(width: 14),
                    Expanded(child: Text(badgeName(l, b), style: context.t.bodyLarge!.copyWith(fontWeight: FontWeight.w600, color: p.badges.containsKey(b) ? c.ink : c.inkSoft))),
                    if (p.badges[b] case final d?) Text(dayText(context, d), style: context.t.bodySmall),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// A milestone: an outlined olive sprig, gilded once earned.
class _Seal extends CustomPainter {
  _Seal(this.on, this.c);
  final bool on;
  final BayanColors c;
  @override
  void paint(Canvas canvas, Size s) {
    final o = s.center(Offset.zero);
    canvas.drawCircle(o, s.width / 2, Paint()..color = on ? c.goldSoft : c.card);
    final leaf = Paint()..color = on ? c.goldInk : c.line;
    canvas.drawLine(o.translate(0, 13), o.translate(0, -8), Paint()..color = leaf.color..strokeWidth = 2..strokeCap = StrokeCap.round);
    for (final (y, dir) in [(7.0, 1.0), (7.0, -1.0), (0.0, 1.0), (0.0, -1.0)]) {
      canvas.drawPath(Path()..moveTo(o.dx, o.dy + y)..quadraticBezierTo(o.dx + 5 * dir, o.dy + y - 9, o.dx + 12 * dir, o.dy + y - 8)..quadraticBezierTo(o.dx + 9 * dir, o.dy + y, o.dx, o.dy + y), leaf);
    }
    canvas.drawOval(Rect.fromCenter(center: o.translate(0, -10), width: 7, height: 10), Paint()..color = on ? c.gold : c.line);
  }

  @override
  bool shouldRepaint(_Seal o) => o.on != on || o.c != c;
}
