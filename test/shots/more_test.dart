import 'package:bayan/domain/dates.dart';
import 'package:bayan/features/more/about_screen.dart';
import 'package:bayan/features/more/more_screen.dart';
import 'package:bayan/features/more/settings_screen.dart';
import 'package:bayan/features/more/sources_screen.dart';
import 'package:bayan/features/onboarding/onboarding_screen.dart';
import 'package:bayan/features/prayer/place.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/sample.dart';

void main() {
  setUpAll(loadTestData);
  final now = DateTime(2026, 3, 10, 13, 20);
  final p = sampleProgress(toDay(now));
  final screens = <String, Widget Function()>{
    'more': () => const MoreScreen(), 'settings': () => const SettingsScreen(), 'about': () => const AboutScreen(), 'place': () => const PlaceScreen(), 'sources': () => const SourcesScreen(),
    for (var i = 0; i < 6; i++) 'welcome$i': () => OnboardingScreen(initial: i),
  };
  for (final s in screens.entries) {
    for (final l in Look.all) {
      testWidgets('${s.key} ${l.name}', (t) async {
        await pumpLook(t, l, s.value, now: now, progress: p, settings: s.key == 'welcome3' ? {} : tunis, overrides: [versionProvider.overrideWith((_) => '0.1.0 (1)')]);
        if (s.key == 'place') {
          await t.enterText(find.byType(TextField), l.ar ? 'تون' : 'tun');
          await settle(t);
        }
        await shoot(t, 'm_${s.key}_${l.name}');
        expect(t.takeException(), isNull);
      });
    }
  }
}
