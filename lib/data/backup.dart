import 'dart:convert';

import 'package:drift/drift.dart';

import '../domain/config.dart';
import '../domain/gamification.dart';
import '../domain/srs.dart';
import 'db.dart';
import 'settings.dart';

/// 1 to 4 are files from the web app, 5 and 6 this app. 6 adds the understood ayahs.
const backupVersion = 6;

enum BackupProblem { notBayan, newer, damaged }

class BackupError implements Exception {
  const BackupError(this.problem, [this.detail = '']);
  final BackupProblem problem;
  final String detail;
  @override
  String toString() => 'BackupError(${problem.name}) $detail';
}

/// Where the user is never leaves the device, not even in their own copy.
const _private = {'lat', 'lon', 'place', 'placeAr', 'zone', 'devDays', 'onboarded'};
const _progressKv = {'lastUnit', 'lastRead', 'khatma', 'nurBase', 'longestBefore', 'pagesToday', 'ayahsToday', 'openPages', 'introSeen'};

class BackupData {
  final ayahs = <AyahRow>[];
  final reviews = <ReviewRowsCompanion>[];
  final days = <DayRow>[];
  final badges = <BadgeRow>[];
  final tests = <TestRowsCompanion>[];
  final drafts = <DraftRow>[];
  final marks = <MarkRow>[];
  final blooms = <BloomRow>[];
  final understood = <UnderstoodRow>[];
  final prayers = <PrayerRow>[];
  final dhikr = <DhikrRowsCompanion>[];
  final customDhikr = <CustomDhikrRowsCompanion>[];
  final favourites = <DuaFavouriteRow>[];
  final kv = <String, Object?>{};
  final settings = <String, dynamic>{};
}

Future<String> exportBackup(AppDatabase db, Map<String, dynamic> settings, DateTime now) async {
  Future<List<Map<String, dynamic>>> all<T extends Table, D extends DataClass>(TableInfo<T, D> t) async => [for (final r in await db.select(t).get()) r.toJson()];
  final kv = <String, Object?>{
    for (final r in await db.select(db.kvItems).get())
      if (_progressKv.contains(r.key)) r.key: jsonDecode(r.value),
  };
  return const JsonEncoder.withIndent(' ').convert({
    'app': 'bayan', 'version': backupVersion, 'exportedAt': now.toUtc().toIso8601String(),
    'settings': {...settings}..removeWhere((k, _) => _private.contains(k)),
    'kv': kv,
    'ayahs': await all(db.ayahRows), 'reviews': await all(db.reviewRows), 'days': await all(db.dayRows), 'badges': await all(db.badgeRows),
    'tests': await all(db.testRows), 'drafts': await all(db.draftRows), 'marks': await all(db.markRows), 'blooms': await all(db.bloomRows),
    'prayers': await all(db.prayerRows), 'dhikr': await all(db.dhikrRows), 'customDhikr': await all(db.customDhikrRows), 'favourites': await all(db.duaFavouriteRows),
    'understood': await all(db.understoodRows),
  });
}

final _day = RegExp(r'^\d{4}-\d{2}-\d{2}$');

/// Reads and checks a whole file before anything is written. [counts] are the
/// ayahs per surah.
BackupData parseBackup(String source, List<int> counts) {
  final Object? raw;
  try {
    raw = jsonDecode(source);
  } on FormatException {
    throw const BackupError(BackupProblem.notBayan);
  }
  if (raw is! Map<String, dynamic> || raw['app'] != 'bayan') throw const BackupError(BackupProblem.notBayan);
  final legacy = raw['state'];
  final v = legacy is Map ? legacy['version'] : raw['version'];
  if (v is! int || v < 1) throw const BackupError(BackupProblem.damaged, 'version');
  if (v > (legacy is Map ? 4 : backupVersion)) throw const BackupError(BackupProblem.newer);
  final BackupData out;
  try {
    out = legacy is Map<String, dynamic> ? _legacy(legacy, raw['ui'] as Map<String, dynamic>?) : _current(raw);
  } on Object catch (e) {
    throw BackupError(BackupProblem.damaged, '$e');
  }
  void need(bool ok, String what) {
    if (!ok) throw BackupError(BackupProblem.damaged, what);
  }

  bool valid(int s, int a) => s >= 1 && s <= 114 && a >= 1 && a <= counts[s - 1];
  for (final a in out.ayahs) {
    need(valid(a.surah, a.ayah), 'ayah ${a.surah}:${a.ayah}');
    need(_day.hasMatch(a.learnedOn) && _day.hasMatch(a.due) && (a.lastReview == null || _day.hasMatch(a.lastReview!)), 'dates');
    need(a.stage >= 0 && a.lapses >= 0 && LearnSource.values.asNameMap().containsKey(a.source), 'record');
    need(jsonDecode(a.actions) is List, 'actions');
  }
  for (final d in out.days) {
    need(_day.hasMatch(d.day) && d.nur >= 0 && d.lessons >= 0 && d.reviews >= 0 && d.pages >= 0 && d.ayahs >= 0, 'days');
  }
  need(out.understood.every((u) => valid(u.surah, u.ayah) && _day.hasMatch(u.day)), 'understood');
  need(out.marks.every((m) => valid(m.surah, m.ayah)) && out.drafts.every((m) => valid(m.surah, m.ayah) && jsonDecode(m.data) is Map), 'marks');
  return out;
}

BackupData _current(Map<String, dynamic> j) {
  Iterable<Map<String, dynamic>> rows(String k) => (j[k] as List? ?? const []).cast<Map<String, dynamic>>();
  final o = BackupData();
  o.ayahs.addAll(rows('ayahs').map(AyahRow.fromJson));
  o.reviews.addAll(rows('reviews').map((x) => ReviewRow.fromJson(x).toCompanion(true).copyWith(id: const Value.absent())));
  o.days.addAll(rows('days').map((x) => DayRow.fromJson({'ayahs': 0, ...x})));
  o.badges.addAll(rows('badges').map(BadgeRow.fromJson));
  o.tests.addAll(rows('tests').map((x) => TestRow.fromJson(x).toCompanion(true).copyWith(id: const Value.absent())));
  o.drafts.addAll(rows('drafts').map(DraftRow.fromJson));
  o.marks.addAll(rows('marks').map(MarkRow.fromJson));
  o.blooms.addAll(rows('blooms').map(BloomRow.fromJson));
  o.understood.addAll(rows('understood').map(UnderstoodRow.fromJson));
  o.prayers.addAll(rows('prayers').map(PrayerRow.fromJson));
  o.dhikr.addAll(rows('dhikr').map((x) => DhikrRow.fromJson(x).toCompanion(true).copyWith(id: const Value.absent())));
  o.customDhikr.addAll(rows('customDhikr').map((x) => CustomDhikrRow.fromJson(x).toCompanion(true)));
  o.favourites.addAll(rows('favourites').map(DuaFavouriteRow.fromJson));
  for (final e in (j['kv'] as Map<String, dynamic>? ?? const {}).entries) {
    if (_progressKv.contains(e.key)) o.kv[e.key] = e.value;
  }
  for (final e in (j['settings'] as Map<String, dynamic>? ?? const {}).entries) {
    if (!_private.contains(e.key)) o.settings[e.key] = e.value;
  }
  return o;
}

(int, int) _ref(String k) {
  final p = k.split(':');
  return (int.parse(p[0]), int.parse(p[1]));
}

BackupData _legacy(Map<String, dynamic> s, Map<String, dynamic>? ui) {
  final v = s['version'] as int;
  final o = BackupData();
  final set = s['settings'] as Map<String, dynamic>? ?? const {};
  final lessons = <String, int>{}, reviews = <String, int>{};
  for (final e in (s['ayahs'] as Map<String, dynamic>).entries) {
    final (su, ay) = _ref(e.key);
    final r = e.value as Map<String, dynamic>;
    o.ayahs.add(AyahRow(
      surah: su, ayah: ay, learnedOn: r['learnedOn'] as String, stage: r['stage'] as int, due: r['due'] as String, weak: r['weak'] as bool,
      lapses: r['lapses'] as int, lastReview: r['lastReview'] as String?, source: r['source'] as String? ?? 'lesson', prayer: r['prayer'] as String?,
      actions: jsonEncode(r['actions'] ?? const <String>[]), journal: r['journal'] as String? ?? '', lesson: r['lesson'] == null ? null : jsonEncode(r['lesson']),
    ));
    for (final h in (r['history'] as List? ?? const []).cast<Map<String, dynamic>>()) {
      final d = h['day'] as String;
      if (h['kind'] == 'lesson') lessons[d] = (lessons[d] ?? 0) + 1;
      if (h['kind'] == 'review') {
        reviews[d] = (reviews[d] ?? 0) + 1;
        o.reviews.add(ReviewRowsCompanion.insert(surah: su, ayah: ay, day: d, rating: Rating.values.byName(h['rating'] as String? ?? 'good').name));
      }
    }
  }
  final active = (s['activeDays'] as List? ?? const []).cast<String>().toSet();
  var base = s['nur'] as int? ?? 0;
  for (final d in active) {
    final l = lessons[d] ?? 0, r = reviews[d] ?? 0;
    // a day the history no longer covers still counts as practised
    final keep = l + r == 0 && base > 0 ? 1 : 0;
    base -= keep;
    o.days.add(DayRow(day: d, lessons: l + r + keep == 0 ? 1 : l, reviews: r, pages: 0, ayahs: 0, nur: keep, excused: false));
  }
  o.kv['nurBase'] = base;
  o.kv['longestBefore'] = s['longestStreak'] as int? ?? 0;
  if (s['lastUnit'] case final Map<String, dynamic> u when v >= 4) o.kv['lastUnit'] = {'s': u['surah'] as int, 'u': u['unit'] as String};
  for (final e in (s['badges'] as Map<String, dynamic>? ?? const {}).entries) {
    if (BadgeId.values.asNameMap().containsKey(e.key)) o.badges.add(BadgeRow(badge: e.key, day: e.value as String));
  }
  for (final e in {...?(s['tests'] as Map<String, dynamic>?), ...?(s['unitTests'] as Map<String, dynamic>?)}.entries) {
    final t = e.value as Map<String, dynamic>;
    final i = e.key.indexOf(':');
    o.tests.add(TestRowsCompanion.insert(
      surah: int.parse(e.key.substring(0, i)), scope: e.key.substring(i + 1), day: t['date'] as String, correct: t['correct'] as int, total: t['total'] as int, skipped: Value(t['known'] as bool? ?? false),
    ));
  }
  final oldUnits = RegExp(r'^\d+:u\d+$');
  for (final id in (s['bloomSeen'] as List? ?? const []).cast<String>().toSet()) {
    if (v >= 4 || !oldUnits.hasMatch(id)) o.blooms.add(BloomRow(slot: id));
  }
  final reciter = set['reciter'];
  o.settings.addAll({
    if (AudioRules.reciters.any((r) => r.id == reciter)) 'reciter': reciter,
    if (set['speed'] case final num x when AudioRules.speeds.contains(x.toDouble())) 'speed': x.toDouble(),
    if (set['repeatCount'] case final int x when AudioRules.repeatCounts.contains(x)) 'repeats': x,
    if (set['repeatGapFactor'] case final num x when x <= 3) 'gap': x.roundToDouble(),
    if (set['tajweedDefault'] ?? set['tajweed'] case final bool x) 'tajweed': x,
    if (set['tajweedUnderline'] case final bool x) 'underline': x,
    if (set['sounds'] case final bool x) 'sounds': x,
    if (set['soundVolume'] case final num x) 'volume': x.toDouble().clamp(0.0, 1.0),
    if (set['dailyGoal'] case final int x) 'dailyGoal': x.clamp(1, 10),
    if (const ['S', 'M', 'L', 'XL'].indexOf(set['readingSize'] as String? ?? '') case final int i when i >= 0) 'verseSize': i,
    if (ui?['theme'] case final String t when const ['light', 'dark', 'system'].contains(t)) 'theme': t,
    if (ui?['locale'] case final String t when const ['en', 'ar'].contains(t)) 'locale': t,
  });
  return o;
}

Future<void> _clear(AppDatabase db) async {
  for (final t in <TableInfo>[
    db.ayahRows, db.reviewRows, db.dayRows, db.badgeRows, db.testRows, db.draftRows, db.markRows, db.bloomRows, db.prayerRows, db.dhikrRows, db.customDhikrRows, db.duaFavouriteRows, db.understoodRows,
  ]) {
    await db.delete(t).go();
  }
  await (db.delete(db.kvItems)..where((t) => t.key.isIn(_progressKv))).go();
}

/// All or nothing.
Future<void> restoreBackup(AppDatabase db, BackupData b) => db.transaction(() async {
  await _clear(db);
  await db.batch((x) => x
    ..insertAll(db.ayahRows, b.ayahs)
    ..insertAll(db.reviewRows, b.reviews)
    ..insertAll(db.dayRows, b.days)
    ..insertAll(db.badgeRows, b.badges)
    ..insertAll(db.testRows, b.tests)
    ..insertAll(db.draftRows, b.drafts)
    ..insertAll(db.markRows, b.marks)
    ..insertAll(db.bloomRows, b.blooms)
    ..insertAll(db.understoodRows, b.understood)
    ..insertAll(db.prayerRows, b.prayers)
    ..insertAll(db.dhikrRows, b.dhikr)
    ..insertAll(db.customDhikrRows, b.customDhikr)
    ..insertAll(db.duaFavouriteRows, b.favourites));
  for (final e in b.kv.entries) {
    await db.putKv(e.key, jsonEncode(e.value));
  }
});

/// Learning data only. Settings, language and place stay.
Future<void> eraseProgress(AppDatabase db) => db.transaction(() => _clear(db));

Settings mergeSettings(Settings now, BackupData b) => Settings({...now.raw, ...b.settings});
