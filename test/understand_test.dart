import 'dart:convert';
import 'dart:io';

import 'package:bayan/domain/config.dart';
import 'package:bayan/domain/quran/letters.dart';
import 'package:bayan/domain/quran/scramble.dart';
import 'package:bayan/domain/quran/similar.dart';
import 'package:bayan/domain/quran/text.dart';
import 'package:bayan/domain/understand.dart';
import 'package:flutter_test/flutter_test.dart';

String nnn(int n) => n.toString().padLeft(3, '0');
dynamic load(String f) => jsonDecode(File('assets/$f').readAsStringSync());

void main() {
  final surahs = [for (final s in (load('quran/quran.json') as Map)['surahs'] as List) ((s as Map)['ayahs'] as List).cast<String>()];
  final flat = [for (final s in surahs) ...s];
  final similar = [for (var s = 1; s <= 114; s++) for (final a in load('similar/${nnn(s)}.json') as List) [for (final x in a as List) Similar.fromJson(x as List)]];
  final starts = [for (var s = 0, at = 0; s < 114; at += surahs[s++].length) at];
  int at(int s, int a) => starts[s - 1] + a - 1;

  test('the similar ayahs are what the finder finds in this text', () {
    expect(jsonEncode(findSimilar(flat)), jsonEncode(similar));
  });

  test('similar ayahs: every shared part is really shared, both ways round', () {
    expect(similar, hasLength(6236));
    for (final (i, list) in similar.indexed) {
      final a = coreWords(flat[i]);
      expect(list.map((s) => s.other).toSet(), hasLength(list.length));
      for (final s in list) {
        final b = coreWords(flat[s.other]);
        final d = differences(s, a, b);
        expect(s.other, isNot(i));
        expect(d.a.every((x) => x >= 0 && x < a.length) && d.b.every((x) => x >= 0 && x < b.length), isTrue);
        final la = a.map(lettersOf).toList(), lb = b.map(lettersOf).toList();
        switch (s.kind) {
          case Likeness.same:
            expect(la, lb);
            // repeated word for word, apart from how words join
            expect([for (var k = 0; k < a.length; k++) sameReading(a[k], b[k])], everyElement(isTrue));
          case Likeness.near:
            expect(d.a.length + d.b.length, greaterThan(0));
            expect([for (var k = 0; k < a.length; k++) if (!d.a.contains(k)) la[k]], [for (var k = 0; k < b.length; k++) if (!d.b.contains(k)) lb[k]]);
          default:
            expect(la.sublist(s.from, s.from + s.length), lb.sublist(s.otherFrom, s.otherFrom + s.length));
            expect(d.a.any((k) => k >= s.from && k < s.from + s.length), isFalse);
        }
        if (s.kind == Likeness.near || s.kind == Likeness.same) expect(similar[s.other].length >= SimilarRules.most || similar[s.other].any((x) => x.other == i), isTrue);
      }
    }
  });

  test('pairs every memorizer knows are found', () {
    bool has(int s, int a, int s2, int a2) => similar[at(s, a)].any((x) => x.other == at(s2, a2));
    expect(has(2, 35, 7, 19) && has(2, 48, 2, 123) && has(2, 58, 7, 161) && has(2, 62, 5, 69) && has(3, 51, 43, 64) && has(6, 151, 17, 33) && has(109, 3, 109, 5), isTrue);
    expect(similar[at(55, 13)].where((s) => s.kind == Likeness.same), hasLength(30));
  });

  test('a changed vowel is a difference, a joined letter is not', () {
    expect(sameReading('مَن', 'مِن'), isFalse);
    expect(sameReading('مِن', 'مِّنَ'), isTrue);
    expect(compareWords(['ءَامَنُوا', 'بِهِ'], ['ءَامِنُوا', 'بِهِ']).a, {0});
  });

  for (final ar in [true, false]) {
    test('fair questions for the whole Quran, ${ar ? 'Arabic' : 'English'}', () {
      var match = 0, pick = 0, none = 0;
      for (var s = 1; s <= 114; s++) {
        final meanings = ((load('published/mukhtasar-${ar ? 'ar' : 'en'}/${nnn(s)}.json') as Map)['texts'] as List).cast<String?>();
        final words = ar ? (load('published/word-meanings/${nnn(s)}.json') as Map)['texts'] as List : load('words/${nnn(s)}.json') as List;
        for (var a = 1; a <= meanings.length; a++) {
          final w = coreWords(surahs[s - 1][a - 1]), list = (words[a - 1] as List?)?.cast<String?>();
          final m = list == null ? null : matchWords(w, list, seedFor(s, a));
          if (m != null) {
            match++;
            expect(m.words.length, inInclusiveRange(3, 4));
            expect(m.shown.toSet(), m.words.toSet());
            expect('${m.shown}', isNot('${m.words}'));
            for (final (i, x) in m.words.indexed) {
              expect(list![x]!.length, lessThanOrEqualTo(CheckRules.pairLength));
              for (final y in m.words.skip(i + 1)) {
                if (tooAlike(list[x]!, list[y]!) || lettersOf(w[x]) == lettersOf(w[y])) fail('$s:$a offers two right answers');
              }
            }
          }
          final skip = {for (final x in similar[at(s, a)]) if (x.kind == Likeness.same || x.kind == Likeness.near) x.other - starts[s - 1]};
          final p = pickMeaning(meanings, a - 1, seedFor(s, a), skip: skip);
          if (p != null) {
            pick++;
            expect(p.where((i) => i == a - 1), hasLength(1));
            expect(p.toSet().intersection(skip), isEmpty);
            for (final (i, x) in p.indexed) {
              for (final y in p.skip(i + 1)) {
                if (tooAlike(meanings[x]!, meanings[y]!)) fail('$s:$a offers two alike meanings');
              }
            }
            expect(pickMeaning(meanings, a - 1, seedFor(s, a), skip: skip), p, reason: 'the same question every time');
          }
          if (m == null && p == null) none++;
        }
      }
      // ignore: avoid_print
      print('${ar ? 'ar' : 'en'}: words $match, meaning $pick, no question $none');
      expect(none, lessThan(30));
    });
  }
}
