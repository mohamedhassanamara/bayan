import 'config.dart';
import 'dates.dart';

enum Rating { good, hesitant, missed }

enum LearnSource { lesson, tested }

class Schedule {
  const Schedule({required this.stage, required this.due, this.weak = false, this.lapses = 0, this.lastReview, this.source = LearnSource.lesson});

  /// A lesson was just completed.
  factory Schedule.fresh(Day today) => Schedule(stage: 0, due: addDays(today, intervalFor(0)));

  /// Marked known by a placement test: first review in 3 days.
  factory Schedule.tested(Day today) =>
      Schedule(stage: 0, due: addDays(today, Srs.testedFirstReviewDays), source: LearnSource.tested);

  final int stage;
  final Day due;
  final bool weak;
  final int lapses;
  final Day? lastReview;
  final LearnSource source;

  bool isDue(Day today) => due.compareTo(today) <= 0;
  bool get isMastered => !weak && (source == LearnSource.tested || stage >= Srs.masteredStage);

  /// Fading level a review starts at.
  int get reviewLevel => weak ? 50 : const [50, 75, 100][stage.clamp(0, 2)];

  Schedule review(Rating rating, Day today) => switch (rating) {
    Rating.good => Schedule(
      stage: stage + 1,
      due: addDays(today, intervalFor(stage + 1)),
      lapses: lapses,
      lastReview: today,
      source: source,
    ),
    Rating.hesitant => Schedule(
      stage: stage,
      due: addDays(today, intervalFor(stage)),
      weak: weak,
      lapses: lapses,
      lastReview: today,
      source: source,
    ),
    Rating.missed => Schedule(
      stage: (stage - Srs.missedStageDrop).clamp(0, 1 << 30),
      due: addDays(today, Srs.missedDueDays),
      weak: true,
      lapses: lapses + 1,
      lastReview: today,
    ),
  };
}

/// 2, 7, 14, 30, then doubling up to the cap.
int intervalFor(int stage) {
  if (stage < Srs.intervals.length) return Srs.intervals[stage];
  var d = Srs.intervals.last;
  for (var i = Srs.intervals.length; i <= stage && d < Srs.capDays; i++) {
    d *= Srs.growth;
  }
  return d > Srs.capDays ? Srs.capDays : d;
}

/// (surah, ayah).
typedef AyahRef = ({int surah, int ayah});

int compareRefs(AyahRef a, AyahRef b) => a.surah != b.surah ? a.surah - b.surah : a.ayah - b.ayah;

/// Due items, most overdue first, ties by position in the Quran.
List<AyahRef> dueRefs(Map<AyahRef, Schedule> items, Day today) {
  final due = [for (final e in items.entries) if (e.value.isDue(today)) e];
  due.sort((a, b) {
    final c = a.value.due.compareTo(b.value.due);
    return c != 0 ? c : compareRefs(a.key, b.key);
  });
  return [for (final e in due) e.key];
}

bool shouldSuggestReview(Iterable<Schedule> items, Day today) =>
    items.where((s) => s.weak && s.isDue(today)).length > Srs.weakSuggestThreshold;
