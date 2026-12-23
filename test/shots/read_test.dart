import 'package:bayan/domain/dates.dart';
import 'package:bayan/features/reader/ayah_sheet.dart';
import 'package:bayan/features/reader/read_tab.dart';
import 'package:bayan/features/reader/reader_screen.dart';
import 'package:bayan/features/reader/reader_sheets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';
import '../support/sample.dart';

void main() {
  setUpAll(loadTestData);
  final now = DateTime(2026, 3, 10, 13, 20);
  final p = sampleProgress(toDay(now));
  final screens = <String, (Widget Function(), Map<String, dynamic>)>{
    'tab': (() => const ReadTab(), {}),
    'single': (() => const ReaderScreen(start: (surah: 67, ayah: 1)), {}),
    'single_soon': (() => const ReaderScreen(start: (surah: 18, ayah: 10)), {}),
    'page': (() => const ReaderScreen(start: (surah: 18, ayah: 10)), {'readLayout': 'pages'}),
    'page604': (() => const ReaderScreen(start: (surah: 112, ayah: 1)), {'readLayout': 'pages', 'readTheme': 'sepia', 'readTajweed': true}),
    'scroll': (() => const ReaderScreen(start: (surah: 67, ayah: 1)), {'readLayout': 'scroll', 'readTranslation': true}),
    'search': (() => const SearchScreen(initial: 'الصلاة'), {}),
  };
  for (final s in screens.entries) {
    for (final l in Look.all) {
      testWidgets('${s.key} ${l.name}', (t) async {
        await pumpLook(t, l, s.value.$1, now: now, progress: p.copyWith(kv: {...p.kv, 'khatma': {'start': '2026-03-01', 'days': 60, 'next': 88}}), settings: {...tunis, ...s.value.$2});
        await shoot(t, 'read_${s.key}_${l.name}');
        expect(t.takeException(), isNull);
        await t.pumpWidget(const SizedBox());
        await t.pump(const Duration(seconds: 1));
      });
    }
  }
  for (final l in [Look.light, Look.arabicDark, Look.bigText]) {
    for (final (n, f) in [('ayah', (BuildContext c) => showAyahSheet(c, (surah: 67, ayah: 1))), ('options', showReaderOptions), ('share', (BuildContext c) => showShareSheet(c, (surah: 94, ayah: 5)))]) {
      testWidgets('$n ${l.name}', (t) async {
        await pumpLook(t, l, () => Builder(builder: (c) => Scaffold(body: Center(child: TextButton(onPressed: () => f(c), child: const Text('go'))))), now: now, progress: p, settings: tunis);
        await t.tap(find.text('go'));
        await settle(t);
        await shoot(t, 'read_${n}_${l.name}');
        expect(t.takeException(), isNull);
      });
    }
  }
}
