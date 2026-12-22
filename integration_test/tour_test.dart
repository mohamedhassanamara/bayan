// Shows the finished app with sample progress, for the landing page's pictures.
// Uses a database in memory, so nothing on the phone changes. Driven by tool/landing_media.sh.
import 'package:bayan/data/clock.dart';
import 'package:bayan/data/db.dart';
import 'package:bayan/data/quran.dart';
import 'package:bayan/data/settings.dart';
import 'package:bayan/domain/dates.dart';
import 'package:bayan/domain/quran/text.dart';
import 'package:bayan/l10n/app_localizations.dart';
import 'package:bayan/main.dart';
import 'package:bayan/data/progress.dart';
import 'package:bayan/router.dart';
import 'package:bayan/services/audio.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart' show Locale, UniqueKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

import '../test/support/sample.dart';

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  testWidgets('tour', (t) async {
    tzdata.initializeTimeZones();
    final (quran, guide) = await loadQuran();
    final audio = await initAudio();
    final d = DateTime.now(), now = DateTime(d.year, d.month, d.day, 13, 20), today = toDay(now);
    Future<void> wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

    for (final lang in ['en', 'ar']) {
      final db = AppDatabase(NativeDatabase.memory());
      final l = lookupAppLocalizations(Locale(lang));
      await t.pumpWidget(ProviderScope(
        key: UniqueKey(),
        overrides: [
          quranProvider.overrideWithValue(quran), tajweedGuideProvider.overrideWithValue(guide), dbProvider.overrideWithValue(db),
          initialSettingsProvider.overrideWithValue(Settings({'theme': 'light', 'locale': lang, 'onboarded': true, 'readTajweed': true, ...tunis})),
          initialProgressProvider.overrideWithValue(sampleProgress(today)),
          nowProvider.overrideWithValue(() => now),
          audioHandlerProvider.overrideWithValue(audio.$1), audioFolderProvider.overrideWithValue(audio.$2),
        ],
        child: const BayanApp(),
      ));
      final router = ProviderScope.containerOf(t.element(find.byType(BayanApp)), listen: false).read(routerProvider);
      Future<void> shot(String name) async {
        await wait(2200);
        debugPrint('SHOT $name-$lang');
        await wait(2500);
      }

      Future<void> tap(Finder f, [int after = 700]) async {
        final end = DateTime.now().add(const Duration(seconds: 10));
        while (f.evaluate().isEmpty) {
          if (DateTime.now().isAfter(end)) fail('$f');
          await wait(100);
        }
        await t.ensureVisible(f.last);
        await wait(150);
        await t.tap(f.last);
        await wait(after);
      }

      router.go('/home');
      await shot('home');
      router.go('/garden');
      await shot('garden');
      for (final (route, name) in [('/garden/113', 'tree'), ('/reader/18/10', 'read'), ('/prayer', 'prayer')]) {
        router.push(route);
        await shot(name);
        router.pop();
        await wait(500);
      }
      router.push('/tasbih');
      await wait(1200);
      for (var i = 0; i < 12; i++) {
        await t.tapAt(t.getCenter(find.byType(BayanApp)) + const Offset(0, 40));
        await wait(180);
      }
      await shot('tasbih');
      router.pop();
      await wait(700);

      // a lesson, recorded
      const r = (surah: 112, ayah: 3);
      router.push('/lesson/112/3');
      await wait(1800);
      debugPrint('REC lesson-$lang');
      await wait(2600);
      await tap(find.text(l.toOrder), 1100);
      final words = coreWords(quran.text(r));
      for (final w in words) {
        await tap(find.text(w), 550);
      }
      await wait(900);
      await tap(find.text(l.toMemory), 1300);
      for (var level = 0; level < 3; level++) {
        for (var i = 0; i < 16 && find.text(l.levelNext).evaluate().isEmpty; i++) {
          await t.tap(find.text(words[i % words.length]).last, warnIfMissed: false);
          await wait(420);
        }
        await tap(find.text(l.levelNext), 900);
      }
      await wait(900);
      debugPrint('CUT lesson-$lang');
      await wait(2500);
      router.go('/home');
      await wait(500);
    }
    expect(t.takeException(), isNull);
  }, timeout: const Timeout(Duration(minutes: 8)));
}
