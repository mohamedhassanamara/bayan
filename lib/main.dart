import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import 'app.dart';
import 'data/db.dart';
import 'data/progress.dart';
import 'data/quran.dart';
import 'data/settings.dart';
import 'design/widgets.dart';
import 'features/more/about_screen.dart' show registerLicences;
import 'router.dart';
import 'services/audio.dart';
import 'services/feedback.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  registerLicences();
  tzdata.initializeTimeZones();
  final results = await Future.wait<Object?>([
    loadQuran(), openData(), _audio(),
    FlutterTimezone.getLocalTimezone().then<Object?>((z) => z.identifier, onError: (_) => null),
  ]);
  final (quran, guide) = results[0]! as (Quran, TajweedGuide);
  final data = results[1]! as OpenedData;
  final audio = results[2] as (BayanAudioHandler, String)?;
  if (results[3] case final String zone) {
    try {
      tz.setLocalLocation(tz.getLocation(zone));
    } on Exception {
      // an unknown zone name: device local time still works
    }
  }
  runApp(ProviderScope(
    overrides: [
      quranProvider.overrideWithValue(quran),
      tajweedGuideProvider.overrideWithValue(guide),
      dbProvider.overrideWithValue(data.db),
      initialSettingsProvider.overrideWithValue(data.settings),
      initialProgressProvider.overrideWithValue(data.progress),
      if (audio != null) ...[audioHandlerProvider.overrideWithValue(audio.$1), audioFolderProvider.overrideWithValue(audio.$2)],
    ],
    child: BayanApp(startedFresh: data.damaged),
  ));
  unawaited(Feel.init());
}

Future<(BayanAudioHandler, String)?> _audio() async {
  try {
    return await initAudio();
  } on Exception {
    return null;
  }
}

class OpenedData {
  const OpenedData(this.db, this.settings, this.progress, {this.damaged = false});
  final AppDatabase db;
  final Settings settings;
  final Progress progress;
  final bool damaged;
}

Future<OpenedData> _load(AppDatabase db, {bool damaged = false}) async {
  final row = await (db.select(db.kvItems)..where((t) => t.key.equals('settings'))).getSingleOrNull();
  return OpenedData(db, Settings(row == null ? const {} : jsonDecode(row.value) as Map<String, dynamic>), await loadProgress(db), damaged: damaged);
}

/// Data that cannot be read is set aside, never deleted.
Future<OpenedData> openData() async {
  final db = AppDatabase();
  try {
    return await _load(db);
  } on Object {
    await db.close().catchError((_) {});
    final dir = (await getApplicationDocumentsDirectory()).path;
    final stamp = DateTime.now().millisecondsSinceEpoch;
    for (final ext in ['', '-wal', '-shm']) {
      final f = File(p.join(dir, 'bayan.sqlite$ext'));
      if (f.existsSync()) await f.rename(p.join(dir, 'bayan-damaged-$stamp.sqlite$ext'));
    }
    return _load(AppDatabase(), damaged: true);
  }
}

class BayanApp extends ConsumerStatefulWidget {
  const BayanApp({super.key, this.startedFresh = false});
  final bool startedFresh;
  @override
  ConsumerState<BayanApp> createState() => _BayanAppState();
}

class _BayanAppState extends ConsumerState<BayanApp> {
  @override
  void initState() {
    super.initState();
    ref.listenManual(settingsProvider, (_, s) {
      Feel.sounds = s(Prefs.sounds);
      Feel.haptics = s(Prefs.haptics);
      Feel.volume = s(Prefs.volume);
    }, fireImmediately: true);
    if (widget.startedFresh) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final c = rootKey.currentContext;
        if (c != null) toast(c, c.l.damagedNotice);
      });
    }
  }

  @override
  Widget build(BuildContext context) => BayanShell(
    builder: (context, light, dark, mode, locale, wrap) => MaterialApp.router(
      title: 'Bayan', debugShowCheckedModeBanner: false, theme: light, darkTheme: dark, themeMode: mode, locale: locale,
      localizationsDelegates: localizationDelegates, supportedLocales: supportedLocales, builder: wrap, routerConfig: ref.watch(routerProvider),
    ),
  );
}
