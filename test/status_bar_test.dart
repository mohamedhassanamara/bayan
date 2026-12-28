import 'package:bayan/app.dart';
import 'package:bayan/data/settings.dart';
import 'package:bayan/router.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'support/harness.dart';
import 'support/sample.dart';

void main() {
  setUpAll(loadTestData);

  testWidgets('clock and battery stay readable on every tab, also after the night sky', (t) async {
    await pumpLook(t, Look.light, () => Consumer(builder: (_, ref, _) => Router.withConfig(config: ref.watch(routerProvider))), now: DateTime(2026, 12, 22, 22, 40), settings: tunis);
    Brightness? icons() => SystemChrome.latestStyle?.statusBarIconBrightness;
    expect(icons(), Brightness.light, reason: 'Home at night');
    for (final (tab, want) in [('Learn', Brightness.dark), ('Read', Brightness.dark), ('Garden', Brightness.light), ('More', Brightness.dark), ('Home', Brightness.light)]) {
      await t.tap(find.text(tab).last);
      await settle(t);
      expect(icons(), want, reason: tab);
    }
  });

  testWidgets('changing the language keeps one navigator and the open page', (t) async {
    final app = await pumpLook(t, Look.light, () => const SizedBox());
    await t.pumpWidget(UncontrolledProviderScope(
      container: app.container,
      child: BayanShell(
        builder: (_, light, dark, mode, locale, wrap) => Consumer(
          builder: (_, ref, _) => MaterialApp.router(theme: light, darkTheme: dark, themeMode: mode, locale: locale, localizationsDelegates: localizationDelegates, supportedLocales: supportedLocales, builder: wrap, routerConfig: ref.watch(routerProvider)),
        ),
      ),
    ));
    app.container.read(routerProvider).push('/settings');
    await settle(t, 4);
    app.container.read(settingsProvider.notifier).put(Prefs.locale, 'ar');
    await settle(t, 4);
    expect(t.takeException(), isNull);
    expect(find.text('الإعدادات'), findsOneWidget);
  });
}
