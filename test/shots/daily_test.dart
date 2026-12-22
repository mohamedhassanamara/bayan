import 'package:bayan/data/daily.dart';
import 'package:bayan/domain/prayer/times.dart';
import 'package:bayan/features/adhkar/adhkar_screen.dart';
import 'package:bayan/features/prayer/prayer_screen.dart';
import 'package:bayan/features/prayer/prayer_settings.dart';
import 'package:bayan/features/prayer/qibla_screen.dart';
import 'package:bayan/features/reminders/reminders_screen.dart';
import 'package:bayan/features/tasbih/tasbih_screen.dart';
import 'package:bayan/services/compass.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/sample.dart';

void main() {
  setUpAll(loadTestData);
  final now = DateTime(2026, 3, 10, 13, 20);
  final screens = <String, Widget Function()>{
    'prayer': () => const PrayerScreen(), 'month': () => const MonthScreen(), 'psettings': () => const PrayerSettingsScreen(), 'tasbih': () => const TasbihScreen(),
    'adhkar': () => const AdhkarScreen(), 'evening': () => const AdhkarListScreen(category: 'evening'), 'travel': () => const AdhkarListScreen(category: 'travel'),
    'reminders': () => const RemindersScreen(), 'remtest': () => const ReminderTestScreen(),
    'qibla': () => const QiblaScreen(), 'qibla_weak': () => const QiblaScreen(), 'qibla_none': () => const QiblaScreen(),
  };
  for (final s in screens.entries) {
    for (final l in Look.all) {
      testWidgets('${s.key} ${l.name}', (t) async {
        final app = await pumpLook(t, l, s.value, now: now, settings: {...tunis, 'reminders': const {'p.fajr': true, 'p.maghrib': true, 'b.maghrib': 10, 'lesson.on': true, 'morning.on': true, 'anchor.on': true, 'khatma.on': true, 'khatma.at': '23:30'}}, progress: sampleProgress('2026-03-10'), overrides: [
          compassProvider.overrideWith((_) => Stream.value(s.key == 'qibla_none' ? null : CompassReading(s.key == 'qibla' && l.dark ? 108 : 70, s.key == 'qibla_weak' ? 45 : 8))),
        ]);
        if (s.key == 'prayer') {
          await t.runAsync(() async => app.container.read(prayedProvider.notifier).toggle('2026-03-10', PrayerId.fajr));
          await settle(t);
        }
        if (s.key == 'tasbih') {
          for (var i = 0; i < (l.dark ? 33 : 45); i++) {
            await t.tapAt(t.getCenter(find.byType(TasbihScreen)) + const Offset(0, 40));
          }
          await settle(t);
          expect(app.container.read(tasbihProvider).count, l.dark ? 33 : 45);
        }
        await shoot(t, 'd_${s.key}_${l.name}');
        expect(t.takeException(), isNull);
        await t.pump(const Duration(seconds: 2));
      });
    }
  }
}
