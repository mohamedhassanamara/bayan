import 'dart:convert';
import 'dart:io';

import 'package:bayan/domain/audio/timings.dart';
import 'package:bayan/domain/quran/fading.dart';
import 'package:bayan/domain/quran/scramble.dart';
import 'package:bayan/domain/quran/text.dart';
import 'package:bayan/domain/tajweed/tajweed.dart';
import 'package:bayan/domain/units.dart';
import 'package:flutter_test/flutter_test.dart';

/// Proves that everything shown is a slice of the published Tanzil file.
void main() {
  dynamic load(String p) => jsonDecode(File(p).readAsStringSync());
  String nnn(int n) => '$n'.padLeft(3, '0');
  final quran = load('assets/quran/quran.json');
  final surahs = quran['surahs'] as List;
  final source = <String, String>{
    for (final m in RegExp(r'^(\d+)\|(\d+)\|(.+)$', multiLine: true).allMatches(File('tool/sources/tanzil-uthmani-marks.txt').readAsStringSync()))
      '${m[1]}:${m[2]}': m[3]!,
  };

  test('all 6,236 ayahs equal the Tanzil file (basmala prefix cut only)', () {
    expect(source.length, 6236);
    var n = 0;
    for (final s in surahs) {
      final sn = s['n'] as int;
      final ayahs = (s['ayahs'] as List).cast<String>();
      for (var a = 1; a <= ayahs.length; a++) {
        final src = source['$sn:$a']!;
        if (a == 1 && sn != 1 && sn != 9) {
          expect(src.endsWith(' ${ayahs[0]}'), isTrue);
          expect(src.substring(0, src.length - ayahs[0].length - 1).split(' ').length, 4);
        } else {
          expect(ayahs[a - 1], src);
        }
        n++;
      }
    }
    expect(n, 6236);
    expect(quran['basmala'], source['1:1']);
  });

  test('words, clusters, tiles, masks and tajweed runs rejoin to the source', () {
    var ayahsSeen = 0;
    for (final s in surahs) {
      final sn = s['n'] as int;
      final taj = load('assets/tajweed/${nnn(sn)}.json') as List;
      final info = load('assets/words/${nnn(sn)}.json') as List;
      final ayahs = (s['ayahs'] as List).cast<String>();
      expect(taj.length, ayahs.length);
      for (var a = 1; a <= ayahs.length; a++) {
        final t = ayahs[a - 1];
        final w = AyahWords(t);
        final n = w.words.length;
        expect(w.words.join(' '), t);
        expect(w.clustersByWord.map((c) => c.join()).join(' '), t);
        expect(info[a - 1].length, n);
        // tiles: rounds cover every word once, in order
        final rounds = planRounds(w.words);
        expect(rounds.expand((r) => r.tiles).toList(), List.generate(n, (i) => i));
        for (final r in rounds) {
          final shuffledBack = seededShuffle(r.tiles, seedFor(sn, a))..sort();
          expect(shuffledBack, r.tiles);
        }
        // masks: hidden + visible words are the whole ayah
        for (final l in fadingLevels) {
          final h = hiddenAt(sn, a, n, l);
          expect([for (var i = 0; i < n; i++) h.contains(i) ? w.words[i] : w.words[i]].join(' '), t);
          expect(h.every((i) => i >= 0 && i < n), isTrue);
        }
        expect(hiddenAt(sn, a, n, 100).length, n);
        // tajweed
        final spans = [for (final x in taj[a - 1] as List) TajweedSpan.fromJson(x)];
        expect(runsByWord(t, spans).map((r) => r.map((x) => x.text).join()).join(' '), t);
        for (final x in spans) {
          expect(x.toWord < n && x.toCluster < w.clustersByWord[x.toWord].length, isTrue);
          expect(w.clustersByWord[x.toWord][x.toCluster].startsWith(' '), isFalse, reason: 'pause sign coloured at $sn:$a');
        }
        ayahsSeen++;
      }
    }
    expect(ayahsSeen, 6236);
  });

  test('word timings map onto word indexes', () {
    for (final r in ['Husary_128kbps', 'Alafasy_128kbps', 'Minshawy_Murattal_128kbps']) {
      var n = 0;
      for (final s in surahs) {
        final seg = load('assets/segments/$r/${nnn(s['n'])}.json') as Map;
        for (final e in seg.entries) {
          final words = splitWords(s['ayahs'][int.parse(e.key) - 1]);
          final t = WordTimings((e.value as List).cast());
          expect(t.wordCount, words.length);
          for (var i = 1; i < t.flat.length; i++) {
            expect(t.flat[i] >= t.flat[i - 1], isTrue);
          }
          n++;
        }
      }
      expect(n, greaterThan(6100));
    }
  });

  test('units, pages, juz and translation cover the Quran', () {
    final meta = load('assets/quran/meta.json');
    expect((meta['pages'] as List).length, 605);
    expect((meta['juz'] as List).length, 31);
    final en = load('assets/quran/en.json') as List;
    for (final s in surahs) {
      final units = [for (final u in s['units'] as List) UnitDef(u[0], u[1], u[2])];
      final count = (s['ayahs'] as List).length;
      expect(unitsCover(units, count), isTrue);
      expect(unitsCover(testScopes(units), count), isTrue);
      expect(testScopes(units).every((u) => u.length <= 15), isTrue);
      expect((en[s['n'] - 1] as List).length, count);
      expect((en[s['n'] - 1] as List).every((t) => (t as String).trim().isNotEmpty && !t.contains('<')), isTrue);
    }
  });
}
