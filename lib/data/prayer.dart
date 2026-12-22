import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:timezone/timezone.dart' as tz;

import '../domain/prayer/times.dart';
import 'clock.dart';
import 'settings.dart';

class City {
  const City(this.name, this.ar, this.country, this.lat, this.lon, this.zone);
  final String name, ar, country, zone;
  final double lat, lon;
  String label(bool arabic) => arabic && ar.isNotEmpty ? ar : name;
}

final citiesProvider = FutureProvider<List<City>>((_) async => [
  for (final l in (await rootBundle.loadString('assets/geo/cities.tsv', cache: false)).split('\n'))
    if (l.split('\t') case [final n, final a, final c, final lat, final lon, final z]) City(n, a, c, double.parse(lat), double.parse(lon), z),
]);

/// Accents and letter case do not matter when searching for a place.
String foldLatin(String s) {
  const from = 'àáâãäåāăąçćčďđèéêëēėęěğìíîïīįıłñńňòóôõöøōőřśşšșťţțùúûüūůűýÿžźż';
  const to = 'aaaaaaaaacccddeeeeeeeegiiiiiiilnnnooooooooorssssttt' 'uuuuuuuyyzzz';
  final b = StringBuffer();
  for (final ch in s.toLowerCase().split('')) {
    final i = from.indexOf(ch);
    b.write(i < 0 ? ch : to[i]);
  }
  return b.toString();
}

List<City> searchCities(List<City> all, String query) {
  final q = foldLatin(query.trim());
  if (q.isEmpty) return const [];
  final starts = <City>[], has = <City>[];
  for (final c in all) {
    final n = foldLatin(c.name);
    if (n.startsWith(q) || c.ar.startsWith(q)) {
      starts.add(c);
    } else if (n.contains(q) || c.ar.contains(q)) {
      has.add(c);
    }
    if (starts.length >= 30) break;
  }
  return [...starts, ...has].take(30).toList();
}

City nearestCity(List<City> all, double lat, double lon) => all.reduce((a, b) {
  double d(City c) => (c.lat - lat) * (c.lat - lat) + (c.lon - lon) * (c.lon - lon) * .6;
  return d(a) <= d(b) ? a : b;
});

final prayerConfigProvider = Provider<PrayerConfig>((ref) {
  final m = ref.pref(Prefs.method);
  final off = ref.pref(Prefs.offsets);
  return PrayerConfig(
    method: m.isEmpty ? 'muslimWorldLeague' : m,
    hanafi: ref.pref(Prefs.hanafi),
    highLat: HighLat.values.asNameMap()[ref.pref(Prefs.highLat)] ?? HighLat.auto,
    offsets: {for (final p in PrayerId.values) if (off[p.name] case final num n) p: n.toInt()},
  );
});

/// Zone of the chosen place, or null to use the phone's own.
final placeZoneProvider = Provider<tz.Location?>((ref) {
  final z = ref.pref(Prefs.zone);
  if (z.isEmpty) return null;
  try {
    return tz.getLocation(z);
  } on Exception {
    return null;
  }
});

final hasPlaceProvider = Provider<bool>((ref) => ref.pref(Prefs.latitude) != null && ref.pref(Prefs.longitude) != null);

class PrayerView {
  PrayerView({required this.day, required this.next, required this.current, required this.sky, required this.zone, required this.real, required this.now, required this.yesterdayIsha});
  final PrayerDay day;
  final ({PrayerId id, DateTime at, bool tomorrow}) next;
  final PrayerId? current;
  final SkyMoment sky;
  final tz.Location? zone;

  /// False when no place is chosen: only the sky may use these times.
  final bool real;
  final DateTime now;
  final DateTime yesterdayIsha;
  Duration get until => next.at.difference(now.toUtc());
  DateTime local(DateTime utc) => zone == null ? utc.toLocal() : tz.TZDateTime.from(utc, zone!);
}

/// Times for any local date at the chosen place.
final prayerDayProvider = Provider.family<PrayerDay?, DateTime>((ref, date) {
  final lat = ref.pref(Prefs.latitude), lon = ref.pref(Prefs.longitude);
  if (lat == null || lon == null) return null;
  return prayerDay(date.year, date.month, date.day, lat, lon, ref.watch(prayerConfigProvider));
});

final prayerProvider = Provider<PrayerView>((ref) {
  final now = ref.watch(tickProvider);
  final zone = ref.watch(placeZoneProvider);
  final here = zone == null ? now : tz.TZDateTime.from(now.toUtc(), zone);
  final date = DateTime(here.year, here.month, here.day);
  final real = ref.watch(prayerDayProvider(date));
  final day = real ?? clockDay(now);
  final tomorrow = (real == null ? null : ref.watch(prayerDayProvider(DateTime(date.year, date.month, date.day + 1)))) ?? clockDay(now.add(const Duration(days: 1)));
  final yesterday = (real == null ? null : ref.watch(prayerDayProvider(DateTime(date.year, date.month, date.day - 1)))) ?? clockDay(now.subtract(const Duration(days: 1)));
  final utc = now.toUtc();
  return PrayerView(
    day: day, next: nextPrayer(utc, day, tomorrow), current: currentPrayer(utc, day), sky: skyAt(utc, day), zone: zone, real: real != null, now: now, yesterdayIsha: yesterday.isha,
  );
});

/// Umm al-Qura date with the learner's own adjustment.
HijriCalendar hijriOf(DateTime date, int shift) => HijriCalendar.fromDate(DateTime(date.year, date.month, date.day + shift, 12));
final hijriProvider = Provider<HijriCalendar>((ref) => hijriOf(ref.watch(prayerProvider).now, ref.pref(Prefs.hijriShift)));
