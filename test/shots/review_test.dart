import 'package:bayan/domain/dates.dart';
import 'package:bayan/domain/placement.dart';
import 'package:bayan/features/placement/placement_screen.dart';
import 'package:bayan/features/review/review_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/sample.dart';

void main() {
  setUpAll(loadTestData);
  final now = DateTime(2026, 3, 10, 13, 20);
  final p = sampleProgress(toDay(now));
  for (final l in [Look.light, Look.arabicDark, Look.small, Look.bigText]) {
    Future<void> snap(WidgetTester t, String n, Widget Function() w, {bool due = true}) async {
      await pumpLook(t, l, w, now: now, progress: due ? p : sampleProgress(toDay(now), due: false), settings: tunis);
      await shoot(t, '${n}_${l.name}');
      expect(t.takeException(), isNull);
    }

    testWidgets('review ${l.name}', (t) => snap(t, 'rev1', () => const ReviewScreen()));
    testWidgets('review empty ${l.name}', (t) => snap(t, 'rev2', () => const ReviewScreen(), due: false));
    testWidgets('known ${l.name}', (t) => snap(t, 'rev3', () => const PlacementScreen(surah: 78)));
    testWidgets('questions ${l.name}', (t) async {
      final s = quran.surah(93);
      final ay = [for (var a = 1; a <= s.count; a++) TestAyah(a, s.text(a))];
      final qs = buildTest(ay, sampleScope(1, s.count), 5);
      for (var i = 0; i < 4; i++) {
        await snap(t, 'rev${4 + i}', () => Scaffold(body: SafeArea(child: QuestionView(q: qs[i], ayahs: ay, onDone: (_) {}))));
      }
    });
  }
}
