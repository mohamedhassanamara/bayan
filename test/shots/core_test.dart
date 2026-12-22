import 'package:bayan/domain/dates.dart';
import 'package:bayan/features/home/home_screen.dart';
import 'package:bayan/features/learn/learn_screen.dart';
import 'package:bayan/features/learn/surah_screen.dart';
import 'package:bayan/features/shell.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/sample.dart';

Widget framed(Widget child, int index) => Scaffold(body: child, bottomNavigationBar: Builder(builder: (_) => NavBar(items: const [(Icons.home_outlined, Icons.home_rounded, 'Home'), (Icons.route_outlined, Icons.route_rounded, 'Learn'), (Icons.menu_book_outlined, Icons.menu_book_rounded, 'Read'), (Icons.nature_outlined, Icons.nature_rounded, 'Garden'), (Icons.grid_view_outlined, Icons.grid_view_rounded, 'More')], index: index, onTap: (_) {})));

void main() {
  setUpAll(loadTestData);
  final now = DateTime(2026, 3, 10, 13, 20);
  final p = sampleProgress(toDay(now));
  final screens = <String, (Widget Function(), DateTime)>{
    'home': (() => framed(const HomeScreen(), 0), now),
    'home_night': (() => framed(const HomeScreen(), 0), DateTime(2026, 3, 10, 21, 40)),
    'learn': (() => framed(const LearnScreen(), 1), now),
    'surah112': (() => const SurahScreen(surah: 112), now),
    'surah2': (() => const SurahScreen(surah: 2), now),
  };
  for (final s in screens.entries) {
    for (final l in s.key == 'home_night' ? [Look.light, Look.arabicDark] : Look.all) {
      testWidgets('${s.key} ${l.name}', (t) async {
        await pumpLook(t, l, s.value.$1, now: s.value.$2, progress: p, settings: tunis);
        await shoot(t, '${s.key}_${l.name}');
        expect(t.takeException(), isNull);
      });
    }
  }
}
