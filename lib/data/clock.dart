import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/dates.dart';
import 'settings.dart';

/// Every "now" goes through here, so tests and the developer date control can
/// move time.
final nowProvider = Provider<DateTime Function()>((ref) {
  final shift = ref.pref(Prefs.devDays);
  return () {
    final n = DateTime.now();
    return shift == 0 ? n : DateTime(n.year, n.month, n.day + shift, n.hour, n.minute, n.second);
  };
});

/// Rebuilds its watchers every half minute.
final tickProvider = NotifierProvider<Ticker30, DateTime>(Ticker30.new);

class Ticker30 extends Notifier<DateTime> {
  @override
  DateTime build() {
    final now = ref.watch(nowProvider);
    final t = Timer.periodic(const Duration(seconds: 30), (_) => state = now());
    ref.onDispose(t.cancel);
    return now();
  }
}

final todayProvider = Provider<Day>((ref) => ref.watch(tickProvider.select(toDay)));
