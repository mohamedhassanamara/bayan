import 'dart:convert';
import 'dart:io';

import 'package:bayan/domain/audio/timings.dart';
import 'package:bayan/domain/course.dart';
import 'package:bayan/domain/dates.dart';
import 'package:bayan/domain/gamification.dart';
import 'package:bayan/domain/placement.dart';
import 'package:bayan/domain/quran/markup.dart';
import 'package:bayan/domain/quran/scramble.dart';
import 'package:bayan/domain/quran/text.dart';
import 'package:bayan/domain/srs.dart';
import 'package:bayan/domain/streak.dart';
import 'package:bayan/domain/tajweed/tajweed.dart';
import 'package:bayan/domain/units.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('dates', () {
    test('whole calendar days across daylight saving and leap years', () {
      expect(addDays('2025-03-08', 2), '2025-03-10');
      expect(addDays('2025-11-01', 2), '2025-11-03');
      expect(addDays('2024-02-28', 2), '2024-03-01');
      expect(daysBetween('2025-03-01', '2025-04-01'), 31);
      expect(toDay(DateTime(2025, 3, 9, 23, 30)), '2025-03-09');
    });
  });

  group('spaced repetition', () {
    const t0 = '2025-01-01';
    test('good climbs 7, 14, 30', () {
      var s = Schedule.fresh(t0);
      expect(s.due, '2025-01-03');
      s = s.review(Rating.good, '2025-01-03');
      expect((s.stage, s.due), (1, '2025-01-10'));
      s = s.review(Rating.good, '2025-01-10');
      expect((s.stage, s.due), (2, '2025-01-24'));
      s = s.review(Rating.good, '2025-01-24');
      expect((s.stage, s.due), (3, '2025-02-23'));
    });
    test('hesitant repeats, missed drops two stages and is weak until good', () {
      var s = Schedule.fresh(t0).review(Rating.good, '2025-01-03').review(Rating.hesitant, '2025-01-10');
      expect((s.stage, s.due, s.weak), (1, '2025-01-17', false));
      s = const Schedule(stage: 4, due: '2025-05-01').review(Rating.missed, '2025-05-01');
      expect((s.stage, s.due, s.weak, s.lapses, s.isMastered, s.reviewLevel), (2, '2025-05-02', true, 1, false, 50));
      s = s.review(Rating.hesitant, '2025-05-02');
      expect(s.weak, isTrue);
      s = s.review(Rating.good, '2025-05-16');
      expect((s.weak, s.stage), (false, 3));
      expect(Schedule.fresh(t0).review(Rating.missed, t0).stage, 0);
    });
    test('late reviews schedule from the review day; oldest due first', () {
      final items = {
        (surah: 2, ayah: 5): Schedule.fresh('2025-01-01'),
        (surah: 1, ayah: 1): Schedule.fresh('2025-01-05'),
        (surah: 3, ayah: 1): Schedule.fresh('2025-03-01'),
      };
      expect(dueRefs(items, '2025-02-01'), [(surah: 2, ayah: 5), (surah: 1, ayah: 1)]);
      expect(items.values.first.review(Rating.good, '2025-02-01').due, '2025-02-08');
    });
    test('tested: mastered at once, 3 days, then 7 and 14; a miss ends it', () {
      var s = Schedule.tested(t0);
      expect((s.isMastered, s.due), (true, '2025-01-04'));
      s = s.review(Rating.good, '2025-01-04');
      expect((s.due, s.isMastered), ('2025-01-11', true));
      expect(s.review(Rating.good, '2025-01-11').due, '2025-01-25');
      final m = Schedule.tested(t0).review(Rating.missed, '2025-01-04');
      expect((m.isMastered, m.source), (false, LearnSource.lesson));
    });
    test('review level and suggestion threshold', () {
      expect([for (final st in [0, 1, 2, 9]) Schedule(stage: st, due: t0).reviewLevel], [50, 75, 100, 100]);
      const weak = Schedule(stage: 0, due: t0, weak: true);
      expect(shouldSuggestReview([weak, weak, weak], t0), isFalse);
      expect(shouldSuggestReview([weak, weak, weak, weak], t0), isTrue);
    });
  });

  group('streak', () {
    test('rest days keep it alive without adding', () {
      final s = computeStreak(['2025-01-01', '2025-01-03'], '2025-01-03');
      expect((s.current, s.restLeft), (2, 1));
      expect(s.restDays, ['2025-01-02']);
    });
    test('two rests allowed, a third restarts, today never breaks', () {
      expect(computeStreak(['2025-01-01', '2025-01-04'], '2025-01-04').current, 2);
      expect(computeStreak(['2025-01-01', '2025-01-05'], '2025-01-05').current, 1);
      expect(computeStreak(['2025-01-01', '2025-01-02'], '2025-01-03').current, 2);
      expect(computeStreak([], '2025-01-01').current, 0);
    });
    test('rests free up after 14 days', () {
      final days = ['2025-01-01', '2025-01-03', '2025-01-05'];
      for (var d = '2025-01-06'; d.compareTo('2025-01-30') <= 0; d = addDays(d, 1)) {
        days.add(d);
      }
      final s = computeStreak(days, '2025-01-30');
      expect((s.current, s.restLeft), (28, 2));
    });
    test('excused days use no rest day and never break it', () {
      final s = computeStreak(['2025-01-01', '2025-01-10'], '2025-01-10', excused: {for (var i = 2; i < 10; i++) '2025-01-0$i'});
      expect((s.current, s.restLeft), (2, 2));
    });
  });

  test('course order and soft locks', () {
    expect(courseOrder.take(3), [1, 114, 113]);
    expect(courseOrder.last, 2);
    expect([for (final s in courseOrder) courseIndex(s)], List.generate(114, (i) => i));
    final counts = List.filled(114, 2);
    int l(int s) => s == 1 ? 2 : (s == 114 ? 1 : 0);
    expect([1, 114, 113].map((s) => surahStatus(s, counts, l)), [SurahStatus.done, SurahStatus.active, SurahStatus.locked]);
  });

  test('a long surah can never be tested as a whole', () {
    expect(testScopes(const [UnitDef('114', 1, 6)]).length, 1);
    expect(testScopes(const [UnitDef('100', 1, 15)]).length, 1);
    final s = testScopes(const [UnitDef('78', 1, 40)]);
    expect(s.map((u) => u.length), [14, 13, 13]);
    expect(s.first.id, '78.1');
  });

  test('badges', () {
    final counts = List.filled(114, 3);
    final learned = List.filled(114, 0)..[111] = 3;
    expect(earnedBadges(learnedPerSurah: learned, ayahCounts: counts, longestStreak: 7, anyTested: false), {BadgeId.firstAyah, BadgeId.firstSurah, BadgeId.streak7});
  });

  test('pause signs attach to the word before, and tiles show the bare word', () {
    // built from code points: test data, not Quran text
    const w = 'ab\u0628 \u06DA cd\u0628';
    expect(splitWords(w), ['ab\u0628 \u06DA', 'cd\u0628']);
    expect(coreWords(w), ['ab\u0628', 'cd\u0628']);
    expect(clusters('\u0628\u0650\u0633\u0652'), ['\u0628\u0650', '\u0633\u0652']);
  });

  test('rounds cover every length, 4 to 8 words', () {
    for (var n = 1; n <= 130; n++) {
      final r = planRounds(List.generate(n, (i) => 'w$i'));
      expect(r.expand((x) => x.tiles).length, n);
      if (n > 8) expect(r.every((x) => x.length <= 8 && x.length >= 4), isTrue, reason: '$n');
    }
    for (var s = 0; s < 200; s++) {
      expect(seededShuffle([1, 2], s), [2, 1]);
    }
  });

  test('tajweed markup parser is strict', () {
    expect(parseTaggedText('ab[x[cd]ef').plain, 'abcdef');
    for (final bad in ['[x[ab', 'ab]', '[1[a]', '[x[]']) {
      expect(() => parseTaggedText(bad), throwsFormatException);
    }
  });

  test('quiz options', () {
    final o = makeOptions('q', ['n', 'm', 'o', 'p', 'q', 'g'], 5);
    expect(o.length, 4);
    expect(o.where((x) => x == 'q').length, 1);
  });

  test('timings', () {
    final t = WordTimings(normalizeSegments([[0, 1, 100, 500], [1, 2, 510, 900], [2, 3, 1200, 1800]], 3)!);
    expect([0, 100, 505, 510, 1000, 99999].map(t.wordAt), [-1, 0, 0, 1, 1, 2]);
    expect(normalizeSegments([[0, 1, 0, 500], [1, 2, 400, 900]], 2), isNull);
    expect(normalizeSegments([[0, 1, 0, 5]], 2), isNull);
    expect(repeatGap(const Duration(seconds: 4), 2, 1.5), const Duration(seconds: 3));
  });

  test('placement questions are solvable and exact on real surahs', () {
    final quran = jsonDecode(File('assets/quran/quran.json').readAsStringSync())['surahs'] as List;
    for (final s in [1, 2, 36, 55, 67, 103, 108, 112]) {
      final texts = (quran[s - 1]['ayahs'] as List).cast<String>();
      final ayahs = [for (var i = 0; i < texts.length; i++) TestAyah(i + 1, texts[i])];
      for (var seed = 1; seed <= 6; seed++) {
        for (final q in buildTest(ayahs, sampleScope(1, ayahs.length), seed)) {
          final words = ayahs[q.ayah - 1].words;
          switch (q) {
            case NextQuestion():
              expect(q.options.toSet().length, q.options.length);
              expect(q.options.length, greaterThanOrEqualTo(3));
              expect(q.options.contains(q.ayah), isFalse);
              expect({for (final o in q.options) ayahs[o - 1].text}.length, q.options.length);
              expect(q.check(q.answer), isTrue);
            case RebuildQuestion():
              expect(q.check(List.generate(words.length, (i) => i)), isTrue);
              expect(q.tiles.where((t) => !t.real).every((t) => !words.contains(t.text)), isTrue);
              expect(q.tiles.length, greaterThanOrEqualTo(words.length * 2));
            case FillQuestion():
              expect(q.check(words, {for (final i in q.hidden) i: i}), isTrue);
              expect(q.check(words, {for (final i in q.hidden) i: q.bank.firstWhere((t) => !t.real).id}), isFalse);
            case OrderQuestion():
              expect(q.check(q.answer, ayahs), isTrue);
              expect(q.check(q.items, ayahs), isFalse);
          }
        }
      }
    }
    expect([isPass(7, 7), isPass(6, 7), isPass(9, 10), isPass(8, 10), isPass(0, 0)], [true, false, true, false, false]);
  });
}
