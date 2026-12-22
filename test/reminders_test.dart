import 'package:bayan/domain/dates.dart';
import 'package:bayan/domain/prayer/times.dart';
import 'package:bayan/domain/reminders.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

const allPrayers = {'p.fajr': true, 'p.dhuhr': true, 'p.asr': true, 'p.maghrib': true, 'p.isha': true};
const allBefore = {'b.fajr': 15, 'b.dhuhr': 10, 'b.asr': 10, 'b.maghrib': 10, 'b.isha': 10};
const allOthers = {'anchor.on': true, 'lesson.on': true, 'morning.on': true, 'evening.on': true, 'khatma.on': true, 'kahf.on': true, 'streak.on': true};

void main() {
  tzdata.initializeTimeZones();

  ReminderPlan plan(Map<String, dynamic> cfg, {String zone = 'Africa/Tunis', double lat = 36.8, double lon = 10.18, String method = 'tunisia', DateTime? local, ReminderFacts facts = const ReminderFacts(), bool place = true}) {
    final z = tz.getLocation(zone);
    final l = local ?? DateTime(2026, 3, 10, 9);
    final now = tz.TZDateTime(z, l.year, l.month, l.day, l.hour, l.minute);
    return planReminders(
      now: now.toUtc(), today: toDay(now), config: ReminderConfig(cfg), facts: facts,
      prayers: (d) {
        if (!place) return null;
        final x = dayToLocal(d);
        return prayerDay(x.year, x.month, x.day, lat, lon, PrayerConfig(method: method));
      },
      instant: (d, h, m) {
        final x = dayToLocal(d);
        return tz.TZDateTime(z, x.year, x.month, x.day, h, m).toUtc();
      },
    );
  }

  tz.TZDateTime at(PlannedReminder p, [String zone = 'Africa/Tunis']) => tz.TZDateTime.from(p.at, tz.getLocation(zone));

  test('nothing is planned until something is switched on', () => expect(plan({}).items, isEmpty));

  test('stays under 60, in order, in the future, and ends by asking to open the app', () {
    for (final cfg in [allPrayers, {...allPrayers, ...allBefore}, {...allPrayers, ...allBefore, ...allOthers}, allOthers, {'kahf.on': true}, {...allOthers, ...allPrayers, 'max': 20, 'quiet.on': false}]) {
      final facts = ReminderFacts(khatma: true, streak: 4, due: (_) => 3, anchors: {for (final p in PrayerId.values) p: const [(surah: 113, ayah: 1)]});
      final p = plan(cfg, facts: facts);
      expect(p.items.length, lessThan(60));
      expect(p.items.last.kind, ReminderKind.renew);
      expect(p.items.where((x) => x.kind == ReminderKind.renew).length, 1);
      for (var i = 1; i < p.items.length; i++) {
        expect(p.items[i].at.isBefore(p.items[i - 1].at), isFalse);
      }
      expect(p.items.first.at.isAfter(DateTime.utc(2026, 3, 10, 8)), isTrue);
    }
  });

  test('prayers come first: no planned day ever misses one', () {
    final p = plan({...allPrayers, ...allBefore, ...allOthers, 'max': 9, 'quiet.on': false}, facts: ReminderFacts(khatma: true, streak: 2, anchors: {PrayerId.maghrib: const [(surah: 113, ayah: 1)]}));
    final days = <String, Set<PrayerId>>{};
    for (final x in p.items.where((x) => x.kind == ReminderKind.prayer)) {
      days.putIfAbsent(toDay(at(x)), () => {}).add(x.prayer!);
    }
    expect(days.length, greaterThanOrEqualTo(3));
    for (final d in days.keys.skip(1)) {
      expect(days[d], PrayerId.values.toSet(), reason: d);
    }
  });

  test('prayers alone reach more than eleven days', () => expect(at(plan(allPrayers).items.last).difference(DateTime(2026, 3, 10)).inDays, greaterThanOrEqualTo(10)));

  test('a prayer that has already begun is not announced', () {
    final p = plan(allPrayers, local: DateTime(2026, 3, 10, 13));
    expect(p.items.first.prayer, PrayerId.asr);
  });

  test('the ayah to recite rides inside the prayer reminder, or stands alone', () {
    final f = ReminderFacts(anchors: {PrayerId.maghrib: const [(surah: 113, ayah: 1)]});
    final inside = plan({...allPrayers, 'anchor.on': true}, facts: f);
    expect(inside.items.where((x) => x.kind == ReminderKind.anchor), isEmpty);
    expect(inside.items.firstWhere((x) => x.prayer == PrayerId.maghrib).refs.single, (surah: 113, ayah: 1));
    final alone = plan({'anchor.on': true}, facts: f);
    expect(alone.items.first.kind, ReminderKind.anchor);
  });

  test('summer time: the clock time stays, the instant moves', () {
    // Paris moves its clocks on 29 March 2026
    final p = plan({'morning.on': true, 'morning.at': '08:00'}, zone: 'Europe/Paris', lat: 48.85, lon: 2.35, method: 'france', local: DateTime(2026, 3, 27, 12));
    final list = p.items.where((x) => x.kind == ReminderKind.morning).toList();
    expect({for (final x in list) at(x, 'Europe/Paris').hour}, {8});
    expect(list[1].at.difference(list[0].at).inHours, 23);
    expect(list[2].at.difference(list[1].at).inHours, 24);
  });

  test('another zone, method or language of place gives other instants', () {
    final tunis = plan(allPrayers).items.first.at;
    expect(plan(allPrayers, zone: 'Asia/Jakarta', lat: -6.2, lon: 106.8).items.first.at, isNot(tunis));
    expect(plan(allPrayers, method: 'northAmerica').items.firstWhere((x) => x.prayer == PrayerId.isha).at, isNot(plan(allPrayers).items.firstWhere((x) => x.prayer == PrayerId.isha).at));
  });

  test('quiet hours hold everything but prayers', () {
    final p = plan({...allPrayers, 'khatma.on': true, 'khatma.at': '23:15'}, facts: const ReminderFacts(khatma: true));
    expect(p.items.where((x) => x.kind == ReminderKind.khatma), isEmpty);
    expect(p.held.first.kind, ReminderKind.khatma);
    expect(p.items.where((x) => x.prayer == PrayerId.fajr), isNotEmpty);
    // early morning belongs to the night before
    expect(plan({'morning.on': true, 'morning.at': '03:00'}).items, isEmpty);
    expect(plan({'morning.on': true, 'morning.at': '03:00', 'quiet.on': false}).items, isNotEmpty);
  });

  test('the daily maximum keeps the more important ones', () {
    final p = plan({...allOthers, 'max': 2}, facts: const ReminderFacts(khatma: true, streak: 3));
    final byDay = <String, List<ReminderKind>>{};
    for (final x in p.items.where((x) => x.kind != ReminderKind.renew)) {
      byDay.putIfAbsent(toDay(at(x)), () => []).add(x.kind);
    }
    expect(byDay.values.every((d) => d.length <= 2), isTrue);
    expect(byDay['2026-03-11']!.toSet(), {ReminderKind.morning, ReminderKind.lesson});
  });

  test('Al-Kahf only on Friday', () {
    final p = plan({'kahf.on': true});
    expect(p.items.where((x) => x.kind == ReminderKind.kahf).every((x) => at(x).weekday == DateTime.friday), isTrue);
    expect(p.items.first.route, '/reader/18/1');
  });

  test('done for today means quiet for today', () {
    final cfg = {'lesson.on': true, 'streak.on': true, 'khatma.on': true, 'quiet.on': false};
    final done = plan(cfg, facts: const ReminderFacts(khatma: true, khatmaDoneToday: true, goalMetToday: true, activeToday: true, streak: 5));
    expect(done.items.where((x) => toDay(at(x)) == '2026-03-10'), isEmpty);
    expect(done.items.where((x) => x.kind == ReminderKind.streak).length, 1); // tomorrow
    final open = plan(cfg, facts: const ReminderFacts(khatma: true, streak: 5));
    expect(open.items.where((x) => toDay(at(x)) == '2026-03-10').length, 3);
    expect(plan({'streak.on': true}).items, isEmpty, reason: 'no streak, no reminder');
  });

  test('reviews due open the reviews, otherwise the next lesson', () {
    final p = plan({'lesson.on': true, 'lesson.at': '18:00'}, facts: ReminderFacts(due: (d) => d == '2026-03-10' ? 4 : 0));
    expect((p.items[0].count, p.items[0].route), (4, '/review'));
    expect((p.items[1].count, p.items[1].route), (0, '/learn'));
  });

  test('without a place, clock-time reminders still work', () {
    final p = plan({...allPrayers, 'lesson.on': true, 'lesson.at': '18:00', 'morning.on': true}, place: false);
    expect(p.items.map((x) => x.kind).toSet(), {ReminderKind.lesson, ReminderKind.renew});
  });

  test('times are read back as written and nonsense falls back', () {
    for (final s in ['21:05', 'maghrib+20', 'fajr+0']) {
      expect('${When.parse(s)}', s);
    }
    for (final s in ['25:00', 'noon+3', '', null, 7]) {
      expect(When.parse(s), isNull);
    }
    expect('${const ReminderConfig({'lesson.at': 'x'}).when(ReminderKind.lesson)}', 'maghrib+20');
  });
}
