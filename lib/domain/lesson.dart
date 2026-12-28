/// The content of a lesson, built by code from the Quran text and published texts.
library;

import 'dart:math';

import 'config.dart';
import 'quran/fading.dart';
import 'quran/letters.dart';
import 'quran/scramble.dart';
import 'quran/similar.dart';
import 'quran/text.dart';
import 'understand.dart';

/// A run of words by position: ayah index 0-6235, first and last word.
typedef Piece = ({int ayah, int from, int to});

/// Words of this ayah among words of ayahs like it. For ayahs repeated word for
/// word the question is about the start of the ayah that follows.
class Challenge {
  const Challenge(this.kind, this.gap, this.options);
  final Likeness kind;
  final Piece gap;

  /// In the order shown. One of them is [gap].
  final List<Piece> options;
  int get right => options.indexOf(gap);
}

/// The first place where two ayahs part, with words on both sides.
(int, int, int, int)? _parting(List<String> a, List<String> b) {
  final d = compareWords(a, b);
  var i = 0, j = 0;
  while (i < a.length && j < b.length && !d.a.contains(i) && !d.b.contains(j)) {
    i++;
    j++;
  }
  var x = i, y = j;
  while (x < a.length && d.a.contains(x)) {
    x++;
  }
  while (y < b.length && d.b.contains(y)) {
    y++;
  }
  if (x == i || y == j) {
    // words only on one side: the shared word before them, else after, joins both
    if (i > 0 && j > 0) {
      i--;
      j--;
    } else if (x < a.length && y < b.length) {
      x++;
      y++;
    } else {
      return null;
    }
  }
  return (i, x - 1, j, y - 1);
}

/// [words] gives the words of an ayah by index, [last] says whether it ends its surah.
Challenge? similarChallenge(int i, List<Similar> list, List<String> Function(int) words, bool Function(int) last, int seed) {
  final mine = words(i);
  const most = ChallengeRules.words;
  (Piece, Piece)? pair(Similar s) {
    final other = words(s.other);
    Piece a(int f, int t) => (ayah: i, from: f, to: t);
    Piece b(int f, int t) => (ayah: s.other, from: f, to: t);
    switch (s.kind) {
      case Likeness.near:
        final p = _parting(mine, other);
        return p == null ? null : (a(p.$1, p.$2), b(p.$3, p.$4));
      case Likeness.opening:
        final f = s.from + s.length, g = s.otherFrom + s.length;
        return f >= mine.length || g >= other.length ? null : (a(f, min(mine.length, f + most) - 1), b(g, min(other.length, g + most) - 1));
      case Likeness.ending:
        return s.from == 0 || s.otherFrom == 0 ? null : (a(max(0, s.from - most), s.from - 1), b(max(0, s.otherFrom - most), s.otherFrom - 1));
      case Likeness.same:
        if (last(i) || last(s.other)) return null;
        return ((ayah: i + 1, from: 0, to: min(words(i + 1).length, ChallengeRules.nextWords) - 1), (ayah: s.other + 1, from: 0, to: min(words(s.other + 1).length, ChallengeRules.nextWords) - 1));
      case Likeness.phrase:
        final f = s.from + s.length, g = s.otherFrom + s.length;
        if (f < mine.length && g < other.length) return (a(f, min(mine.length, f + most) - 1), b(g, min(other.length, g + most) - 1));
        return s.from == 0 || s.otherFrom == 0 ? null : (a(max(0, s.from - most), s.from - 1), b(max(0, s.otherFrom - most), s.otherFrom - 1));
    }
  }

  List<String> text(Piece p) => words(p.ayah).sublist(p.from, p.to + 1);
  bool alike(Piece x, Piece y) {
    final a = text(x), b = text(y), n = min(a.length, b.length);
    // one being the start of the other is no fair choice either
    for (var k = 0; k < n; k++) {
      if (lettersOf(a[k]) != lettersOf(b[k]) || !sameReading(a[k], b[k])) return false;
    }
    return true;
  }

  Challenge? best;
  for (final s in list) {
    final p = pair(s);
    if (p == null) continue;
    final (gap, other) = p;
    if (gap.to - gap.from >= ChallengeRules.longest || other.to - other.from >= ChallengeRules.longest || alike(gap, other)) continue;
    // something of the ayah must stay in sight
    if (gap.ayah == i && mine.length - (gap.to - gap.from + 1) < ChallengeRules.visible) continue;
    if (best == null) {
      best = Challenge(s.kind, gap, [gap, other]);
    } else if (gap == best.gap && !best.options.any((o) => alike(o, other))) {
      best = Challenge(best.kind, best.gap, [...best.options, other]);
    }
    if (best.options.length == CheckRules.options) break;
  }
  return best == null ? null : Challenge(best.kind, best.gap, seededShuffle(best.options, seed + 5));
}

/// Everything a lesson shows that is worked out by code.
class LessonPlan {
  const LessonPlan({required this.match, required this.pick, required this.rounds, required this.hidden, required this.challenge});
  final WordMatch? match;

  /// Ayahs of the surah (0-based) whose meanings are offered, in the order shown.
  final List<int>? pick;
  final List<Round> rounds;

  /// Hidden words at 25, 50, 75 and 100%.
  final List<Set<int>> hidden;
  final Challenge? challenge;
  bool get hasCheck => match != null || pick != null;
}

LessonPlan buildLesson({
  required int surah, required int ayah, required int index, required String text, required List<String?>? wordMeanings, required List<String?> meanings,
  required List<Similar> similar, required List<String> Function(int) words, required bool Function(int) last, int attempt = 0,
}) {
  final split = splitWords(text), core = coreWords(text), seed = seedFor(surah, ayah, attempt * 17);
  final first = index - ayah + 1;
  return LessonPlan(
    match: wordMeanings == null || wordMeanings.length != core.length ? null : matchWords(core, wordMeanings, seed),
    // an ayah with the same words may share the meaning, so it is no fair option
    pick: pickMeaning(meanings, ayah - 1, seed, skip: {for (final s in similar) if (s.kind == Likeness.same || s.kind == Likeness.near) s.other - first}),
    rounds: planRounds(split),
    hidden: [for (final l in fadingLevels) hiddenAt(surah, ayah, split.length, l)],
    challenge: similarChallenge(index, similar, words, last, seed),
  );
}
