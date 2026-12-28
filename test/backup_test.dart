import 'dart:convert';

import 'package:bayan/data/backup.dart';
import 'package:bayan/data/db.dart';
import 'package:bayan/data/progress.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/harness.dart';

Map<String, dynamic> legacy(int v) => {
  'app': 'bayan', 'exportedAt': '2026-01-05T10:00:00Z', 'ui': {'theme': 'dark', 'locale': 'ar'},
  'state': {
    'version': v,
    'settings': {'reciter': 'Alafasy_128kbps', 'speed': 0.75, 'repeatCount': 5, if (v == 1) 'tajweed': false else 'tajweedDefault': false, 'dailyGoal': 3, 'readingSize': 'L'},
    'ayahs': {
      '112:1': {
        'learnedOn': '2026-01-01', 'stage': 2, 'due': '2026-01-20', 'weak': false, 'lapses': 1, 'lastReview': '2026-01-03',
        'history': [{'day': '2026-01-01', 'kind': 'lesson'}, {'day': '2026-01-03', 'kind': 'review', 'rating': 'good'}],
        if (v > 1) ...{'source': 'lesson', 'prayer': 'fajr', 'actions': ['Recite it'], 'journal': 'note'},
      },
      '114:6': {'learnedOn': '2026-01-04', 'stage': 0, 'due': '2026-01-07', 'weak': false, 'lapses': 0, 'lastReview': null, 'history': [], 'source': 'tested'},
    },
    'activeDays': ['2026-01-01', '2026-01-02', '2026-01-03'], 'nur': 60, 'lastLesson': null,
    if (v >= 3) ...{'longestStreak': 9, 'badges': {'firstAyah': '2026-01-01'}, 'bloomSeen': ['112:1', '2:u3']},
    if (v >= 3) 'tests': {'114:1-6': {'correct': 9, 'total': 10, 'passed': true, 'date': '2026-01-04', 'known': false}},
    if (v >= 4) 'lastUnit': {'surah': 2, 'unit': 'rub_01'},
  },
};

void main() {
  setUpAll(loadTestData);
  AppDatabase open() {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    return db;
  }

  BackupProblem problem(String s) {
    try {
      parseBackup(s, quran.counts);
    } on BackupError catch (e) {
      return e.problem;
    }
    fail('accepted');
  }

  for (final v in [1, 2, 3, 4]) {
    test('web export version $v', () async {
      final db = open();
      final b = parseBackup(jsonEncode(legacy(v)), quran.counts);
      await restoreBackup(db, b);
      final p = await loadProgress(db);
      expect(p.ayahs.length, 2);
      final a = p.ayahs[(surah: 112, ayah: 1)]!;
      expect((a.schedule.stage, a.schedule.due, a.schedule.lapses), (2, '2026-01-20', 1));
      expect(a.journal, v > 1 ? 'note' : '');
      expect(p.nur, 60);
      expect(p.streak('2026-01-03').current, 3);
      expect(b.settings['reciter'], 'Alafasy_128kbps');
      expect(b.settings['tajweed'], false);
      expect((b.settings['theme'], b.settings['locale'], b.settings['verseSize']), ('dark', 'ar', 2));
      if (v >= 3) {
        expect(p.longestBefore, 9);
        expect(p.bloomed.contains('2:u3'), v >= 4);
        expect(p.tests['114:1-6']!.correct, 9);
      }
      if (v >= 4) expect(p.kv['lastUnit'], {'s': 2, 'u': 'rub_01'});
    });
  }

  test('own copy round trip, without the place', () async {
    final a = open(), b = open();
    await restoreBackup(a, parseBackup(jsonEncode(legacy(4)), quran.counts));
    final text = await exportBackup(a, {'theme': 'dark', 'lat': 36.8, 'lon': 10.1, 'place': 'Tunis', 'zone': 'Africa/Tunis'}, DateTime(2026, 2));
    expect(text.contains('Tunis') || text.contains('36.8'), isFalse);
    await restoreBackup(b, parseBackup(text, quran.counts));
    final x = await loadProgress(a), y = await loadProgress(b);
    expect(y.ayahs.length, x.ayahs.length);
    expect((y.nur, y.badges.length, y.tests.length), (x.nur, x.badges.length, x.tests.length));
    expect(y.bloomed, x.bloomed);
    expect((await b.select(b.reviewRows).get()).length, 1);
  });

  test('bad files are refused before anything is written', () {
    expect(problem('hello'), BackupProblem.notBayan);
    expect(problem('{"app":"other"}'), BackupProblem.notBayan);
    expect(problem('{"app":"bayan","version":${backupVersion + 1}}'), BackupProblem.newer);
    expect(problem(jsonEncode(legacy(5))), BackupProblem.newer);
    final bad = legacy(4);
    ((bad['state'] as Map)['ayahs'] as Map)['112:9'] = ((bad['state'] as Map)['ayahs'] as Map)['112:1'];
    expect(problem(jsonEncode(bad)), BackupProblem.damaged);
    final typed = legacy(4);
    (typed['state'] as Map)['nur'] = 'many';
    expect(problem(jsonEncode(typed)), BackupProblem.damaged);
  });

  test('a failed restore leaves the old data', () async {
    final db = open();
    final good = parseBackup(jsonEncode(legacy(4)), quran.counts);
    await restoreBackup(db, good);
    good.ayahs.add(good.ayahs.first); // duplicate key fails inside the transaction
    await expectLater(restoreBackup(db, good), throwsA(anything));
    expect((await loadProgress(db)).ayahs.length, 2);
  });

  test('erasing removes learning and keeps settings', () async {
    final db = open();
    await db.putKv('settings', '{"theme":"dark"}');
    await restoreBackup(db, parseBackup(jsonEncode(legacy(4)), quran.counts));
    await eraseProgress(db);
    final p = await loadProgress(db);
    expect((p.ayahs.length, p.nur, p.days.length, p.badges.length), (0, 0, 0, 0));
    expect((await db.select(db.kvItems).get()).single.key, 'settings');
  });
}
