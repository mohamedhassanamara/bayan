import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:ui' show DartPluginRegistrant;

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:workmanager/workmanager.dart';

import '../data/db.dart';
import '../data/progress.dart';
import '../data/quran.dart';
import '../data/settings.dart';
import 'home_widgets.dart';
import 'reminders.dart';

const refreshTask = 'app.bayan.bayan.refresh';

/// Woken a few times a day by the phone, and after a zone change on Android:
/// plans the reminders again and refreshes the home-screen widgets.
@pragma('vm:entry-point')
void backgroundMain() => Workmanager().executeTask((_, _) async {
  WidgetsFlutterBinding.ensureInitialized();
  DartPluginRegistrant.ensureInitialized();
  AppDatabase? db;
  ProviderContainer? c;
  try {
    tzdata.initializeTimeZones();
    await readPhoneZone();
    final (quran, guide) = await loadQuran();
    db = AppDatabase();
    final row = await (db.select(db.kvItems)..where((t) => t.key.equals('settings'))).getSingleOrNull();
    c = ProviderContainer(overrides: [
      quranProvider.overrideWithValue(quran), tajweedGuideProvider.overrideWithValue(guide), dbProvider.overrideWithValue(db),
      initialSettingsProvider.overrideWithValue(Settings(row == null ? const {} : jsonDecode(row.value) as Map<String, dynamic>)),
      initialProgressProvider.overrideWithValue(await loadProgress(db)),
    ]);
    await c.read(reminderServiceProvider.notifier).syncInBackground();
    await updateHomeWidgets(c.read);
    return true;
  } on Object {
    return false; // nothing is touched; the app plans again when opened
  } finally {
    c?.dispose();
    await db?.close();
  }
});

Future<void> startBackground() async {
  if (!Platform.isAndroid && !Platform.isIOS) return;
  try {
    await Workmanager().initialize(backgroundMain);
    await Workmanager().registerPeriodicTask(refreshTask, refreshTask, frequency: const Duration(hours: 6), existingWorkPolicy: ExistingPeriodicWorkPolicy.keep);
  } on Object {
    // the app still plans on every opening
  }
}
