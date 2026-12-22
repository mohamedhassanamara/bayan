import 'package:bayan/domain/khatma.dart';
import 'package:bayan/domain/search.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

void main() {
  setUpAll(loadTestData);
  test('everyday spelling finds the Uthmani text', () {
    final ix = QuranIndex([for (final s in quran.surahs) ...s.ayahs]);
    List<String> f(String q) => [for (final i in ix.arabic(q)) '${quran.refAt(i).surah}:${quran.refAt(i).ayah}'];
    expect(f('العالمين'), contains('1:2'));
    expect(f('الصلاة'), contains('2:3'));
    expect(f('الحمد لله رب العالمين'), containsAll(['1:2', '10:10', '39:75']));
    expect(f('مالك يوم الدين'), ['1:4']);
    expect(f('الله لا اله الا هو الحي القيوم'), containsAll(['2:255', '3:2']));
    expect(f('السماوات والارض'), contains('2:33'));
    expect(f('قل هو الله احد'), ['112:1']);
    expect(f('xyz'), isEmpty);
  });
  test('references', () {
    expect(parseReference('2:255'), (2, 255));
    expect(parseReference(' 18 10 '), (18, 10));
    expect(parseReference('abc'), isNull);
  });
  test('khatma spreads missed days and only moves in order', () {
    var k = const Khatma(start: '2026-01-01', days: 30, next: 1);
    expect(k.portion('2026-01-01'), (1, 21));
    for (var p = 1; p <= 21; p++) {
      expect(k.doneToday('2026-01-01'), isFalse);
      k = k.read(p, '2026-01-01');
    }
    expect(k.portion('2026-01-01'), (1, 21));
    expect(k.doneToday('2026-01-01'), isTrue);
    expect(k.read(300, '2026-01-01').next, 22);
    final late = k.portion('2026-01-20'); // 11 days left for 583 pages
    expect(late, (22, 74));
    expect(const Khatma(start: '2026-01-01', days: 30, next: 600).portion('2026-05-01'), (600, 604));
    expect(const Khatma(start: '2026-01-01', days: 30, next: 605).finished, isTrue);
  });
}
