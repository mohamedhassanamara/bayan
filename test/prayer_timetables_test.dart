import 'package:bayan/domain/prayer/times.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

/// Published times, copied from the pages named here on 2026-12-22.
/// Order: Fajr, sunrise, Dhuhr, Asr, Maghrib, Isha. `-` where the publisher
/// uses another rule for that prayer than the method under test.
class Table {
  const Table(this.city, this.source, this.lat, this.lon, this.zone, this.method, this.rows, {this.within = 2});
  final String city, source, zone, method;
  final double lat, lon;
  final Map<String, String> rows;
  final int within;
}

const tables = [
  Table('Istanbul', 'Diyanet, namazvakitleri.diyanet.gov.tr (official)', 41.0082, 28.9784, 'Europe/Istanbul', 'turkiye', {
    '2027-01-15': '06:50 08:20 13:18 15:44 18:06 19:31', '2027-04-15': '04:47 06:19 13:09 16:52 19:50 21:15',
    '2027-07-15': '03:43 05:37 13:15 17:13 20:43 22:28', '2027-10-15': '05:44 07:08 12:55 16:00 18:32 19:51',
  }, within: 3),
  // London prints its own Isha, 3 to 11 minutes after ours in January.
  Table('London', 'East London Mosque, London Unified Timetable (official)', 51.5074, -0.1278, 'Europe/London', 'moonsightingCommittee', {
    '2026-01-01': '06:26 08:03 12:09 13:46 16:05 -', '2026-01-15': '06:20 07:57 12:15 14:02 16:24 -', '2026-01-31': '06:00 07:37 12:19 14:24 16:51 -',
  }, within: 3),
  Table('London, ISNA', 'edarabia.com', 51.5074, -0.1278, 'Europe/London', 'northAmerica', {
    '2027-01-15': '- 08:01 12:11 14:00 16:21 -', '2027-06-15': '02:53 04:44 13:02 17:24 21:20 23:11',
  }),
  Table('Mecca', 'edarabia.com, Umm al-Qura', 21.4225, 39.8262, 'Asia/Riyadh', 'ummAlQura', {
    '2027-01-01': '05:37 06:58 12:24 15:29 17:50 19:20', '2027-01-15': '05:40 07:01 12:30 15:37 17:59 19:29', '2027-06-01': '04:11 05:38 12:18 15:35 18:59 20:29', '2027-06-30': '04:14 05:42 12:24 15:43 19:07 20:37',
  }),
  // The page prints Tunis with Mecca's Fajr and Isha, so only the others compare.
  Table('Tunis', 'edarabia.com', 36.8065, 10.1815, 'Africa/Tunis', 'tunisia', {
    '2027-01-01': '- 07:32 12:23 14:56 17:14 -', '2027-01-31': '- 07:23 12:33 15:22 17:44 -', '2027-06-01': '- 05:02 12:18 16:08 19:33 -', '2027-06-30': '- 05:04 12:23 16:15 19:43 -',
  }),
  Table('Tunis, 18 and 18 degrees', 'api.aladhan.com, method 18 "Tunisia"', 36.8065, 10.1815, 'Africa/Tunis', 'tunisia', {
    '2027-01-15': '06:00 07:31 12:29 15:07 17:26 18:57', '2027-06-15': '03:08 05:00 12:20 16:11 19:40 21:32',
  }),
  Table('Oslo', 'edarabia.com, Muslim World League', 59.9139, 10.7522, 'Europe/Oslo', 'muslimWorldLeague', {
    '2027-01-01': '06:35 09:19 12:21 13:14 15:23 17:58', '2027-01-15': '06:28 09:05 12:27 13:32 15:50 18:18', '2027-01-31': '06:07 08:34 12:31 14:01 16:29 18:48',
    '2027-06-01': '02:25 04:08 13:15 17:51 22:23 24:01', '2027-06-15': '02:21 03:55 13:18 17:59 22:41 24:10', '2027-06-30': '02:24 04:00 13:21 18:02 22:42 24:12',
  }, within: 5),
  Table('Cairo', 'edarabia.com, Egyptian authority', 30.0444, 31.2357, 'Africa/Cairo', 'egyptian', {
    '2027-01-01': '05:18 06:51 11:58 14:47 17:06 18:29', '2027-01-31': '05:17 06:46 12:08 15:09 17:31 18:51', '2027-06-01': '04:11 05:54 12:53 16:29 19:51 21:23', '2027-06-30': '04:11 05:57 12:59 16:34 20:00 21:34',
  }),
  Table('Jakarta', 'edarabia.com', -6.2088, 106.8456, 'Asia/Jakarta', 'ummAlQura', {
    '2027-01-15': '- 05:48 12:02 15:26 18:15 -', '2027-06-15': '- 06:00 11:53 15:15 17:46 -',
  }, within: 3),
];

void main() {
  tzdata.initializeTimeZones();
  for (final t in tables) {
    test('${t.city}: ${t.source}', () {
      final zone = tz.getLocation(t.zone);
      final off = <String>[];
      var worst = 0;
      for (final e in t.rows.entries) {
        final [y, m, d] = e.key.split('-').map(int.parse).toList();
        final p = prayerDay(y, m, d, t.lat, t.lon, PrayerConfig(method: t.method));
        final ours = [p.fajr, p.sunrise, p.dhuhr, p.asr, p.maghrib, p.isha];
        final row = e.value.split(' ');
        final diff = <String>[];
        for (var i = 0; i < 6; i++) {
          if (row[i] == '-') {
            diff.add('-');
            continue;
          }
          final [h, min] = row[i].split(':').map(int.parse).toList();
          final delta = ours[i].difference(tz.TZDateTime(zone, y, m, d, h, min)).inSeconds / 60;
          diff.add(delta.toStringAsFixed(1));
          if (delta.abs() > worst) worst = delta.abs().ceil();
        }
        off.add('${e.key}: ${diff.join('  ')}');
      }
      printOnFailure('${t.city} minutes off\n${off.join('\n')}');
      expect(worst, lessThanOrEqualTo(t.within));
    });
  }
}
