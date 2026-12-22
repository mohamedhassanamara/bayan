import 'config.dart';

/// A study unit: a Rub' clipped to a surah, or a whole surah for 78-114.
class UnitDef {
  const UnitDef(this.id, this.from, this.to);
  final String id;
  final int from;
  final int to;
  int get length => to - from + 1;
  bool contains(int ayah) => ayah >= from && ayah <= to;

  @override
  bool operator ==(Object other) => other is UnitDef && other.id == id && other.from == from && other.to == to;
  @override
  int get hashCode => Object.hash(id, from, to);
  @override
  String toString() => '$id:$from-$to';
}

String rubId(int n) => 'rub_${n.toString().padLeft(2, '0')}';

/// [quarters]: hizb-quarter starts, ascending, ending with `[115, 1]`.
List<UnitDef> rubUnitsFor(int surah, List<int> ayahCounts, List<(int, int)> quarters, {int minFragment = UnitRules.minFragment}) {
  final count = ayahCounts[surah - 1];
  int pos(int s, int a) => s * 1000 + a;
  final frags = <(int, int)>[];
  for (var i = 0; i < quarters.length; i++) {
    final (s, a) = quarters[i];
    final end = i + 1 < quarters.length ? pos(quarters[i + 1].$1, quarters[i + 1].$2) - 1 : pos(114, ayahCounts[113]);
    final lo = pos(s, a) > pos(surah, 1) ? pos(s, a) : pos(surah, 1);
    final hi = end < pos(surah, count) ? end : pos(surah, count);
    if (lo <= hi) frags.add((lo - surah * 1000, hi - surah * 1000));
  }
  if (frags.isEmpty) return [UnitDef(rubId(1), 1, count)];
  while (frags.length > 1) {
    final k = frags.indexWhere((f) => f.$2 - f.$1 + 1 < minFragment);
    if (k < 0) break;
    if (k > 0) {
      frags[k - 1] = (frags[k - 1].$1, frags[k].$2);
      frags.removeAt(k);
    } else {
      frags[1] = (frags[0].$1, frags[1].$2);
      frags.removeAt(0);
    }
  }
  return [
    for (var i = 0; i < frags.length; i++)
      UnitDef(rubId(i + 1), i == 0 ? 1 : frags[i].$1, i == frags.length - 1 ? count : frags[i].$2),
  ];
}

List<List<UnitDef>> allUnits(List<int> ayahCounts, List<(int, int)> quarters) => [
  for (var s = 1; s <= 114; s++)
    s >= UnitRules.cutoffSurah ? [UnitDef('$s', 1, ayahCounts[s - 1])] : rubUnitsFor(s, ayahCounts, quarters),
];

bool unitsCover(List<UnitDef> units, int count) {
  var next = 1;
  for (final u in units) {
    if (u.from != next || u.to < u.from) return false;
    next = u.to + 1;
  }
  return next == count + 1;
}

/// Scopes for the "I know this" test. A surah of up to 15 ayahs is one scope.
/// A longer one is always split, so ten questions can never mark a whole long
/// surah as known: by its Rub' units, and any scope still over 15 ayahs into
/// near-equal parts.
List<UnitDef> testScopes(List<UnitDef> units, {int max = UnitRules.wholeSurahTestMax}) => [
  for (final u in units)
    if (u.length <= max)
      u
    else
      ...() {
        final parts = (u.length / max).ceil();
        final out = <UnitDef>[];
        var from = u.from;
        for (var p = 0; p < parts; p++) {
          final size = ((u.to - from + 1) / (parts - p)).ceil();
          out.add(UnitDef('${u.id}.${p + 1}', from, from + size - 1));
          from += size;
        }
        return out;
      }(),
];
