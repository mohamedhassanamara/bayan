import 'dart:convert';
import 'dart:io';

import 'package:bayan/domain/gamification.dart';
import 'package:bayan/domain/orchard.dart';
import 'package:bayan/domain/placement.dart';
import 'package:bayan/domain/quran/fading.dart';
import 'package:bayan/domain/quran/scramble.dart';
import 'package:bayan/domain/srs.dart';
import 'package:bayan/domain/units.dart';
import 'package:flutter_test/flutter_test.dart';

/// Vectors exported from the original TypeScript engine: the Dart port must
/// produce the same masks, tiles, tests, trees and numbers.
void main() {
  final v = jsonDecode(File('test/fixtures/legacy_vectors.json').readAsStringSync()) as Map<String, dynamic>;
  final quran = jsonDecode(File('assets/quran/quran.json').readAsStringSync())['surahs'] as List;
  List<String> texts(int s) => (quran[s - 1]['ayahs'] as List).cast();

  test('fading masks', () {
    for (final m in v['masks'] as List) {
      final got = [for (final l in fadingLevels) hiddenAt(m['s'], m['a'], m['n'], l).toList()];
      expect(got, m['h'], reason: '${m['s']}:${m['a']}');
    }
  });
  test('tile shuffles', () {
    for (final t in v['tiles'] as List) {
      final rounds = [for (final r in t['rounds'] as List) Round(r[0], r[1])];
      for (var i = 0; i < rounds.length; i++) {
        expect(seededShuffle(rounds[i].tiles, seedFor(t['s'], t['a'], i)), t['shuf'][i]);
      }
    }
  });
  test('placement questions', () {
    for (final t in v['tests'] as List) {
      final all = texts(t['s']);
      final ayahs = [for (var i = 0; i < all.length; i++) TestAyah(i + 1, all[i])];
      final got = [
        for (final q in buildTest(ayahs, sampleScope(1, ayahs.length), t['seed']))
          switch (q) {
            NextQuestion() => {'k': 'next', 'a': q.ayah, 'v': q.options},
            RebuildQuestion() => {'k': 'rebuild', 'a': q.ayah, 'v': [for (final x in q.tiles) x.id]},
            FillQuestion() => {'k': 'fill', 'a': q.ayah, 'v': [for (final x in q.bank) x.id], 'h': q.hidden},
            OrderQuestion() => {'k': 'order', 'a': q.ayah, 'v': q.items},
          },
      ];
      expect(got, t['q'], reason: 'surah ${t['s']} seed ${t['seed']}');
    }
  });
  test('garden layout', () {
    for (final t in v['trees'] as List) {
      final s = t['s'] as int;
      final units = [for (final u in quran[s - 1]['units'] as List) UnitDef(u[0], u[1], u[2])];
      final slots = slotsFor(s, texts(s).length, units);
      expect([for (final x in slots) x.id], t['ids']);
      for (var i = 0; i < (t['xy'] as List).length; i++) {
        final (x, y) = olivePosition(s, i, slots.length);
        expect(x, closeTo(t['xy'][i][0], 1e-6));
        expect(y, closeTo(t['xy'][i][1], 1e-6));
        expect(oliveRadius(slots.length), closeTo(t['xy'][i][2], 1e-6));
      }
      final leaves = foliage(s, .5);
      expect(leaves.length, (t['leaves'] as List).length);
      expect(leaves.last.cx, closeTo((t['leaves'] as List).last[0], 1e-6));
      expect(leaves.last.r, closeTo((t['leaves'] as List).last[2], 1e-6));
    }
  });
  test('intervals and levels', () {
    expect([for (var i = 0; i < 8; i++) intervalFor(i)], v['intervals']);
    for (final l in v['levels'] as List) {
      final g = levelFor(l[0]);
      expect([g.level, g.into, g.span], [l[1], l[2], l[3]]);
    }
  });
}
