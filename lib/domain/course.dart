import 'srs.dart';

/// Al-Fatiha, then An-Nas backwards to Al-Baqarah. Single source of truth.
final List<int> courseOrder = List.unmodifiable([1, for (var s = 114; s >= 2; s--) s]);

int courseIndex(int surah) => surah == 1 ? 0 : 115 - surah;
int? previousInCourse(int surah) => surah == 1 ? null : courseOrder[courseIndex(surah) - 1];

enum SurahStatus { done, active, available, locked }

/// Soft lock: "locked" can still be opened.
SurahStatus surahStatus(int surah, List<int> ayahCounts, int Function(int) learned) {
  final l = learned(surah);
  if (l >= ayahCounts[surah - 1]) return SurahStatus.done;
  if (l > 0) return SurahStatus.active;
  final prev = previousInCourse(surah);
  if (prev == null) return SurahStatus.available;
  return learned(prev) >= ayahCounts[prev - 1] ? SurahStatus.available : SurahStatus.locked;
}

/// First unfinished ayah in course order, null when everything is learned.
AyahRef? firstUnfinished(List<int> ayahCounts, bool Function(int s, int a) isLearned) {
  for (final s in courseOrder) {
    for (var a = 1; a <= ayahCounts[s - 1]; a++) {
      if (!isLearned(s, a)) return (surah: s, ayah: a);
    }
  }
  return null;
}
