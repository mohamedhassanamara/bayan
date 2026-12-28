// Shows the finished app with sample progress, for the landing page's pictures.
// Uses a database in memory, so nothing on the phone changes. Driven by tool/landing_media.sh.
import 'package:bayan/data/clock.dart';
import 'package:bayan/data/db.dart';
import 'package:bayan/data/quran.dart';
import 'package:bayan/data/settings.dart';
import 'package:bayan/domain/dates.dart';
import 'package:bayan/features/shell.dart';
import 'package:bayan/features/understand/similar.dart';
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
import 'package:go_router/go_router.dart';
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
    final d = DateTime.now();
    Future<void> wait(int ms) => Future<void>.delayed(Duration(milliseconds: ms));

    for (final lang in ['en', 'ar']) {
      final l = lookupAppLocalizations(Locale(lang));
      late GoRouter router;
      late ProviderContainer app;

      /// The app from its first frame, at a time of day.
      Future<void> open(int h, int m) async {
        final now = DateTime(d.year, d.month, d.day, h, m);
        debugPrint('TIME ${'$h'.padLeft(2, '0')}:${'$m'.padLeft(2, '0')}');
        await t.pumpWidget(ProviderScope(
          key: UniqueKey(),
          overrides: [
            quranProvider.overrideWithValue(quran), tajweedGuideProvider.overrideWithValue(guide), dbProvider.overrideWithValue(AppDatabase(NativeDatabase.memory())),
            initialSettingsProvider.overrideWithValue(Settings({'theme': 'light', 'locale': lang, 'onboarded': true, 'readTajweed': true, 'readLayout': 'pages', ...tunis})),
            initialProgressProvider.overrideWithValue(sampleProgress(toDay(now))),
            nowProvider.overrideWithValue(() => now),
            audioHandlerProvider.overrideWithValue(audio.$1), audioFolderProvider.overrideWithValue(audio.$2),
          ],
          child: const BayanApp(),
        ));
        app = ProviderScope.containerOf(t.element(find.byType(BayanApp)), listen: false);
        router = app.read(routerProvider);
        await wait(700);
      }

      Future<void> shot(String name, [int settle = 1500]) async {
        await wait(settle);
        debugPrint('SHOT $name-$lang');
        await wait(1500);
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

      // Home through one day in Tunis
      for (final (name, h, m) in [('fajr', 6, 20), ('asr', 15, 10), ('maghrib', 17, 30), ('isha', 20, 30), ('dhuhr', 13, 20)]) {
        await open(h, m);
        router.go('/home');
        await shot('home-$name', 2200);
      }

      router.go('/learn');
      await shot('learn', 2200);
      for (final (route, name) in [('/reader/18/10', 'read'), ('/prayer', 'prayer'), ('/academy', 'academy'), ('/adhkar', 'adhkar'), ('/stats', 'stats')]) {
        router.push(route);
        await shot(name);
        router.pop();
        await wait(500);
      }
      openSimilar(t.element(find.byType(NavBar)), (surah: 2, ayah: 35));
      await shot('similar');
      rootKey.currentState!.pop();
      await wait(700);
      // a lesson, picture by picture
      const r = (surah: 112, ayah: 3);
      router.push('/lesson/112/3');
      if (find.text(l.introStart).evaluate().isNotEmpty) await tap(find.text(l.introStart), 900);
      await tap(find.text(l.toMeaning), 900);
      await shot('lesson-00');
      router.pop();
      await wait(900);
      app.read(progressProvider.notifier).saveDraft(r, {'stage': 1, 'reached': 1});
      router.push('/lesson/112/3');
      await wait(900);
      await shot('lesson-01', 300);
      final words = coreWords(quran.text(r));
      for (final (i, w) in words.indexed) {
        await tap(find.text(w), 700);
        await shot('lesson-0${i + 2}', 300);
      }
      await tap(find.text(l.toMemory), 1000);
      for (var level = 0; level < 4; level++) {
        await shot('lesson-${'${level + 6}'.padLeft(2, '0')}', 500);
        if (level == 3) break;
        for (var i = 0; i < 16 && find.text(l.levelNext).evaluate().isEmpty; i++) {
          await t.tap(find.text(words[i % words.length]).last, warnIfMissed: false);
          await wait(420);
        }
        await tap(find.text(l.levelNext), 900);
      }
      router.pop();
      await wait(900);
      app.read(progressProvider.notifier).saveDraft(r, {'stage': 3, 'reached': 3, 'ordered': true, 'level': 3, 'ratings': {'25': 'good', '50': 'good', '75': 'good', '100': 'good'}, 'prayer': 'isha'});
      router.push('/lesson/112/3');
      await shot('lesson-10');
      await tap(find.text(l.toLive), 900);
      await shot('lesson-11');
      await tap(find.text(l.finishLesson), 2200);
      await shot('lesson-12');
    }
    expect(t.takeException(), isNull);
  }, timeout: const Timeout(Duration(minutes: 8)));
}
