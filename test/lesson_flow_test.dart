import 'dart:convert';
import 'dart:io';

import 'package:bayan/data/lesson.dart';
import 'package:bayan/data/progress.dart';
import 'package:bayan/data/published.dart';
import 'package:bayan/design/verse.dart';
import 'package:bayan/design/widgets.dart';
import 'package:bayan/domain/config.dart';
import 'package:bayan/domain/dates.dart';
import 'package:bayan/domain/lesson.dart';
import 'package:bayan/domain/quran/text.dart';
import 'package:bayan/domain/srs.dart';
import 'package:bayan/features/lesson/check.dart';
import 'package:bayan/features/lesson/draft.dart';
import 'package:bayan/features/lesson/lesson_screen.dart';
import 'package:bayan/features/review/review_screen.dart';
import 'package:bayan/features/understand/source_text.dart';
import 'package:bayan/features/lesson/stages.dart';
import 'package:bayan/l10n/app_localizations_en.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';

void main() {
  setUpAll(loadTestData);
  final l = AppLocalizationsEn();
  const r = (surah: 1, ayah: 1);

  testWidgets('a wrong tile is refused with a soft line; a level can be repeated and starts empty', (t) async {
    final d = LessonDraft();
    await pumpLook(t, Look.light, () => Scaffold(body: SingleChildScrollView(child: MemoryStage(r: r, d: d, save: () {}, onDone: () {}))));
    await settle(t);
    final word = coreWords(quran.text(r))[2];
    Future<void> fill() async {
      await t.tap(find.text(word).last);
      await settle(t);
    }

    await fill();
    expect(d.ratings[25], Rating.good);
    expect(find.text(l.levelAgain), findsOneWidget);
    await t.tap(find.text(l.levelAgain));
    await settle(t);
    expect(d.filled, isEmpty);
    expect(find.text(l.levelAgain), findsNothing);
    await fill(); // the board must take tiles again
    expect(d.filled, isNotEmpty);
    expect(find.text(l.levelNext), findsOneWidget);
  });

  testWidgets('ordering: soft message, then done', (t) async {
    final d = LessonDraft();
    await pumpLook(t, Look.light, () => Scaffold(body: SingleChildScrollView(child: OrderStage(r: r, d: d, save: () {}))));
    await settle(t);
    final words = coreWords(quran.text(r));
    await t.tap(find.text(words[3]));
    await settle(t);
    expect(find.text(l.softWrong), findsOneWidget);
    expect(d.slips, 1);
    for (final w in words) {
      await t.tap(find.text(w));
      await settle(t);
    }
    expect(find.text(l.softWrong), findsNothing);
    expect(d.ordered, isTrue);
  });

  testWidgets('points: reading first does not lose the first-activity points; repeats keep the schedule', (t) async {
    final app = await pumpLook(t, Look.light, () => const SizedBox());
    final p = app.container.read(progressProvider.notifier);
    p.readPage(1);
    final g = p.completeLesson(r, fadingLevelsPassed: 4);
    expect(g.nur, Nur.lessonComplete + 4 * Nur.fadingLevelPassed + Nur.firstActivityOfDay);
    final first = app.container.read(progressProvider).ayahs[r]!;
    final again = p.completeLesson(r, fadingLevelsPassed: 0);
    expect(again.nur, Nur.lessonComplete);
    expect(again.firstTime, isFalse);
    final now = app.container.read(progressProvider).ayahs[r]!;
    expect((now.schedule.due, now.learnedOn), (first.schedule.due, first.learnedOn));
    await settle(t);
  });

  for (final look in [Look.light, Look.arabic]) {
    testWidgets('the check in ${look.name}: a wrong pair is refused, then matched, then the meaning is found', (t) async {
      const x = (surah: 2, ayah: 158);
      final d = CheckDraft();
      final app = await pumpLook(t, look, () => Scaffold(body: SingleChildScrollView(child: CheckView(r: x, d: d, save: () {}))));
      final plan = await ready(t, app.container, (r: x, ar: look.ar, attempt: 0));
      Finder card(int w, Type inside) => inside == MeaningLabel ? find.byType(MeaningLabel).at(plan.match!.shown.indexOf(w)) : find.text(coreWords(quran.text(x))[w]);
      final ids = plan.match!.words;
      await t.tap(card(ids[0], Text));
      await settle(t, 1);
      await t.tap(card(ids[1], MeaningLabel));
      await settle(t, 2);
      expect(d.slips, 1);
      expect(d.matched, isEmpty);
      for (final w in ids) {
        await t.tap(card(w, MeaningLabel)); // either side first
        await settle(t, 1);
        await t.tap(card(w, Text));
        await settle(t, 2);
      }
      expect(d.matched, unorderedEquals(ids));
      await settle(t, 6);
      expect(d.matchDone, isTrue);
      final right = find.byType(IconTap).at(plan.pick!.indexOf(157));
      await t.ensureVisible(right);
      await t.tap(right);
      await settle(t, 3);
      expect((d.done, d.passed), (true, true));
      expect(app.container.read(progressProvider).isUnderstood(2, 158), isTrue);
      expect(app.container.read(progressProvider).isLearned(2, 158), isFalse);
    });
  }

  testWidgets('three slips show the answer, and the lesson goes on without the mark', (t) async {
    const x = (surah: 2, ayah: 158);
    final d = CheckDraft();
    final app = await pumpLook(t, Look.light, () => Scaffold(body: SingleChildScrollView(child: CheckView(r: x, d: d, save: () {}))));
    final plan = await ready(t, app.container, (r: x, ar: false, attempt: 0));
    final ids = plan.match!.words;
    for (var i = 0; i < 3; i++) {
      await t.tap(find.text(coreWords(quran.text(x))[ids[0]]));
      await settle(t, 1);
      await t.tap(find.byType(MeaningLabel).at(plan.match!.shown.indexOf(ids[1])));
      await settle(t, 1);
    }
    expect(d.matched, hasLength(ids.length));
    await settle(t, 6);
    final right = find.byType(IconTap).at(plan.pick!.indexOf(157));
    await t.ensureVisible(right);
    await t.tap(right);
    await settle(t, 3);
    expect((d.done, d.passed), (true, false));
    expect(app.container.read(progressProvider).isUnderstood(2, 158), isFalse);
    await t.ensureVisible(find.text(l.checkAgain));
    await t.tap(find.text(l.checkAgain));
    await settle(t, 6);
    expect((d.attempt, d.done), (1, false));
  });

  testWidgets('the similar-ayah challenge names where the other words belong', (t) async {
    const x = (surah: 2, ayah: 35);
    var done = false;
    late Challenge c;
    final app = await pumpLook(t, Look.light, () => const SizedBox());
    c = (await ready(t, app.container, (r: x, ar: false, attempt: 0))).challenge!;
    await t.pumpWidget(const SizedBox());
    await pumpLook(t, Look.light, () => Scaffold(body: SingleChildScrollView(child: ChallengeView(r: x, challenge: c, onDone: () => done = true))));
    final options = find.byType(VerseText);
    expect(t.widget<VerseText>(options.first).covers, hasLength(c.gap.to - c.gap.from + 1));
    await t.tap(options.at(1 + (c.right == 0 ? 1 : 0)));
    await settle(t, 2);
    expect(done, isFalse);
    expect(find.textContaining('7:19'), findsOneWidget);
    await t.tap(options.at(1 + c.right));
    await settle(t, 2);
    expect(done, isTrue);
    expect(t.widget<VerseText>(options.first).covers, isEmpty);
  });

  testWidgets('a review asks for the meaning after the words; the answer never changes the rating', (t) async {
    const x = (surah: 113, ayah: 1);
    final today = toDay(DateTime(2026, 3, 10));
    final app = await pumpLook(t, Look.light, () => const ReviewScreen(), now: DateTime(2026, 3, 10, 12), progress: Progress(ayahs: {x: AyahProgress(learnedOn: '2026-01-01', schedule: Schedule(stage: 4, due: today))}));
    final plan = await ready(t, app.container, (r: x, ar: false, attempt: 5));
    await t.tap(find.text(l.showAyah));
    await settle(t, 3);
    await t.tap(find.text(l.rateGood));
    await settle(t, 3);
    final after = app.container.read(progressProvider).ayahs[x]!.schedule;
    expect(find.text(l.pickTitle), findsOneWidget);
    expect(find.text(l.done), findsNothing);
    final wrong = plan.pick!.indexWhere((i) => i != 0);
    await t.tap(find.byIcon(Icons.circle_outlined).at(wrong));
    await settle(t, 2);
    expect(find.textContaining('This is the meaning of ayah'), findsOneWidget);
    await t.ensureVisible(find.byIcon(Icons.circle_outlined).first);
    await t.tap(find.byIcon(Icons.circle_outlined).at(plan.pick!.where((i) => i != plan.pick![wrong]).toList().indexOf(0)));
    await settle(t, 8);
    expect(find.text(l.done), findsOneWidget);
    expect(app.container.read(progressProvider).ayahs[x]!.schedule.due, after.due);
    expect(app.container.read(progressProvider).isUnderstood(113, 1), isFalse);
  });

  testWidgets('the first lesson of a surah opens with its introduction, once', (t) async {
    final app = await pumpLook(t, Look.light, () => const LessonScreen(r: (surah: 109, ayah: 1)));
    await settle(t, 6);
    expect(find.text(l.introStart), findsOneWidget);
    await t.tap(find.text(l.introStart));
    await settle(t, 3);
    expect(find.text(l.hearTitle), findsOneWidget);
    expect(app.container.read(progressProvider).kv['introSeen'], [109]);
    for (final step in [l.toMeaning, l.toWords, l.toCheck]) {
      await t.tap(find.text(step));
      await settle(t, 6);
    }
    expect(find.text(l.matchTitle), findsOneWidget);
    expect(find.text(l.toOrder), findsNothing);
  });

  testWidgets('a text hidden until its publisher answers is nowhere, and the lesson still goes on', (t) async {
    const x = (surah: 109, ayah: 2);
    final raw = jsonDecode(File('assets/published/sources.json').readAsStringSync()) as Map<String, dynamic>;
    raw['hidden'] = ['mukhtasar-en 109:2', 'word-meanings 109:2'];
    final app = await pumpLook(t, Look.light, () => const LessonScreen(r: x), progress: const Progress(kv: {'introSeen': [109]}), overrides: [sourcesProvider.overrideWith((_) async => Sources(raw))]);
    final plan = await ready(t, app.container, (r: x, ar: false, attempt: 0));
    expect(plan.pick, isNull);
    for (final step in [l.toMeaning, l.toWords, l.toCheck]) {
      await t.tap(find.text(step));
      await settle(t, 6);
      expect(find.byType(SourceTextView), findsNothing, reason: step);
    }
    expect(t.takeException(), isNull);
    expect(plan.hasCheck || find.text(l.toOrder).evaluate().isNotEmpty, isTrue);
  });
}

/// Waits until the lesson has been built from the bundled files.
Future<LessonPlan> ready(WidgetTester t, ProviderContainer c, PlanKey k) async {
  final sub = c.listen(lessonPlanProvider(k), (_, _) {});
  for (var i = 0; i < 40 && sub.read().value == null; i++) {
    await settle(t, 1);
  }
  await settle(t, 3);
  return sub.read().value!;
}
