const levelStarts = [0, 100, 250, 450, 700, 1000, 1400, 1900, 2500, 3200, 4000, 5000];

/// [into] points inside [level], which spans [span] points.
({int level, int into, int span}) levelFor(int nur) {
  var level = 1;
  for (var i = 0; i < levelStarts.length; i++) {
    if (nur >= levelStarts[i]) level = i + 1;
  }
  final start = levelStarts[level - 1];
  if (level >= levelStarts.length) {
    final step = levelStarts.last - levelStarts[levelStarts.length - 2];
    final extra = (nur - start) ~/ step;
    return (level: level + extra, into: nur - start - extra * step, span: step);
  }
  return (level: level, into: nur - start, span: levelStarts[level] - start);
}

enum BadgeId { firstAyah, firstSurah, streak7, streak30, ayahs100, juzAmma, firstTestOut }

/// [learnedPerSurah] and [ayahCounts] are indexed by surah - 1.
Set<BadgeId> earnedBadges({required List<int> learnedPerSurah, required List<int> ayahCounts, required int longestStreak, required bool anyTested}) {
  final learned = learnedPerSurah.fold(0, (a, b) => a + b);
  bool done(int s) => learnedPerSurah[s - 1] >= ayahCounts[s - 1];
  return {
    if (learned >= 1) BadgeId.firstAyah,
    if ([for (var s = 1; s <= 114; s++) s].any(done)) BadgeId.firstSurah,
    if (longestStreak >= 7) BadgeId.streak7,
    if (longestStreak >= 30) BadgeId.streak30,
    if (learned >= 100) BadgeId.ayahs100,
    if ([for (var s = 78; s <= 114; s++) s].every(done)) BadgeId.juzAmma,
    if (anyTested) BadgeId.firstTestOut,
  };
}
