import 'dart:math' as math;

import 'rng.dart';
import 'text.dart';

/// Words [from]..[to], inclusive.
class Round {
  const Round(this.from, this.to);
  final int from;
  final int to;
  int get length => to - from + 1;
  List<int> get tiles => List.generate(length, (k) => from + k);

  bool isPrefix(List<int> placed) {
    for (var k = 0; k < placed.length; k++) {
      if (placed[k] != from + k) return false;
    }
    return true;
  }

  bool isComplete(List<int> placed) => placed.length == length && isPrefix(placed);

  @override
  bool operator ==(Object other) => other is Round && other.from == from && other.to == to;
  @override
  int get hashCode => Object.hash(from, to);
  @override
  String toString() => '$from-$to';
}

/// Rounds of at most [max] tiles; cuts move to a pause sign within one word.
List<Round> planRounds(List<String> words, {int max = 8, int min = 4}) {
  final n = words.length;
  if (n <= max) return [Round(0, n - 1)];
  final parts = (n / max).ceil();
  final rounds = <Round>[];
  var from = 0;
  for (var p = 0; p < parts; p++) {
    final left = parts - p;
    if (left == 1) {
      rounds.add(Round(from, n - 1));
      break;
    }
    final ideal = from + ((n - from) / left + 0.5).floor();
    var end = ideal;
    for (final d in const [0, -1, 1]) {
      final e = ideal + d;
      if (e - from >= min && e - from <= max && n - e >= min && hasWaqf(words[e - 1])) {
        end = e;
        break;
      }
    }
    end = math.min(math.max(end, from + 1), n - 1);
    rounds.add(Round(from, end - 1));
    from = end;
  }
  return rounds;
}

/// Deterministic shuffle that never returns the original order (when possible).
List<T> seededShuffle<T>(List<T> items, int seed) {
  final a = shuffled(items, mulberry32(seed));
  if (a.length > 1) {
    var same = true;
    for (var i = 0; i < a.length && same; i++) {
      same = a[i] == items[i];
    }
    if (same) a.add(a.removeAt(0));
  }
  return a;
}

int seedFor(int surah, int ayah, [int round = 0]) => surah * 100003 + ayah * 131 + round * 7 + 17;
