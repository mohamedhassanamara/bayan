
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
  const r = (surah: 112, ayah: 3), similar = (surah: 2, ayah: 35), long = (surah: 2, ayah: 255);
  final base = sampleProgress(toDay(now));
  final drafts = <String, Map<String, dynamic>>{
    '1a_listen': {'stage': 0, 'reached': 0},
    '1b_meaning': {'stage': 0, 'reached': 0, 'part': 1},
    '1c_words': {'stage': 0, 'reached': 0, 'part': 2},
    '1d_match': {'stage': 0, 'reached': 0, 'part': 3},
    '1e_pick': {'stage': 0, 'reached': 0, 'part': 3, 'check': {'matchDone': true}},
    '2order': {'stage': 1, 'reached': 1, 'placed': [0, 1]},
    '3memory': {'stage': 2, 'reached': 2, 'level': 1},
    '3recite': {'stage': 2, 'reached': 2, 'level': 3},
    '4listen': {'stage': 3, 'reached': 3},
    '4b_similar': {'stage': 3, 'reached': 3, 'part': 1},
    '5live': {'stage': 4, 'reached': 4, 'prayer': 'maghrib'},
  };
  for (final d in drafts.entries) {
    for (final l in Look.all) {
      testWidgets('${d.key} ${l.name}', (t) async {
        final x = d.key == '4b_similar' ? similar : (d.key.startsWith('1') ? (surah: 2, ayah: 158) : r);
        await pumpLook(t, l, () => LessonScreen(r: x), now: now, progress: base.copyWith(drafts: {x: d.value}), settings: tunis);
        await settle(t, 6);
        await shoot(t, 'lesson${d.key}_${l.name}');
        expect(t.takeException(), isNull);
      });
    }
    testWidgets('${d.key} long', (t) async {
      await pumpLook(t, Look.light, () => const LessonScreen(r: long), now: now, progress: base.copyWith(drafts: {long: {...d.value, 'placed': <int>[]}}), settings: tunis);
      await settle(t, 6);
      await shoot(t, 'lesson${d.key}_long');
      expect(t.takeException(), isNull);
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
