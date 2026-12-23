import 'dart:convert';
import 'dart:io';

import 'package:bayan/data/backup.dart';
import 'package:bayan/data/db.dart';
import 'package:bayan/data/progress.dart';
import 'package:bayan/data/quran.dart';
import 'package:bayan/data/clock.dart';
import 'package:bayan/data/settings.dart';
import 'package:bayan/design/verse.dart';
import 'package:bayan/domain/config.dart';
import 'package:bayan/domain/dates.dart';
import 'package:bayan/features/reader/reader_screen.dart';
import 'package:bayan/features/lesson/commentary_view.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

void main() {
  setUpAll(loadTestData);
  var now = DateTime(2026, 3, 10, 13);
  late AppDatabase db;
  late ProviderContainer box;
  ProgressStore store() => box.read(progressProvider.notifier);
  Progress state() => box.read(progressProvider);
  setUp(() {
    now = DateTime(2026, 3, 10, 13);
    db = AppDatabase(NativeDatabase.memory());
    box = ProviderContainer(overrides: [quranProvider.overrideWithValue(quran), dbProvider.overrideWithValue(db), nowProvider.overrideWithValue(() => now), initialProgressProvider.overrideWithValue(const Progress())]);
  });
  tearDown(() async {
    await pumpEventQueue();
    box.dispose();
    await db.close();
  });

  test('one ayah read makes the day active and counts once', () async {
    expect(store().readAyah((surah: 2, ayah: 255)), isTrue);
    expect(store().readAyah((surah: 2, ayah: 255)), isFalse);
    final d = state().days[toDay(now)]!;
    expect((d.ayahs, d.pages, d.goalSteps, d.active), (1, 0, 0, true));
    expect(state().streak(toDay(now)).current, 1);
    expect(state().ayahs, isEmpty, reason: 'reading is not memorizing');
    await pumpEventQueue();
    expect((await loadProgress(db)).days[toDay(now)]!.ayahs, 1);
  });

  test('a page read ayah by ayah over two days counts and moves the khatma', () {
    store().setKv('khatma', {'start': '2026-03-10', 'days': 30, 'next': 2});
    final page = quran.page(2);
    for (final r in page.take(2)) {
      store().readAyah(r);
    }
    expect(state().days[toDay(now)]!.pages, 0);
    now = now.add(const Duration(days: 1));
    box.invalidate(todayProvider);
    for (final r in page.skip(2)) {
      store().readAyah(r);
    }
    expect(state().days[toDay(now)]!.pages, 1);
    expect((state().kv['khatma'] as Map)['next'], 3);
    expect(state().kv['openPages'], isEmpty);
    expect(state().streak(toDay(now)).current, 2);
  });

  test('longer ayahs need longer, within limits', () {
    expect(ReadRules.ayahSeconds(1), ReadRules.ayahMinSeconds);
    expect(ReadRules.ayahSeconds(30), 10);
    expect(ReadRules.ayahSeconds(128), ReadRules.ayahMaxSeconds);
  });

  test('a backup from before ayah counts still opens', () {
    final old = jsonEncode({'app': 'bayan', 'version': backupVersion, 'days': [{'day': '2026-03-01', 'lessons': 1, 'reviews': 0, 'pages': 2, 'nur': 5, 'excused': false}]});
    expect(parseBackup(old, quran.counts).days.single.ayahs, 0);
  });

  test('a version 3 database gains the column and keeps its days', () async {
    final v3 = AppDatabase(NativeDatabase.memory(setup: (d) {
      d.execute('CREATE TABLE day_rows (day TEXT NOT NULL PRIMARY KEY, lessons INTEGER NOT NULL DEFAULT 0, reviews INTEGER NOT NULL DEFAULT 0, pages INTEGER NOT NULL DEFAULT 0, nur INTEGER NOT NULL DEFAULT 0, excused INTEGER NOT NULL DEFAULT 0)');
      d.execute("INSERT INTO day_rows (day, lessons, pages) VALUES ('2026-03-01', 2, 3)");
      d.execute('PRAGMA user_version = 3');
    }));
    final r = await v3.select(v3.dayRows).getSingle();
    expect((r.lessons, r.pages, r.ayahs), (2, 3, 0));
    await v3.close();
  });

  Finder card() => find.byType(CommentaryView);

  testWidgets('reader opens on one ayah, counts it, and turns to the next', (t) async {
    final app = await pumpLook(t, Look.light, () => const ReaderScreen(start: (surah: 67, ayah: 1)));
    expect(t.widget<CommentaryView>(card()).ayah, (surah: 67, ayah: 1));
    expect(find.text('1 of 30'), findsOneWidget);
    expect(find.textContaining('AI'), findsNothing);
    await t.pump(const Duration(seconds: ReadRules.ayahMaxSeconds));
    final today = toDay(DateTime(2026, 3, 10));
    expect(app.container.read(progressProvider).days[today]!.ayahs, 1);
    await t.tap(find.bySemanticsLabel('Next ayah'));
    await settle(t);
    expect(find.text('2 of 30'), findsOneWidget);
    expect(app.container.read(progressProvider).kv['lastRead'], {'s': 67, 'a': 2});
    await t.pump(const Duration(seconds: ReadRules.ayahMaxSeconds));
    expect(app.container.read(progressProvider).days[today]!.ayahs, 2);
    // switching layout stays on the same page
    app.container.read(settingsProvider.notifier).put(Prefs.readLayout, 'pages');
    await settle(t);
    expect(t.widget<MushafPage>(find.byType(MushafPage)).page, quran.pageOf((surah: 67, ayah: 2)));
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('an ayah without commentary says it is coming soon', (t) async {
    // the first ayah that has no shipped card at the moment
    final shipped = {
      for (final f in Directory('assets/commentary').listSync(recursive: true).whereType<File>().where((f) => RegExp(r'/\d{3}/rub_\d+\.json$').hasMatch(f.path)))
        for (final Map<String, dynamic> j in [jsonDecode(f.readAsStringSync())])
          for (final a in (j['ayahs'] as Map).keys) (surah: j['surah'] as int, ayah: int.parse(a as String)),
    };
    final open = [for (var s = 1; s <= 114; s++) for (var a = 1; a <= quran.surah(s).count; a++) if (!shipped.contains((surah: s, ayah: a))) (surah: s, ayah: a)];
    if (open.isEmpty) return;
    await pumpLook(t, Look.light, () => ReaderScreen(start: open.first));
    expect(find.text('Commentary for this ayah is coming soon.'), findsOneWidget);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });

  testWidgets('tajweed colours are on, and a coloured letter opens its rule', (t) async {
    final app = await pumpLook(t, Look.light, () => const ReaderScreen(start: (surah: 67, ayah: 2)));
    VerseText verse() => t.widget<VerseText>(find.byType(VerseText).first);
    expect(verse().spans, isNotEmpty);
    verse().onSpanTap!(verse().spans.first);
    await settle(t);
    expect(verse().selectedSpan, isNotNull);
    expect(find.byType(BottomSheet), findsOneWidget);
    Navigator.pop(t.element(find.byType(BottomSheet)));
    await settle(t);
    expect(verse().selectedSpan, isNull);
    await t.tap(find.bySemanticsLabel(RegExp('Bookmark, note or share')));
    await settle(t);
    expect(find.text('Memorize this'), findsOneWidget);
    Navigator.pop(t.element(find.byType(BottomSheet)));
    await settle(t);
    app.container.read(settingsProvider.notifier).put(Prefs.readTajweed, false);
    await settle(t);
    expect(verse().spans, isEmpty);
    await t.pumpWidget(const SizedBox());
    await t.pump(const Duration(seconds: 1));
  });
}
