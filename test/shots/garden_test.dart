import 'package:bayan/domain/dates.dart';
import 'package:bayan/domain/orchard.dart';
import 'package:bayan/domain/tajweed/tajweed.dart';
import 'package:bayan/data/progress.dart';
import 'package:bayan/features/academy/academy_screen.dart';
import 'package:bayan/features/garden/garden_screen.dart';
import 'package:bayan/features/garden/olive_sheet.dart';
import 'package:bayan/features/garden/stats_screen.dart';
import 'package:bayan/design/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/sample.dart';

void main() {
  setUpAll(loadTestData);
  final now = DateTime(2026, 3, 10, 13, 20);
  final p = sampleProgress(toDay(now));
  final screens = <String, (Widget Function(), bool)>{
    'garden': (() => const GardenScreen(), true),
    'garden_new': (() => const GardenScreen(), false),
    'tree': (() => const TreeScreen(surah: 113), true),
    'tree2': (() => const TreeScreen(surah: 2), true),
    'stats': (() => const StatsScreen(), true),
    'academy': (() => const AcademyScreen(), true),
    'ghunna': (() => const CategoryScreen(category: TajweedCategory.ghunna), true),
    'qalqalah': (() => const CategoryScreen(category: TajweedCategory.qalqalah), true),
    'quiz': (() => Scaffold(body: SafeArea(child: SingleChildScrollView(child: _Quiz()))), true),
  };
  for (final s in screens.entries) {
    for (final l in Look.all) {
      testWidgets('${s.key} ${l.name}', (t) async {
        await pumpLook(t, l, s.value.$1, now: now, progress: s.value.$2 ? p : const Progress(), settings: tunis);
        await shoot(t, 'g_${s.key}_${l.name}');
        expect(t.takeException(), isNull);
      });
    }
  }
  for (final l in [Look.light, Look.arabicDark, Look.bigText]) {
    testWidgets('olive ${l.name}', (t) async {
      await pumpLook(t, l, () => Builder(builder: (c) => Scaffold(body: Center(child: TextButton(onPressed: () => showOliveSheet(c, 113, const OliveSlot('113:1', 1, 1, 0)), child: const Text('go'))))), now: now, progress: p, settings: tunis);
      await t.tap(find.text('go'));
      await settle(t);
      await shoot(t, 'g_olive_${l.name}');
      expect(t.takeException(), isNull);
    });
  }
  testWidgets('garden by night', (t) async {
    await pumpLook(t, Look.night, () => const GardenScreen(), now: DateTime(2026, 3, 10, 22), progress: p, settings: tunis);
    await shoot(t, 'g_garden_night');
  });
}

class _Quiz extends ConsumerWidget {
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(tajweedItemsProvider(TajweedCategory.maddPermitted)).value;
    return items == null ? const SizedBox() : Padding(padding: const EdgeInsets.all(20), child: Panel(child: TajweedQuiz(items: items, letters: false)));
  }
}
