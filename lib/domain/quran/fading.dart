import 'dart:math' as math;

import 'rng.dart';

const fadingLevels = [25, 50, 75, 100];

int hiddenCount(int n, int level) => level == 100 ? n : math.min(n, math.max(1, (n * level / 100 + 0.5).floor()));

/// Hidden word indexes at [level]. Deterministic per ayah and nested: a word
/// hidden at one level stays hidden at every higher level.
Set<int> hiddenAt(int surah, int ayah, int n, int level) {
  final order = shuffled(List.generate(n, (i) => i), mulberry32(surah * 7919 + ayah * 104729 + 12345));
  return order.take(hiddenCount(n, level)).toSet();
}
