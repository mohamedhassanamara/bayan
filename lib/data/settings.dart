import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/config.dart';
import 'db.dart';

/// Overridden in main().
final dbProvider = Provider<AppDatabase>((_) => throw UnimplementedError());

class Pref<T> {
  const Pref(this.key, this.fallback);
  final String key;
  final T fallback;
}

abstract final class Prefs {
  static const theme = Pref('theme', 'light'); // light, dark, system
  static const locale = Pref('locale', ''); // empty = follow the phone
  static const onboarded = Pref('onboarded', false);
  static const goal = Pref('goal', 'memorize'); // memorize, read, both
  static const dailyGoal = Pref('dailyGoal', 1);
  static const reciter = Pref('reciter', AudioRules.defaultReciter);
  static const speed = Pref('speed', 1.0);
  static const repeats = Pref('repeats', 3);
  static const gap = Pref('gap', 1.0);
  static const tajweed = Pref('tajweed', true);
  static const underline = Pref('underline', true);
  static const verseSize = Pref('verseSize', 1);
  static const sounds = Pref('sounds', true);
  static const volume = Pref('volume', 0.7);
  static const haptics = Pref('haptics', true);
  static const readLayout = Pref('readLayout', 'ayah'); // ayah, pages, scroll
  static const readTheme = Pref('readTheme', 'app'); // app, sepia, dark
  static const readTranslation = Pref('readTranslation', false);
  static const readTajweed = Pref('readTajweed', true);
  static const readSize = Pref('readSize', 0);
  static const understand = Pref<bool?>('understand', null); // null = on in ayah by ayah only
  static const textSize = Pref('textSize', 1); // explanations
  static const keepAwake = Pref('keepAwake', true);
  static const latitude = Pref<double?>('lat', null);
  static const longitude = Pref<double?>('lon', null);
  static const place = Pref('place', '');
  static const placeAr = Pref('placeAr', '');
  static const zone = Pref('zone', ''); // empty = the phone's zone
  static const method = Pref('method', ''); // empty = suggested for the place
  static const hanafi = Pref('hanafi', false);
  static const highLat = Pref('highLat', 'auto');
  static const offsets = Pref<Map<String, dynamic>>('offsets', {});
  static const hijriShift = Pref('hijriShift', 0);
  static const reminders = Pref<Map<String, dynamic>>('reminders', {});
  static const devDays = Pref('devDays', 0);
}

class Settings {
  const Settings(this.raw);
  final Map<String, dynamic> raw;
  T call<T>(Pref<T> p) {
    final v = raw[p.key];
    if (v is T) return v;
    if (v is num && p.fallback is double) return v.toDouble() as T;
    return p.fallback;
  }
}

/// Loaded once in main() and written through on every change.
final initialSettingsProvider = Provider<Settings>((_) => const Settings({}));

class SettingsStore extends Notifier<Settings> {
  @override
  Settings build() => ref.read(initialSettingsProvider);

  void put<T>(Pref<T> p, T value) => putAll({p.key: value});

  void putAll(Map<String, dynamic> values) {
    final next = {...state.raw, ...values}..removeWhere((_, v) => v == null);
    state = Settings(next);
    unawaited(ref.read(dbProvider).putKv('settings', jsonEncode(next)));
  }
}

final settingsProvider = NotifierProvider<SettingsStore, Settings>(SettingsStore.new);

extension SettingsRef on Ref {
  T pref<T>(Pref<T> p) => watch(settingsProvider.select((s) => s(p)));
}

extension SettingsWidgetRef on WidgetRef {
  T pref<T>(Pref<T> p) => watch(settingsProvider.select((s) => s(p)));
  T readPref<T>(Pref<T> p) => read(settingsProvider)(p);
  void put<T>(Pref<T> p, T v) => read(settingsProvider.notifier).put(p, v);
}
