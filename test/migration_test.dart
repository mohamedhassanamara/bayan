import 'dart:convert';
import 'dart:io';

import 'package:bayan/data/backup.dart';
import 'package:bayan/data/db.dart';
import 'package:bayan/data/progress.dart';
import 'package:bayan/domain/config.dart';
import 'package:bayan/domain/srs.dart';
import 'package:bayan/services/content_pack.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show SizedBox;
import 'package:sqlite3/sqlite3.dart';

import 'support/harness.dart';

/// Everything a learner made with the version that still had AI commentary.
Future<void> fill(AppDatabase db) async {
  await db.into(db.ayahRows).insert(AyahRowsCompanion.insert(surah: 112, ayah: 1, learnedOn: '2026-12-01', stage: 2, due: '2027-01-03', source: 'lesson', lapses: const Value(1), prayer: const Value('fajr'), actions: const Value('["An old suggestion"]'), journal: const Value('My own words')));
  await db.into(db.reviewRows).insert(ReviewRowsCompanion.insert(surah: 112, ayah: 1, day: '2026-12-03', rating: 'good'));
  for (final d in ['2026-12-01', '2026-12-02', '2026-12-03']) {
    await db.into(db.dayRows).insert(DayRowsCompanion.insert(day: d, lessons: const Value(1), nur: const Value(25), ayahs: const Value(4)));
  }
  await db.into(db.markRows).insert(MarkRowsCompanion.insert(surah: 2, ayah: 255, bookmarked: const Value(true), note: const Value('A private note'), updated: DateTime(2026, 12, 2)));
  await db.into(db.draftRows).insert(DraftRowsCompanion.insert(surah: 112, ayah: 2, data: jsonEncode({'stage': 2, 'reached': 2, 'level': 1, 'journal': 'half way'}), updated: DateTime(2026, 12, 3)));
  await db.into(db.badgeRows).insert(BadgeRowsCompanion.insert(badge: 'firstAyah', day: '2026-12-01'));
}

void expectKept(Progress p) {
  final a = p.ayahs[(surah: 112, ayah: 1)]!;
  expect((a.schedule.stage, a.schedule.due, a.schedule.lapses, a.learnedOn), (2, '2027-01-03', 1, '2026-12-01'));
  expect((a.prayer, a.journal, a.actions.single), ('fajr', 'My own words', 'An old suggestion'));
  expect(p.streak('2026-12-03').current, 3);
  expect(p.nur, 75);
  final m = p.marks[(surah: 2, ayah: 255)]!;
  expect((m.bookmarked, m.note), (true, 'A private note'));
  expect(p.drafts[(surah: 112, ayah: 2)]!['journal'], 'half way');
  expect(p.badges, hasLength(1));
}

void main() {
  setUpAll(loadTestData);

  test('a version 4 database keeps progress, reviews, streak, bookmarks and notes', () async {
    final dir = Directory.systemTemp.createTempSync('bayan');
    addTearDown(() => dir.deleteSync(recursive: true));
    final file = File('${dir.path}/bayan.sqlite');
    var db = AppDatabase(NativeDatabase(file));
    await fill(db);
    await db.close();
    // the only difference between version 4 and 5 is one new table
    sqlite3.open(file.path)
      ..execute('DROP TABLE understood_rows')
      ..execute('PRAGMA user_version = 4')
      ..close();

    db = AppDatabase(NativeDatabase(file));
    addTearDown(db.close);
    final p = await loadProgress(db);
    expectKept(p);
    expect(await db.select(db.reviewRows).get(), hasLength(1));
    expect(p.understood, isEmpty);
    await db.into(db.understoodRows).insert(UnderstoodRowsCompanion.insert(surah: 1, ayah: 1, day: '2026-12-28'));
    expect((await loadProgress(db)).understood, {(surah: 1, ayah: 1): '2026-12-28'});
  });

  test('the old cards leave the device, and nothing else does', () async {
    final dir = Directory.systemTemp.createTempSync('bayan');
    addTearDown(() => dir.deleteSync(recursive: true));
    File('${dir.path}/content/112.json')
      ..createSync(recursive: true)
      ..writeAsStringSync('{"schema_version": 1}');
    File('${dir.path}/audio/112001.mp3')
      ..createSync(recursive: true)
      ..writeAsStringSync('x');
    deleteOldCards(dir);
    expect(Directory('${dir.path}/content').existsSync(), isFalse);
    expect(File('${dir.path}/audio/112001.mp3').existsSync(), isTrue);
  });

  test('a backup keeps the understood ayahs, and an older one still opens', () async {
    final db = AppDatabase(NativeDatabase.memory()), other = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    addTearDown(other.close);
    await fill(db);
    await db.into(db.understoodRows).insert(UnderstoodRowsCompanion.insert(surah: 1, ayah: 1, day: '2026-12-28'));
    final file = await exportBackup(db, {}, DateTime(2026, 12, 28));
    await restoreBackup(other, parseBackup(file, quran.counts));
    var p = await loadProgress(other);
    expectKept(p);
    expect(p.understood, hasLength(1));

    final old = jsonDecode(file) as Map<String, dynamic>
      ..['version'] = 5
      ..remove('understood');
    await restoreBackup(other, parseBackup(jsonEncode(old), quran.counts));
    p = await loadProgress(other);
    expectKept(p);
    expect(p.understood, isEmpty);
    expect(() => parseBackup(jsonEncode({...old, 'understood': [{'surah': 1, 'ayah': 99, 'day': '2026-12-28'}]}), quran.counts), throwsA(isA<BackupError>()));
    expect(() => parseBackup(jsonEncode({...old, 'version': backupVersion + 1}), quran.counts), throwsA(isA<BackupError>()));
  });

  testWidgets('understanding is counted apart from memorizing', (t) async {
    final app = await pumpLook(t, Look.light, () => const SizedBox());
    final store = app.container.read(progressProvider.notifier);
    const r = (surah: 1, ayah: 1);
    expect(store.markUnderstood(r), isTrue);
    expect(store.markUnderstood(r), isFalse); // points only once
    var p = app.container.read(progressProvider);
    expect((p.nur, p.isLearned(1, 1), p.understoodIn(1)), (Nur.understood, false, 1));
    expect(p.days.values.single.active, isTrue);
    expect(p.days.values.single.goalSteps, 0);
    store.completeLesson(r);
    store.review(r, Rating.missed);
    p = app.container.read(progressProvider);
    expect((p.isLearned(1, 1), p.understoodIn(1)), (true, 1));
    await store.pending;
    await settle(t);
  });
}
