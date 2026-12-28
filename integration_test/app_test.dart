// The whole app on a simulator or emulator, with its real database, player and
// native plugins. Run: flutter test integration_test/app_test.dart -d <device>
// It clears the app's progress on that device first.
import 'package:bayan/data/clock.dart';
import 'package:bayan/data/daily.dart';
import 'package:bayan/data/lesson.dart';
import 'package:bayan/data/prayer.dart';
import 'package:bayan/data/progress.dart';
import 'package:bayan/data/quran.dart';
import 'package:bayan/data/settings.dart';
import 'package:bayan/design/verse.dart';
import 'package:bayan/domain/quran/text.dart';
import 'package:bayan/domain/srs.dart';
import 'package:bayan/features/lesson/check.dart';
import 'package:bayan/features/report/report_screen.dart';
import 'package:bayan/features/understand/meaning.dart';
import 'package:bayan/features/understand/words.dart';
import 'package:bayan/l10n/app_localizations.dart';
import 'package:bayan/l10n/app_localizations_ar.dart';
import 'package:bayan/l10n/app_localizations_en.dart';
import 'package:bayan/main.dart';
import 'package:bayan/router.dart';
import 'package:bayan/services/audio.dart';
import 'package:bayan/services/reports.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';

const offline = bool.fromEnvironment('OFFLINE');
final l = AppLocalizationsEn();

ProviderContainer container(WidgetTester t) => ProviderScope.containerOf(t.element(find.byType(BayanApp)), listen: false);

extension on WidgetTester {
  /// Real frames for a while; endless animations never settle.
  Future<void> run([int ms = 700]) async {
    for (var i = 0; i < ms ~/ 50; i++) {
      await pump(const Duration(milliseconds: 50));
    }
  }

  Future<void> until(bool Function() ok, String what, {int seconds = 20}) async {
    final end = DateTime.now().add(Duration(seconds: seconds));
    while (!ok()) {
      if (DateTime.now().isAfter(end)) fail('waited $seconds s for: $what');
      await pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> hit(Finder f) async {
    await until(() => f.evaluate().isNotEmpty, '$f');
    await ensureVisible(f.last);
    await run(350);
    await tap(f.last);
    await run();
  }

  Future<void> launch() async {
    await pumpWidget(await bootstrap());
    await run(1500);
  }

  /// As if the app was killed: nothing in memory survives, only the database.
  Future<void> killAndReopen() async {
    final db = container(this).read(dbProvider);
    await pumpWidget(const SizedBox());
    await run(300);
    await db.close();
    await launch();
  }

  void go(String route) => container(this).read(routerProvider).push(route);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  Future<void> words(WidgetTester t, AyahRef r) async {
    for (final w in coreWords(container(t).read(quranProvider).text(r))) {
      await t.hit(find.text(w));
    }
  }

  /// Stage 1: listen, read the meaning, explore the words, then the check.
  Future<void> understand(WidgetTester t, AyahRef r, AppLocalizations l) async {
    final key = (r: r, ar: l.localeName == 'ar', attempt: 0);
    if (find.text(l.introStart).evaluate().isNotEmpty) await t.hit(find.text(l.introStart));
    await t.hit(find.text(l.toMeaning));
    await t.until(() => find.byType(MeaningView).evaluate().isNotEmpty, 'the published meaning');
    await t.hit(find.text(l.toWords));
    await t.until(() => find.byType(WordExplorer).evaluate().isNotEmpty, 'the word explorer');
    await t.hit(find.text(l.toCheck));
    await t.until(() => container(t).read(lessonPlanProvider(key)).hasValue, 'the check');
    await t.run(1200);
    final plan = container(t).read(lessonPlanProvider(key)).value!, words = coreWords(container(t).read(quranProvider).text(r));
    if (plan.match case final m?) {
      for (final w in m.words) {
        await t.hit(find.text(words[w]));
        await t.hit(find.byType(MeaningLabel).at(m.shown.indexOf(w)));
      }
      await t.run(1500);
    }
    if (plan.pick case final options?) {
      final right = find.descendant(of: find.byType(PickMeaning), matching: find.byIcon(Icons.circle_outlined));
      await t.until(() => right.evaluate().length == options.length, 'the meanings');
      await t.hit(right.at(options.indexOf(r.ayah - 1)));
    }
    await t.run(1200);
    expect(container(t).read(progressProvider).isUnderstood(r.surah, r.ayah), isTrue, reason: '$r is understood');
    expect(container(t).read(progressProvider).isLearned(r.surah, r.ayah), isFalse, reason: 'and not yet memorized');
    await t.hit(find.text(l.toOrder));
  }

  /// Stages 3 to 5.
  Future<void> memorize(WidgetTester t, AyahRef r, AppLocalizations l) async {
    final all = coreWords(container(t).read(quranProvider).text(r));
    for (var level = 0; level < 3; level++) {
      for (var i = 0; i < 12 && find.text(l.levelNext).evaluate().isEmpty; i++) {
        await t.tap(find.text(all[i % all.length]).last, warnIfMissed: false);
        await t.run();
      }
      await t.hit(find.text(l.levelNext));
    }
    await t.hit(find.text(l.showAyah));
    await t.hit(find.text(l.rateGood));
    if (container(t).read(lessonPlanProvider((r: r, ar: l.localeName == 'ar', attempt: 0))).value?.challenge case final c?) {
      await t.hit(find.text(l.toChallenge));
      await t.hit(find.descendant(of: find.byType(ChallengeView), matching: find.byType(VerseText)).at(1 + c.right));
    }
    await t.hit(find.text(l.toLive));
    await t.hit(find.text(l.fajr));
    await t.hit(find.text(l.finishLesson));
    await t.run(2500);
    expect(container(t).read(progressProvider).isLearned(r.surah, r.ayah), isTrue);
  }

  testWidgets('onboarding, a whole lesson with a kill in the middle, review, reading, daily tools, report', (t) async {
    WidgetsFlutterBinding.ensureInitialized();
    // a clean start
    await t.launch();
    final old = container(t);
    await old.read(dbProvider).transaction(() async {
      for (final table in old.read(dbProvider).allTables) {
        await old.read(dbProvider).delete(table).go();
      }
    });
    await t.killAndReopen();

    // --- onboarding
    debugPrint('STEP onboarding');
    expect(find.text(l.wMemTitle), findsOneWidget);
    await t.hit(find.text(l.wBegin));
    await t.hit(find.text(l.wGoalBoth));
    await t.hit(find.text(l.continueLabel));
    await t.hit(find.text('3'));
    for (var i = 0; i < 6 && find.text(l.wFirst).evaluate().isEmpty; i++) {
      await t.hit(find.text(l.skip));
    }
    await t.hit(find.text(l.wFirst));
    expect(container(t).read(settingsProvider)(Prefs.dailyGoal), 3);

    // --- lesson 1:1
    debugPrint('STEP lesson 1:1');
    const r = (surah: 1, ayah: 1);
    await understand(t, r, l);
    await words(t, r);
    await t.until(() => find.text(l.toMemory).evaluate().isNotEmpty, 'order done');

    // killed here
    await t.killAndReopen();
    expect(find.text(l.homeResumeAction), findsOneWidget, reason: 'home offers to resume');
    await t.hit(find.text(l.homeResumeAction));
    await t.until(() => find.text(l.toMemory).evaluate().isNotEmpty, 'resumed after ordering');
    await t.hit(find.text(l.toMemory));

    // memory, listening, prayer
    final all = coreWords(container(t).read(quranProvider).text(r));
    await memorize(t, r, l);
    expect(container(t).read(progressProvider).nur, greaterThan(0));

    // --- review, after moving the date with the developer control
    debugPrint('STEP review, after moving the date with the developer control');
    await t.killAndReopen();
    expect(container(t).read(progressProvider).ayahs[r], isNotNull, reason: 'progress is on disk');
    container(t).read(settingsProvider.notifier).put(Prefs.devDays, 3);
    await t.run();
    expect(container(t).read(dueProvider), [r]);
    await t.hit(find.text(l.homeReviewAction));
    final level = container(t).read(progressProvider).ayahs[r]!.schedule.reviewLevel;
    for (var i = 0; level < 100 && i < 12 && find.text(l.showAyah).evaluate().isEmpty; i++) {
      await t.tap(find.text(all[i % all.length]).last, warnIfMissed: false);
      await t.run(1200);
    }
    await t.hit(find.text(l.showAyah));
    await t.hit(find.text(l.rateGood));
    // this review also asks for the meaning, after the rating
    expect(find.text(l.pickTitle), findsOneWidget);
    await t.until(() => find.byType(PickMeaning).evaluate().isNotEmpty, 'the meaning question');
    final asked = t.widget<PickMeaning>(find.byType(PickMeaning)).options;
    await t.hit(find.descendant(of: find.byType(PickMeaning), matching: find.byIcon(Icons.circle_outlined)).at(asked.indexOf(r.ayah - 1)));
    await t.hit(find.text(l.done));
    expect(container(t).read(dueProvider), isEmpty);
    await t.hit(find.text(l.done));
    container(t).read(settingsProvider.notifier).put(Prefs.devDays, 0);
    await t.run();

    // --- a whole lesson in Arabic
    debugPrint('STEP a whole lesson in Arabic');
    container(t).read(settingsProvider.notifier).put(Prefs.locale, 'ar');
    await t.run();
    const x = (surah: 112, ayah: 1);
    t.go('/lesson/112/1');
    await t.run(1500);
    final ar = AppLocalizationsAr();
    await understand(t, x, ar);
    await words(t, x);
    await t.hit(find.text(ar.toMemory));
    await memorize(t, x, ar);
    container(t).read(settingsProvider.notifier).put(Prefs.locale, 'en');
    container(t).read(routerProvider).go('/home');
    await t.run();

    // --- read with Understand on: the meaning under the ayah, a word in place, the ayah sheet
    debugPrint('STEP read with Understand on: the meaning under the ayah, a word in place, the ayah sheet');
    container(t).read(settingsProvider.notifier).putAll({'readLayout': 'ayah', 'understand': true});
    t.go('/reader/2/158');
    await t.run(1500);
    await t.until(() => find.byType(MeaningView).evaluate().isNotEmpty, 'the meaning under the ayah');
    // the letter that no bundled font has, seen on a real screen
    if (const bool.fromEnvironment('PAUSE')) await t.run(9000);
    await t.tapAt(t.getTopRight(find.byType(VerseText).first) + const Offset(-60, 40));
    await t.run(900);
    await t.until(() => find.text(l.openAyah).evaluate().isNotEmpty, 'the word bubble');
    await t.hit(find.text(l.openAyah));
    await t.hit(find.text(l.tabWords));
    await t.until(() => find.byType(WordExplorer).evaluate().isNotEmpty, 'the words tab');
    await t.hit(find.text(l.tabMore));
    await t.until(() => find.text(l.reasonTitle).evaluate().isNotEmpty, 'the reason of revelation');
    await t.hit(find.text(l.tabNotes));
    await t.enterText(find.byType(TextField).last, 'My own note');
    await t.run(1500);
    FocusManager.instance.primaryFocus?.unfocus();
    await t.run();
    Navigator.of(t.element(find.text(l.tabNotes)), rootNavigator: true).pop();
    await t.run();
    expect(container(t).read(progressProvider).marks[(surah: 2, ayah: 158)]?.note, contains('My own note'));
    container(t).read(routerProvider).pop();
    await t.run();

    // --- read with audio
    debugPrint('STEP read with audio');
    t.go('/reader/112/1');
    await t.run(1500);
    await t.hit(find.byIcon(Icons.headphones_rounded));
    if (offline) {
      await t.until(() => container(t).read(recitationProvider).failed, 'the player says it cannot load', seconds: 40);
      container(t).read(recitationProvider.notifier).stop();
    } else {
      await t.until(() => container(t).read(recitationProvider).isOn((surah: 112, ayah: 2)), 'the recitation reaches the second ayah', seconds: 60);
      await t.hit(find.byIcon(Icons.close_rounded));
      expect(container(t).read(recitationProvider).active, isFalse);
    }
    container(t).read(routerProvider).pop();
    await t.run();

    // --- tasbih
    debugPrint('STEP tasbih');
    t.go('/tasbih');
    await t.run(1200);
    final before = container(t).read(tasbihProvider).count;
    final mid = t.getCenter(find.byType(Scaffold).last);
    for (var i = 0; i < 5; i++) {
      await t.tapAt(mid);
      await t.run(150);
    }
    expect(container(t).read(tasbihProvider).count, before + 5);
    await t.hit(find.byIcon(Icons.undo_rounded));
    expect(container(t).read(tasbihProvider).count, before + 4);
    container(t).read(routerProvider).pop();
    await t.run();

    // --- prayer settings change the times
    debugPrint('STEP prayer settings change the times');
    container(t).read(settingsProvider.notifier).putAll({'lat': 59.91, 'lon': 10.75, 'place': 'Oslo', 'placeAr': 'أوسلو', 'zone': 'Europe/Oslo'});
    await t.run();
    final fajr = container(t).read(prayerProvider).day.fajr, asr = container(t).read(prayerProvider).day.asr;
    t.go('/prayer/settings');
    await t.run(1200);
    await t.hit(find.text(l.prsAsrHanafi));
    expect(container(t).read(prayerProvider).day.asr.isAfter(asr), isTrue);
    await t.hit(find.byIcon(Icons.add_rounded).first);
    expect(container(t).read(prayerProvider).day.fajr, isNot(fajr));
    container(t).read(routerProvider).pop();
    await t.run();

    // --- report an issue
    debugPrint('STEP report an issue');
    t.go('/report?s=114&a=4&field=words');
    await t.run(1500);
    expect(find.textContaining('114:4'), findsOneWidget);
    expect(find.text(l.reportFApp), findsOneWidget);
    await t.scrollUntilVisible(find.byType(TextField), 200, scrollable: find.descendant(of: find.byType(ReportScreen), matching: find.byType(Scrollable)).first);
    await t.run();
    await t.enterText(find.byType(TextField).first, 'Test report ${DateTime.now().millisecondsSinceEpoch}');
    await t.run(1500); // the keyboard slides in and the page makes room
    await t.hit(find.text(l.reportSend));
    await t.until(() => find.text(l.reportThanks).evaluate().isNotEmpty, 'the report is saved', seconds: 30);
    final sent = (await container(t).read(dbProvider).select(container(t).read(dbProvider).reportRows).get()).last.payload;
    expect(sent, contains('word-meanings@'), reason: 'a report names the edition');
    final waiting = await container(t).read(reportQueueProvider).waiting();
    debugPrint('reports waiting: $waiting');
    expect(waiting, const String.fromEnvironment('BAYAN_FIREBASE_PROJECT') == '' || offline ? 1 : 0);

    // --- and everything is still there after another restart
    debugPrint('STEP and everything is still there after another restart');
    await t.killAndReopen();
    expect(container(t).read(progressProvider).ayahs[r]!.schedule.due.compareTo(container(t).read(todayProvider)), greaterThan(0));
    expect(t.takeException(), isNull);
  }, timeout: const Timeout(Duration(minutes: 20)));
}
