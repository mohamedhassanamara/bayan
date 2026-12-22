import 'config.dart';
import 'dates.dart';

class StreakInfo {
  const StreakInfo({required this.current, required this.longest, required this.restDays, required this.restLeft, required this.activeToday});
  final int current;
  final int longest;
  final List<Day> restDays;
  final int restLeft;
  final bool activeToday;
}

/// An inactive day is a rest day while fewer than two were used in the
/// previous 14 days; otherwise the streak starts again. [excused] days are
/// private, need no reason, use no rest day and never break the run. Today
/// never breaks a streak.
StreakInfo computeStreak(Iterable<Day> activeDays, Day today, {Set<Day> excused = const {}}) {
  final active = activeDays.toSet();
  final sorted = active.where((d) => d.compareTo(today) <= 0).toList()..sort();
  final activeToday = active.contains(today);
  if (sorted.isEmpty) {
    return StreakInfo(current: 0, longest: 0, restDays: const [], restLeft: StreakRules.graceDays, activeToday: activeToday);
  }
  var current = 0, longest = 0;
  var rests = <Day>[];
  for (var d = sorted.first; d.compareTo(today) < 0; d = addDays(d, 1)) {
    if (active.contains(d)) {
      current++;
    } else if (!excused.contains(d)) {
      final used = rests.where((r) => daysBetween(r, d) < StreakRules.windowDays).length;
      if (used < StreakRules.graceDays) {
        rests.add(d);
      } else {
        current = 0;
        rests = [];
      }
    }
    if (current > longest) longest = current;
  }
  if (activeToday) current++;
  if (current > longest) longest = current;
  final usedNow = rests.where((r) => daysBetween(r, today) < StreakRules.windowDays).length;
  return StreakInfo(
    current: current,
    longest: longest,
    restDays: rests,
    restLeft: (StreakRules.graceDays - usedNow).clamp(0, StreakRules.graceDays),
    activeToday: activeToday,
  );
}
