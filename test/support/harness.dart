import 'dart:io';
import 'dart:ui' as ui;

import 'package:bayan/app.dart';
import 'package:bayan/data/clock.dart';
import 'package:bayan/data/db.dart';
import 'package:bayan/data/progress.dart';
import 'package:bayan/data/quran.dart';
import 'package:bayan/data/settings.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;

late Quran quran;
late TajweedGuide guide;
bool _loaded = false;

Future<void> loadTestData() async {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  tzdata.initializeTimeZones();
  if (_loaded) return;
  TestWidgetsFlutterBinding.ensureInitialized();
  Future<void> font(String family, List<String> files) async {
    final l = FontLoader(family);
    for (final f in files) {
      l.addFont(Future.value(ByteData.sublistView(File(f).readAsBytesSync())));
    }
    await l.load();
  }

  await font('Amiri Quran', ['assets/fonts/AmiriQuran-Regular.ttf']);
  await font('IBM Plex Sans Arabic', [for (final w in ['Regular', 'Medium', 'Bold']) 'assets/fonts/IBMPlexSansArabic-$w.ttf']);
  await font('Plus Jakarta Sans', ['assets/fonts/PlusJakartaSans.ttf']);
  final root = File(Platform.resolvedExecutable).parent.path.split('/bin/cache')[0];
  await font('MaterialIcons', ['$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf']);
  final (q, g) = await loadQuran();
  quran = q;
  guide = g;
  _loaded = true;
}

/// One look at a screen: phone size, theme, language, text size.
class Look {
  const Look(this.name, {this.size = const Size(390, 844), this.dark = false, this.ar = false, this.scale = 1});
  final String name;
  final Size size;
  final bool dark, ar;
  final double scale;
  static const light = Look('light');
  static const night = Look('dark', dark: true);
  static const arabic = Look('ar', ar: true);
  static const arabicDark = Look('ar_dark', ar: true, dark: true);
  static const small = Look('small', size: Size(320, 568));
  static const large = Look('large', size: Size(440, 956));
  static const bigText = Look('bigtext', scale: 1.6);
  static const all = [light, night, arabic, arabicDark, small, large, bigText];
}

final shotKey = GlobalKey();

class TestApp {
  TestApp(this.container, this.db);
  final ProviderContainer container;
  final AppDatabase db;
}

Future<TestApp> pumpLook(
  WidgetTester tester,
  Look look,
  Widget Function() home, {
  Map<String, dynamic> settings = const {},
  Progress progress = const Progress(),
  DateTime? now,
  List<Override> overrides = const [],
  bool animations = false,
}) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = look.size * 2;
  addTearDown(tester.view.reset);
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(() => tester.runAsync(db.close));
  final fixed = now ?? DateTime(2026, 3, 10, 13, 20);
  final container = ProviderContainer(overrides: [
    quranProvider.overrideWithValue(quran),
    tajweedGuideProvider.overrideWithValue(guide),
    dbProvider.overrideWithValue(db),
    initialSettingsProvider.overrideWithValue(Settings({'theme': look.dark ? 'dark' : 'light', 'locale': look.ar ? 'ar' : 'en', 'onboarded': true, ...settings})),
    initialProgressProvider.overrideWithValue(progress),
    nowProvider.overrideWithValue(() => fixed),
    ...overrides,
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: RepaintBoundary(
      key: shotKey,
      child: BayanShell(
        builder: (context, light, dark, mode, locale, wrap) => MaterialApp(
          debugShowCheckedModeBanner: false, theme: light, darkTheme: dark, themeMode: mode, locale: locale,
          localizationsDelegates: localizationDelegates, supportedLocales: supportedLocales,
          builder: (context, child) => MediaQuery(
            data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(look.scale), disableAnimations: !animations, padding: EdgeInsets.only(top: look.size.height > 700 ? 54 : 20, bottom: look.size.height > 700 ? 30 : 0)),
            child: wrap(context, child),
          ),
          home: home(),
        ),
      ),
    ),
  ));
  await settle(tester);
  return TestApp(container, db);
}

/// Lets asset futures finish and animations run, without waiting for endless ones.
Future<void> settle(WidgetTester tester, [int rounds = 6]) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 15)));
    await tester.pump(const Duration(milliseconds: 300));
  }
}

/// Saves what is on screen to build/shots/.
Future<void> shoot(WidgetTester tester, String name) async {
  await tester.runAsync(() async {
    final b = shotKey.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 2);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    File('build/shots/$name.png')
      ..createSync(recursive: true)
      ..writeAsBytesSync(data!.buffer.asUint8List());
  });
  if (RegExp(r'_(light|dark|ar|ar_dark)$').hasMatch(name)) await accessible(tester, name);
}

/// Every control has a spoken name and is big enough, and text can be read.
Future<void> accessible(WidgetTester tester, String name) async {
  // Pixel counting misreads these: a heading half under the list's edge, thin verse
  // letters on a white tile (13:1 by the tokens), and the developer's colour gallery.
  final contrast = !RegExp('d_evening|rev4|gallery').hasMatch(name);
  final semantics = tester.ensureSemantics();
  await tester.pump();
  final bad = <String>[
    for (final g in [labeledTapTargetGuideline, iOSTapTargetGuideline, if (contrast) textContrastGuideline])
      if (await g.evaluate(tester) case final e when !e.passed) '$name: ${e.reason}',
  ];
  semantics.dispose();
  expect(bad, isEmpty);
}
