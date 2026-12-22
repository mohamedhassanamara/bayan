import 'config.dart';
import 'dates.dart';
import 'prayer/times.dart';
import 'srs.dart' show AyahRef;

/// Lower index goes first when places are short.
enum ReminderKind { prayer, before, anchor, lesson, morning, evening, khatma, kahf, streak, renew }

/// "21:00", or "maghrib+20": minutes after a prayer.
class When {
  const When.time(this.hour, this.minute) : prayer = null, after = 0;
  const When.afterPrayer(PrayerId this.prayer, this.after) : hour = 0, minute = 0;
  final int hour, minute, after;
  final PrayerId? prayer;

  static When? parse(Object? s) {
    if (s is! String) return null;
    final t = RegExp(r'^(\d{1,2}):(\d{2})$').firstMatch(s);
    if (t != null) {
      final h = int.parse(t[1]!), m = int.parse(t[2]!);
      return h < 24 && m < 60 ? When.time(h, m) : null;
    }
    final p = RegExp(r'^([a-z]+)\+(\d{1,3})$').firstMatch(s);
    final id = p == null ? null : PrayerId.values.asNameMap()[p[1]!];
    return id == null ? null : When.afterPrayer(id, int.parse(p![2]!));
  }

  @override
  String toString() => prayer == null ? '${'$hour'.padLeft(2, '0')}:${'$minute'.padLeft(2, '0')}' : '${prayer!.name}+$after';
}

/// The reminders that have their own switch and time.
const timedReminders = [ReminderKind.lesson, ReminderKind.morning, ReminderKind.evening, ReminderKind.khatma, ReminderKind.kahf, ReminderKind.streak];

const _defaultWhen = {
  ReminderKind.lesson: When.afterPrayer(PrayerId.maghrib, 20),
  ReminderKind.morning: When.afterPrayer(PrayerId.fajr, 30),
  ReminderKind.evening: When.afterPrayer(PrayerId.asr, 30),
  ReminderKind.khatma: When.time(21, 0),
  ReminderKind.kahf: When.time(10, 0),
  ReminderKind.streak: When.time(20, 30),
};

class ReminderConfig {
  const ReminderConfig(this.raw);

  /// As stored in settings. Everything is off until switched on.
  final Map<String, dynamic> raw;

  bool prayerOn(PrayerId p) => raw['p.${p.name}'] == true;
  int before(PrayerId p) => switch (raw['b.${p.name}']) { final int n => n, _ => 0 };
  bool on(ReminderKind k) => raw['${k.name}.on'] == true;
  When when(ReminderKind k) => When.parse(raw['${k.name}.at']) ?? _defaultWhen[k]!;
  bool get quiet => raw['quiet.on'] != false;
  When get quietFrom => When.parse(raw['quiet.from']) ?? const When.time(22, 30);
  When get quietTo => When.parse(raw['quiet.to']) ?? const When.time(4, 30);
  int get dailyMax => switch (raw['max']) { final int n => n, _ => ReminderRules.dailyMax };
  bool get any => raw.entries.any((e) => e.value == true && (e.key.startsWith('p.') || (e.key.endsWith('.on') && e.key != 'quiet.on')));
}

class PlannedReminder {
  const PlannedReminder(this.kind, this.at, {this.prayer, this.minutes = 0, this.refs = const [], this.count = 0, required this.route});
  final ReminderKind kind;

  /// UTC instant.
  final DateTime at;
  final PrayerId? prayer;
  final int minutes, count;

  /// Ayahs to recite in this prayer. Names only, never their text.
  final List<AyahRef> refs;
  final String route;
}

/// What the learner's day looks like, worked out by the caller.
class ReminderFacts {
  const ReminderFacts({this.due, this.anchors = const {}, this.khatma = false, this.khatmaDoneToday = false, this.streak = 0, this.goalMetToday = false, this.activeToday = false});

  /// Reviews waiting on a date.
  final int Function(Day day)? due;
  final Map<PrayerId, List<AyahRef>> anchors;
  final bool khatma, khatmaDoneToday, goalMetToday, activeToday;
  final int streak;
}

class ReminderPlan {
  const ReminderPlan(this.items, this.held);
  final List<PlannedReminder> items;

  /// Left out by quiet hours or the daily maximum, for the test screen.
  final List<PlannedReminder> held;
}

/// Plans every pending notification at once. [instant] turns a local date and
/// clock time into a UTC instant, so summer time is the caller's zone's work.
ReminderPlan planReminders({
  required DateTime now,
  required Day today,
  required ReminderConfig config,
  required ReminderFacts facts,
  required PrayerDay? Function(Day day) prayers,
  required DateTime Function(Day day, int hour, int minute) instant,
  int capacity = ReminderRules.capacity,
}) {
  if (!config.any) return const ReminderPlan([], []);
  final soon = now.add(const Duration(seconds: 20));
  final held = <PlannedReminder>[];

  DateTime? resolve(Day d, When w) {
    if (w.prayer == null) return instant(d, w.hour, w.minute);
    return prayers(d)?.of(w.prayer!).add(Duration(minutes: w.after));
  }

  bool quiet(DateTime at, Day d) {
    if (!config.quiet) return false;
    // the night before, this day, and the coming night
    for (final s in [addDays(d, -1), d]) {
      final from = instant(s, config.quietFrom.hour, config.quietFrom.minute);
      var to = instant(s, config.quietTo.hour, config.quietTo.minute);
      if (!to.isAfter(from)) to = instant(addDays(s, 1), config.quietTo.hour, config.quietTo.minute);
      if (!at.isBefore(from) && at.isBefore(to)) return true;
    }
    return false;
  }

  List<PlannedReminder> prayerItems(Day d) {
    final t = prayers(d);
    if (t == null) return const [];
    return [
      for (final p in PrayerId.values)
        if (config.prayerOn(p)) ...[
          if (config.before(p) > 0) PlannedReminder(ReminderKind.before, t.of(p).subtract(Duration(minutes: config.before(p))), prayer: p, minutes: config.before(p), route: '/prayer'),
          PlannedReminder(ReminderKind.prayer, t.of(p), prayer: p, refs: config.on(ReminderKind.anchor) ? facts.anchors[p] ?? const [] : const [], route: '/prayer'),
        ],
    ].where((x) => x.at.isAfter(soon)).toList();
  }

  List<PlannedReminder> otherItems(Day d) {
    final out = <PlannedReminder>[];
    final isToday = d == today;
    if (config.on(ReminderKind.anchor)) {
      final t = prayers(d);
      for (final e in facts.anchors.entries) {
        // with a prayer reminder the ayah is named inside it instead
        if (t != null && e.value.isNotEmpty && !config.prayerOn(e.key)) out.add(PlannedReminder(ReminderKind.anchor, t.of(e.key), prayer: e.key, refs: e.value, route: '/prayer'));
      }
    }
    for (final k in timedReminders) {
      if (!config.on(k)) continue;
      final skip = switch (k) {
        ReminderKind.lesson => isToday && facts.goalMetToday,
        ReminderKind.khatma => !facts.khatma || (isToday && facts.khatmaDoneToday),
        ReminderKind.kahf => weekdayOf(d) != DateTime.friday,
        // only today can be known; tomorrow is planned in case the app stays closed
        ReminderKind.streak => facts.streak == 0 || (isToday ? facts.activeToday : d != addDays(today, 1) || !facts.activeToday),
        _ => false,
      };
      if (skip) continue;
      final at = resolve(d, config.when(k));
      if (at == null) continue;
      final due = k == ReminderKind.lesson ? facts.due?.call(d) ?? 0 : 0;
      out.add(PlannedReminder(k, at, count: due, route: switch (k) {
        ReminderKind.lesson => due > 0 ? '/review' : '/learn',
        ReminderKind.morning => '/adhkar/morning',
        ReminderKind.evening => '/adhkar/evening',
        ReminderKind.khatma => '/read',
        ReminderKind.kahf => '/reader/18/1',
        _ => '/home',
      }));
    }
    out
      ..removeWhere((x) => !x.at.isAfter(soon))
      ..sort((a, b) => a.kind.index.compareTo(b.kind.index));
    final kept = <PlannedReminder>[];
    for (final x in out) {
      (quiet(x.at, d) || kept.length >= config.dailyMax ? held : kept).add(x);
    }
    return kept;
  }

  final room = capacity - 1; // the last place asks to open the app
  final others = <PlannedReminder>[], chosen = <PlannedReminder>[];
  final byDay = [for (var i = 0; i < ReminderRules.horizonDays; i++) prayerItems(addDays(today, i))];
  final otherByDay = <List<PlannedReminder>>[];
  List<PlannedReminder> otherOf(int i) {
    while (otherByDay.length <= i) {
      otherByDay.add(otherItems(addDays(today, otherByDay.length)));
    }
    return otherByDay[i];
  }

  final hasPrayers = byDay.any((d) => d.isNotEmpty);
  if (hasPrayers) {
    // at least three days of prayers come first, then whole days of everything
    var i = 0;
    for (; i < byDay.length; i++) {
      final need = byDay[i].length;
      final extra = otherOf(i).length;
      if (chosen.length + others.length + need + extra > room) break;
      chosen.addAll(byDay[i]);
      others.addAll(otherOf(i));
    }
    if (i < 3) {
      chosen.clear();
      others.clear();
      for (i = 0; i < byDay.length && chosen.length + byDay[i].length <= room; i++) {
        chosen.addAll(byDay[i]);
        if (i >= 2) {
          i++;
          break;
        }
      }
      for (var d = 0; d < i; d++) {
        for (final x in otherOf(d)) {
          if (chosen.length + others.length < room) others.add(x);
        }
      }
    }
  } else {
    for (var i = 0; i < ReminderRules.horizonDays; i++) {
      if (others.length + otherOf(i).length > room) break;
      others.addAll(otherOf(i));
    }
  }
  final items = [...chosen, ...others]..sort((a, b) => a.at.compareTo(b.at));
  if (items.isNotEmpty) items.add(PlannedReminder(ReminderKind.renew, items.last.at.add(const Duration(minutes: 10)), route: '/home'));
  held.sort((a, b) => a.at.compareTo(b.at));
  return ReminderPlan(items, held);
}
