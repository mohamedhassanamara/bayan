import 'package:bayan/data/progress.dart';
import 'package:bayan/data/published.dart';
import 'package:bayan/domain/config.dart';
import 'package:bayan/features/reader/ayah_sheet.dart';
import 'package:bayan/features/reader/reader_screen.dart';
import 'package:bayan/features/understand/places.dart';
import 'package:bayan/features/understand/similar.dart';
import 'package:bayan/features/understand/surah_intro.dart';
import 'package:bayan/features/understand/words.dart';
import 'package:bayan/design/verse.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../support/harness.dart';

class _Open extends StatefulWidget {
  const _Open(this.open);
  final void Function(BuildContext c) open;
  @override
  State<_Open> createState() => _OpenState();
}

class _OpenState extends State<_Open> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => widget.open(context));
  }

  @override
  Widget build(BuildContext context) => const Scaffold();
}

void main() {
  setUpAll(loadTestData);
  const short = (surah: 108, ayah: 2), long = (surah: 2, ayah: 282), reason = (surah: 2, ayah: 158);

  /// Real files are read outside the test's clock.
  Future<void> show(WidgetTester t, Look look, Widget Function() home, {Map<String, dynamic> settings = const {}, Progress progress = const Progress()}) async {
    await t.pumpWidget(const SizedBox());
    final app = await pumpLook(t, look, home, settings: settings, progress: progress);
    for (final p in [wordIndexProvider, benefitsProvider, reasonsProvider]) {
      app.container.listen(p, (_, _) {});
    }
    for (var i = 0; i < 40 && !(app.container.read(wordIndexProvider).hasValue && app.container.read(benefitsProvider).hasValue && app.container.read(reasonsProvider).hasValue); i++) {
      await settle(t, 1);
    }
    await settle(t, 5);
  }

  for (final look in Look.all) {
    for (final tab in AyahTab.values) {
      testWidgets('sheet ${tab.name} ${look.name}', (t) async {
        await show(t, look, () => _Open((c) => showAyahSheet(c, reason, tab: tab, word: 2)));
        await shoot(t, 'sheet_${tab.name}_${look.name}');
        expect(t.takeException(), isNull);
      });
    }
    testWidgets('similar ${look.name}', (t) async {
      await show(t, look, () => const SimilarPage(r: (surah: 2, ayah: 35)));
      await t.pump(const Duration(seconds: 1));
      await shoot(t, 'similar_${look.name}');
      expect(t.takeException(), isNull);
    });
    testWidgets('intro ${look.name}', (t) async {
      await show(t, look, () => SurahIntroScreen(surah: 2, onStart: () {}));
      await shoot(t, 'intro_${look.name}');
      expect(t.takeException(), isNull);
    });
    testWidgets('reader ${look.name}', (t) async {
      await show(t, look, () => const ReaderScreen(start: reason), settings: {'onboarded': true, 'keepAwake': false});
      await shoot(t, 'reader_understand_${look.name}');
      expect(t.takeException(), isNull);
    });
  }
  for (final look in [Look.light, Look.arabicDark]) {
    testWidgets('extremes ${look.name}', (t) async {
      for (final (n, r) in [('short', short), ('long', long)]) {
        await show(t, look, () => _Open((c) => showAyahSheet(c, r)));
        await shoot(t, 'sheet_${n}_${look.name}');
      }
      expect(t.takeException(), isNull);
    });
    testWidgets('word bubble, places, repeated ayah ${look.name}', (t) async {
      await show(t, look, () => const ReaderScreen(start: reason), settings: {'onboarded': true, 'keepAwake': false, 'readLayout': 'scroll', 'understand': true});
      await t.tapAt(t.getCenter(find.byType(VerseText).first).translate(10, -30));
      await settle(t, 6);
      expect(find.byType(WordCard), findsOneWidget);
      await shoot(t, 'bubble_${look.name}');
      await show(t, look, () => const PlacesPage(title: 'رحم', group: (root: true, id: 2)));
      await shoot(t, 'places_${look.name}');
      await show(t, look, () => const SimilarPage(r: (surah: 55, ayah: 13), start: 2));
      await shoot(t, 'similar_same_${look.name}');
      expect(t.takeException(), isNull);
    });
  }
  testWidgets('covering the differences and revealing them', (t) async {
    await show(t, Look.light, () => const SimilarPage(r: (surah: 2, ayah: 48)));
    await t.pump(const Duration(seconds: 1));
    await t.tap(find.text('Cover the differences'));
    await settle(t, 3);
    final v = t.widgetList<VerseText>(find.byType(VerseText)).toList();
    expect(v.first.covers, isNotEmpty);
    expect(v.first.marks, isEmpty);
    await shoot(t, 'similar_covered');
  });
  test('the collapse limits are ordered', () => expect(ProseRules.collapse, lessThan(ProseRules.page)));
}
