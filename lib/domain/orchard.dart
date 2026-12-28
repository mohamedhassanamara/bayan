import 'dart:math' as math;

import 'quran/rng.dart';
import 'units.dart';

const treeW = 240.0;
const treeH = 270.0;
const canopyCx = 120.0, canopyCy = 100.0, canopyRx = 84.0, canopyRy = 62.0;
const maxAyahSlots = 40;
const minUnitsForOlives = 4;
const evenGroups = 10;
final _golden = math.pi * (3 - math.sqrt(5));

/// One olive: an ayah, or a group of ayahs on long surahs.
class OliveSlot {
  const OliveSlot(this.id, this.from, this.to, this.index);
  final String id;
  final int from;
  final int to;
  final int index;
  bool get isGroup => to > from || id.contains(RegExp('[a-z]'));
}

List<OliveSlot> slotsFor(int surah, int ayahCount, List<UnitDef> units) {
  if (ayahCount <= maxAyahSlots) {
    return [for (var a = 1; a <= ayahCount; a++) OliveSlot('$surah:$a', a, a, a - 1)];
  }
  if (units.length >= minUnitsForOlives) {
    return [for (var i = 0; i < units.length; i++) OliveSlot('$surah:${units[i].id}', units[i].from, units[i].to, i)];
  }
  final size = (ayahCount / evenGroups).ceil();
  final n = (ayahCount / size).ceil();
  return [for (var i = 0; i < n; i++) OliveSlot('$surah:g$i', i * size + 1, math.min(ayahCount, (i + 1) * size), i)];
}

class SlotState {
  const SlotState(this.learned, this.mastered, this.total, [this.understood = 0]);
  final int learned;
  final int mastered;
  final int total;

  /// Ayahs whose meaning check was passed.
  final int understood;
  bool get golden => total > 0 && mastered == total;
}

SlotState slotState(OliveSlot s, bool Function(int) isLearned, bool Function(int) isMastered, [bool Function(int)? isUnderstood]) {
  var l = 0, m = 0, u = 0;
  for (var a = s.from; a <= s.to; a++) {
    if (isLearned(a)) l++;
    if (isMastered(a)) m++;
    if (isUnderstood?.call(a) ?? false) u++;
  }
  return SlotState(l, m, s.to - s.from + 1, u);
}

/// Deterministic per-surah angle, 0 to 2π.
double treePhase(int surah) {
  var t = imul(surah, 2654435761);
  t = (t ^ (t >>> 15)) & 0xFFFFFFFF;
  return (t % 628) / 100;
}

double oliveRadius(int n) => math.max(4.5, math.min(15, 130 / math.sqrt(math.max(n, 1) * 9)));

/// Position of olive [k] of [n]. Never depends on progress.
(double, double) olivePosition(int surah, int k, int n) {
  final rad = math.sqrt((k + 0.5) / math.max(n, 1)) * 0.92;
  final a = k * _golden + treePhase(surah);
  return (canopyCx + math.cos(a) * rad * canopyRx, canopyCy + math.sin(a) * rad * canopyRy);
}

class LeafCluster {
  const LeafCluster(this.cx, this.cy, this.r, this.index);
  final double cx, cy, r;
  final int index;
}

/// Foliage grows with mastery: 4 clusters at 0%, 10 at 100%. [pct] may be
/// animated: cluster i fades in as the count passes it.
List<LeafCluster> foliage(int surah, double pct) {
  final p = pct.clamp(0.0, 1.0);
  final count = 4 + (p * 6).round();
  final scale = 0.62 + 0.38 * p;
  final ph = treePhase(surah + 7);
  return [
    for (var i = 0; i < count; i++)
      () {
        final a = i * _golden + ph;
        final ring = i == 0 ? 0.0 : 0.35 + 0.55 * ((i % 3) / 2 + 0.2);
        return LeafCluster(
          canopyCx + math.cos(a) * ring * canopyRx * 0.8,
          canopyCy + math.sin(a) * ring * canopyRy * 0.7,
          (i == 0 ? 40 : 26 + (i % 3) * 4) * scale,
          i,
        );
      }(),
  ];
}

/// Lean of the trunk, in tree units.
double trunkLean(int surah) => ((treePhase(surah + 3) % 3) - 1.5) * 8;
