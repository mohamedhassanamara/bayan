import 'dart:convert';
import 'dart:io';

import 'package:bayan/data/daily.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  late DuaLibrary lib;
  setUpAll(() async {
    await loadTestData();
    lib = DuaLibrary(jsonDecode(File('assets/duas/duas.json').readAsStringSync()) as Map<String, dynamic>);
  });

  test('every item has a reference, an occasion and a known category', () {
    expect(lib.items.length, greaterThan(70));
    expect({for (final d in lib.items) d.id}.length, lib.items.length);
    for (final d in lib.items) {
      for (final ar in [true, false]) {
        expect(d.reference(ar).length, greaterThan(5), reason: d.id);
        expect(d.occasion(ar), isNotEmpty);
        expect(RegExp('[\u0660-\u0669]').hasMatch(d.reference(ar)), isFalse);
      }
      expect(d.cats, isNotEmpty);
      expect(d.cats.every(duaCategories.contains), isTrue, reason: '${d.cats}');
      expect(d.repeat, greaterThan(0));
      // Quran is pointed to, never copied; everything else has text and meaning
      expect(d.quran.isEmpty, d.ar != null, reason: d.id);
      if (d.quran.isEmpty) expect(d.en, isNotNull);
    }
    for (final c in duaCategories) {
      expect(lib.of(c), isNotEmpty, reason: c);
    }
  });

  test('Quran items resolve by index', () {
    for (final d in lib.items.where((d) => d.quran.isNotEmpty)) {
      expect(d.ayahs(quran).every((r) => quran.isValid(r.surah, r.ayah)), isTrue, reason: d.id);
    }
  });

  test('no item copies Quran text under another name', () {
    final long = [for (final s in quran.surahs) for (var a = 1; a <= s.count; a++) DuaLibrary.foldArabic(s.text(a))].where((t) => t.length > 60).toSet();
    for (final d in lib.items) {
      final t = DuaLibrary.foldArabic(d.ar ?? '');
      expect(long.where((v) => t.contains(v)), isEmpty, reason: d.id);
    }
  });

  test('search ignores vowels and works in both languages', () {
    expect(lib.search('travel', quran), isNotEmpty);
    expect(lib.search('السفر', quran), isNotEmpty);
    expect(lib.search('اللهم', quran).length, greaterThan(10));
    expect(lib.search('x', quran), isEmpty);
  });

  test('counter phrases carry a hadith number', () {
    expect(lib.beads.length, 8);
    for (final b in lib.beads) {
      expect(hadithRef(b.book, b.number, true), contains('${b.number}'));
    }
  });
}
