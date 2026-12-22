import 'package:bayan/data/progress.dart';
import 'package:bayan/domain/config.dart';
import 'package:bayan/domain/quran/text.dart';
import 'package:bayan/domain/srs.dart';
import 'package:bayan/features/lesson/draft.dart';
import 'package:bayan/features/lesson/stages.dart';
import 'package:bayan/l10n/app_localizations_en.dart';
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
}
