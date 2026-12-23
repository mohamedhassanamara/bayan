import 'dart:ui';

import 'package:bayan/data/progress.dart';
import 'package:bayan/domain/dates.dart';
import 'package:bayan/features/lesson/complete.dart';
import 'package:bayan/features/lesson/lesson_screen.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';
import '../support/sample.dart';

void main() {
  setUpAll(loadTestData);
  final now = DateTime(2026, 3, 10, 13, 20);
  const r = (surah: 112, ayah: 3), long = (surah: 2, ayah: 255);
  final base = sampleProgress(toDay(now));
  final drafts = <String, Map<String, dynamic>>{
    '1meaning': {'stage': 0, 'reached': 0},
    '2order': {'stage': 1, 'reached': 1, 'placed': [0, 1]},
    '3memory': {'stage': 2, 'reached': 2, 'level': 1},
    '3recite': {'stage': 2, 'reached': 2, 'level': 3},
    '4listen': {'stage': 3, 'reached': 3},
    '5live': {'stage': 4, 'reached': 4, 'prayer': 'maghrib'},
  };
  for (final d in drafts.entries) {
    for (final l in Look.all) {
      testWidgets('${d.key} ${l.name}', (t) async {
        await pumpLook(t, l, () => const LessonScreen(r: r), now: now, progress: base.copyWith(drafts: {r: d.value}), settings: tunis);
        await shoot(t, 'lesson${d.key}_${l.name}');
        expect(t.takeException(), isNull);
      });
    }
    testWidgets('${d.key} long', (t) async {
      await pumpLook(t, Look.light, () => const LessonScreen(r: long), now: now, progress: base.copyWith(drafts: {long: {...d.value, 'placed': <int>[]}}), settings: tunis);
      await shoot(t, 'lesson${d.key}_long');
      expect(t.takeException(), isNull);
    });
  }
  // Cards of a surah split in parts live in their own asset folder.
  for (final l in [const Look('tall', size: Size(390, 1500)), const Look('tall_ar', size: Size(390, 1500), ar: true)]) {
    testWidgets('meaning 68:42 ${l.name}', (t) async {
      await pumpLook(t, l, () => const LessonScreen(r: (surah: 68, ayah: 42)), now: now, settings: tunis);
      expect(find.textContaining(l.ar ? 'السعدي' : "Al-Sa'di says"), findsWidgets);
      await shoot(t, 'lesson_68_42_${l.name}');
    });
  }
  for (final l in Look.all) {
    testWidgets('complete ${l.name}', (t) async {
      final done = base.copyWith(ayahs: {...base.ayahs, r: base.ayahs[(surah: 112, ayah: 2)]!});
      await pumpLook(t, l, () => const LessonComplete(r: r, next: (surah: 112, ayah: 4), gain: Gain(nur: 32, levelBefore: 3, levelAfter: 4, streakBefore: 6, streak: 7, newBadges: [], due: '2026-03-12', goalSteps: 1, firstTime: true)), now: now, progress: done, settings: tunis, animations: true);
      await settle(t, 8);
      await shoot(t, 'lesson6complete_${l.name}');
      expect(t.takeException(), isNull);
    });
  }
}
