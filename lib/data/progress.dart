import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/config.dart';
import '../domain/dates.dart';
import '../domain/gamification.dart';
import '../domain/khatma.dart';
import '../domain/orchard.dart';
import '../domain/srs.dart';
import '../domain/streak.dart';
import 'clock.dart';
import 'db.dart';
import 'quran.dart';
import 'settings.dart';

class AyahProgress {
  const AyahProgress({required this.learnedOn, required this.schedule, this.prayer, this.actions = const [], this.journal = ''});
  final Day learnedOn;
  final Schedule schedule;
  final String? prayer;
  final List<String> actions;
  final String journal;
  AyahProgress withSchedule(Schedule s) => AyahProgress(learnedOn: learnedOn, schedule: s, prayer: prayer, actions: actions, journal: journal);
}

class DayActivity {
  const DayActivity({this.lessons = 0, this.reviews = 0, this.pages = 0, this.ayahs = 0, this.nur = 0, this.excused = false});
  final int lessons, reviews, pages, ayahs, nur;
  final bool excused;
  bool get active => lessons + reviews + pages + ayahs + nur > 0;
  int get goalSteps => lessons + reviews + pages;
  DayActivity add({int lessons = 0, int reviews = 0, int pages = 0, int ayahs = 0, int nur = 0}) => DayActivity(
    lessons: this.lessons + lessons, reviews: this.reviews + reviews, pages: this.pages + pages, ayahs: this.ayahs + ayahs, nur: this.nur + nur, excused: excused,
  );
}

class TestAttempt {
  const TestAttempt(this.day, this.correct, this.total, {this.skipped = false});
  final Day day;
  final int correct, total;
  final bool skipped;
}

class Mark {
  const Mark({this.bookmarked = false, this.note = '', required this.updated});
  final bool bookmarked;
  final String note;
  final DateTime updated;
}

class Progress {
  const Progress({
    this.ayahs = const {}, this.days = const {}, this.nurBase = 0, this.badges = const {}, this.tests = const {}, this.drafts = const {},
    this.marks = const {}, this.bloomed = const {}, this.kv = const {}, this.longestBefore = 0, this.understood = const {},
  });
  final Map<AyahRef, AyahProgress> ayahs;
  final Map<Day, DayActivity> days;

  /// Points earned before the per-day log existed (imports).
  final int nurBase;
  final Map<BadgeId, Day> badges;

  /// Latest attempt per `surah:scope`.
  final Map<String, TestAttempt> tests;
  final Map<AyahRef, Map<String, dynamic>> drafts;
  final Map<AyahRef, Mark> marks;
  final Set<String> bloomed;

  /// Ayahs whose check was passed. Apart from what is memorized.
  final Map<AyahRef, Day> understood;

  /// Last read position, last unit, khatma plan and other small documents.
  final Map<String, dynamic> kv;
  final int longestBefore;

  int get nur => days.values.fold(nurBase, (a, d) => a + d.nur);
  bool isLearned(int s, int a) => ayahs.containsKey((surah: s, ayah: a));
  bool isMastered(int s, int a) => ayahs[(surah: s, ayah: a)]?.schedule.isMastered ?? false;
  int learnedIn(int s, [int from = 1, int to = 286]) {
    var n = 0;
    for (final k in ayahs.keys) {
      if (k.surah == s && k.ayah >= from && k.ayah <= to) n++;
    }
    return n;
  }

  bool isUnderstood(int s, int a) => understood.containsKey((surah: s, ayah: a));
  int understoodIn(int s, [int from = 1, int to = 286]) => understood.keys.where((k) => k.surah == s && k.ayah >= from && k.ayah <= to).length;

  /// What the olive [x] on the tree of surah [s] shows.
  SlotState slot(int s, OliveSlot x) => slotState(x, (a) => isLearned(s, a), (a) => isMastered(s, a), (a) => isUnderstood(s, a));

  List<AyahRef> due(Day today) => dueRefs({for (final e in ayahs.entries) e.key: e.value.schedule}, today);
  StreakInfo streak(Day today) => computeStreak(
    [for (final e in days.entries) if (e.value.active) e.key], today,
    excused: {for (final e in days.entries) if (e.value.excused) e.key},
  );

  Progress copyWith({
    Map<AyahRef, AyahProgress>? ayahs, Map<Day, DayActivity>? days, Map<BadgeId, Day>? badges, Map<String, TestAttempt>? tests,
    Map<AyahRef, Map<String, dynamic>>? drafts, Map<AyahRef, Mark>? marks, Set<String>? bloomed, Map<String, dynamic>? kv, Map<AyahRef, Day>? understood,
  }) => Progress(
    ayahs: ayahs ?? this.ayahs, days: days ?? this.days, nurBase: nurBase, badges: badges ?? this.badges, tests: tests ?? this.tests,
    drafts: drafts ?? this.drafts, marks: marks ?? this.marks, bloomed: bloomed ?? this.bloomed, kv: kv ?? this.kv, longestBefore: longestBefore, understood: understood ?? this.understood,
  );
}

/// What a finished lesson or review gave.
class Gain {
  const Gain({required this.nur, required this.levelBefore, required this.levelAfter, required this.streakBefore, required this.streak, required this.newBadges, required this.due, required this.goalSteps, required this.firstTime});
  final int nur, levelBefore, levelAfter, streakBefore, streak, goalSteps;
  final List<BadgeId> newBadges;
  final Day due;
  final bool firstTime;
  bool get leveledUp => levelAfter > levelBefore;
}

const _kvKeys = ['lastUnit', 'lastRead', 'khatma', 'nurBase', 'longestBefore', 'pagesToday', 'ayahsToday', 'openPages', 'introSeen', 'adhkar'];

Future<Progress> loadProgress(AppDatabase db) async {
  final kv = <String, dynamic>{
    for (final r in await db.select(db.kvItems).get())
      if (_kvKeys.contains(r.key)) r.key: jsonDecode(r.value),
  };
  final tests = <String, TestAttempt>{
    for (final r in await (db.select(db.testRows)..orderBy([(t) => .asc(t.id)])).get())
      '${r.surah}:${r.scope}': TestAttempt(r.day, r.correct, r.total, skipped: r.skipped),
  };
  return Progress(
    ayahs: {
      for (final r in await db.select(db.ayahRows).get())
        (surah: r.surah, ayah: r.ayah): AyahProgress(
          learnedOn: r.learnedOn,
          schedule: Schedule(stage: r.stage, due: r.due, weak: r.weak, lapses: r.lapses, lastReview: r.lastReview, source: LearnSource.values.byName(r.source)),
          prayer: r.prayer, actions: (jsonDecode(r.actions) as List).cast<String>(), journal: r.journal,
        ),
    },
    days: {
      for (final r in await db.select(db.dayRows).get())
        r.day: DayActivity(lessons: r.lessons, reviews: r.reviews, pages: r.pages, ayahs: r.ayahs, nur: r.nur, excused: r.excused),
    },
    nurBase: kv['nurBase'] as int? ?? 0,
    longestBefore: kv['longestBefore'] as int? ?? 0,
    badges: {
      for (final r in await db.select(db.badgeRows).get())
        if (BadgeId.values.asNameMap()[r.badge] case final b?) b: r.day,
    },
    tests: tests,
    drafts: {for (final r in await db.select(db.draftRows).get()) (surah: r.surah, ayah: r.ayah): jsonDecode(r.data) as Map<String, dynamic>},
    marks: {for (final r in await db.select(db.markRows).get()) (surah: r.surah, ayah: r.ayah): Mark(bookmarked: r.bookmarked, note: r.note, updated: r.updated)},
    bloomed: {for (final r in await db.select(db.bloomRows).get()) r.slot},
    understood: {for (final r in await db.select(db.understoodRows).get()) (surah: r.surah, ayah: r.ayah): r.day},
    kv: kv,
  );
}

final initialProgressProvider = Provider<Progress>((_) => const Progress());
final progressProvider = NotifierProvider<ProgressStore, Progress>(ProgressStore.new);

class ProgressStore extends Notifier<Progress> {
  @override
  Progress build() => ref.read(initialProgressProvider);

  AppDatabase get _db => ref.read(dbProvider);
  Day get _today => toDay(ref.read(nowProvider)());

  /// Writes finish before anyone can read a half-saved state.
  Future<void> pending = Future.value();
  void _write(Future<void> Function() f) => pending = pending.then((_) => f());

  Future<void> reload() async {
    await pending;
    state = await loadProgress(_db);
  }

  void setKv(String key, Object? value) {
    state = state.copyWith(kv: {...state.kv, key: value});
    _write(() => _db.putKv(key, jsonEncode(value)));
  }

  // ---- learning -------------------------------------------------------

  Gain completeLesson(AyahRef r, {String? prayer, List<String> actions = const [], String journal = '', int fadingLevelsPassed = 4, Map<String, dynamic>? stats}) {
    final old = state.ayahs[r];
    final rec = AyahProgress(
      learnedOn: old?.learnedOn ?? _today, schedule: old?.schedule ?? Schedule.fresh(_today), prayer: prayer, actions: actions, journal: journal,
    );
    final gain = _record({r: rec}, lessons: 1, nur: Nur.lessonComplete + fadingLevelsPassed * Nur.fadingLevelPassed, due: rec.schedule.due, firstTime: old == null);
    state = state.copyWith(drafts: {...state.drafts}..remove(r));
    _write(() async {
      await (_db.delete(_db.draftRows)..where((t) => t.surah.equals(r.surah) & t.ayah.equals(r.ayah))).go();
      if (stats != null) {
        await (_db.update(_db.ayahRows)..where((t) => t.surah.equals(r.surah) & t.ayah.equals(r.ayah))).write(AyahRowsCompanion(lesson: Value(jsonEncode(stats))));
      }
    });
    return gain;
  }

  /// The check of an ayah was passed. The first time gives points and makes the
  /// day active. Nothing about memorizing changes.
  bool markUnderstood(AyahRef r) {
    final today = _today, first = !state.understood.containsKey(r);
    state = state.copyWith(understood: {...state.understood, r: state.understood[r] ?? today});
    if (!first) return false;
    final d = (state.days[today] ?? const DayActivity()).add(nur: Nur.understood);
    state = state.copyWith(days: {...state.days, today: d});
    _write(() => _db.transaction(() async {
      await _db.into(_db.understoodRows).insertOnConflictUpdate(UnderstoodRow(surah: r.surah, ayah: r.ayah, day: today));
      await _putDay(today, d);
    }));
    return true;
  }

  Gain review(AyahRef r, Rating rating) {
    final old = state.ayahs[r]!;
    final s = old.schedule.review(rating, _today);
    final today = _today;
    _write(() => _db.into(_db.reviewRows).insert(ReviewRowsCompanion.insert(surah: r.surah, ayah: r.ayah, day: today, rating: rating.name)));
    return _record({r: old.withSchedule(s)}, reviews: 1, due: s.due, nur: switch (rating) {
      Rating.good => Nur.reviewGood,
      Rating.hesitant => Nur.reviewHesitant,
      Rating.missed => Nur.reviewMissed,
    });
  }

  Gain _record(Map<AyahRef, AyahProgress> changed, {int lessons = 0, int reviews = 0, required int nur, required Day due, bool firstTime = false}) {
    final today = _today;
    final before = state;
    final day = before.days[today] ?? const DayActivity();
    final points = nur + (day.lessons + day.reviews > 0 ? 0 : Nur.firstActivityOfDay);
    final nextDay = day.add(lessons: lessons, reviews: reviews, nur: points);
    state = before.copyWith(ayahs: {...before.ayahs, ...changed}, days: {...before.days, today: nextDay});
    _write(() => _db.transaction(() async {
      for (final e in changed.entries) {
        await _putAyah(e.key, e.value);
      }
      await _putDay(today, nextDay);
    }));
    final badges = _awardBadges();
    return Gain(
      nur: points, levelBefore: levelFor(before.nur).level, levelAfter: levelFor(state.nur).level, streakBefore: before.streak(today).current,
      streak: state.streak(today).current, newBadges: badges, due: due, goalSteps: nextDay.goalSteps, firstTime: firstTime,
    );
  }

  /// Passing marks the scope as known. Gives no points and is not a day of
  /// practice. Ayahs already mastered through lessons are left alone.
  void recordTest(int surah, String scope, int from, int to, {required int correct, required int total, required bool passed, bool skipped = false}) {
    final today = _today;
    final changed = <AyahRef, AyahProgress>{};
    if (passed) {
      for (var a = from; a <= to; a++) {
        final r = (surah: surah, ayah: a);
        final old = state.ayahs[r];
        if (old != null && !old.schedule.weak && old.schedule.stage >= Srs.masteredStage) continue;
        changed[r] = AyahProgress(learnedOn: old?.learnedOn ?? today, schedule: Schedule.tested(today), prayer: old?.prayer, actions: old?.actions ?? const [], journal: old?.journal ?? '');
      }
    }
    state = state.copyWith(ayahs: {...state.ayahs, ...changed}, tests: {...state.tests, '$surah:$scope': TestAttempt(today, correct, total, skipped: skipped)});
    _write(() => _db.transaction(() async {
      await _db.into(_db.testRows).insert(TestRowsCompanion.insert(surah: surah, scope: scope, day: today, correct: correct, total: total, skipped: Value(skipped)));
      for (final e in changed.entries) {
        await _putAyah(e.key, e.value);
      }
    }));
    _awardBadges();
  }

  /// A page of reading counts once per day towards the goal. It never touches
  /// what is memorized.
  bool readPage(int page) {
    final today = _today;
    final log = state.kv['pagesToday'] as Map<String, dynamic>?;
    final seen = log?['day'] == today ? (log!['pages'] as List).cast<int>() : const <int>[];
    if (state.kv['khatma'] case final Map<String, dynamic> k) {
      final plan = Khatma.fromJson(k), after = plan.read(page, today);
      if (!identical(plan, after)) setKv('khatma', after.toJson());
    }
    if (seen.contains(page)) return false;
    setKv('pagesToday', {'day': today, 'pages': [...seen, page]});
    final d = (state.days[today] ?? const DayActivity()).add(pages: 1);
    state = state.copyWith(days: {...state.days, today: d});
    _write(() => _putDay(today, d));
    return true;
  }

  /// An ayah read in the reader counts once per day and makes the day active.
  /// When every ayah of a page has been read, also over several days, the page
  /// counts as read, so the goal and the khatma move on as they do in pages.
  bool readAyah(AyahRef r) {
    final q = ref.read(quranProvider);
    final today = _today, i = q.indexOf(r), page = q.pageOf(r);
    final log = state.kv['ayahsToday'] as Map<String, dynamic>?;
    final seen = log?['day'] == today ? (log!['ayahs'] as List).cast<int>() : const <int>[];
    final open = {...?(state.kv['openPages'] as Map<String, dynamic>?)};
    final got = {...?(open.remove('$page') as List?)?.cast<int>(), i};
    final whole = q.page(page).every((x) => got.contains(q.indexOf(x)));
    if (!whole) open['$page'] = got.toList();
    while (open.length > ReadRules.openPages) {
      open.remove(open.keys.first);
    }
    setKv('openPages', open);
    if (whole) readPage(page);
    if (seen.contains(i)) return false;
    setKv('ayahsToday', {'day': today, 'ayahs': [...seen, i]});
    final d = (state.days[today] ?? const DayActivity()).add(ayahs: 1);
    state = state.copyWith(days: {...state.days, today: d});
    _write(() => _putDay(today, d));
    if (seen.isEmpty) _awardBadges();
    return true;
  }

  void setExcused(Day day, bool on) {
    final d = state.days[day] ?? const DayActivity();
    final n = DayActivity(lessons: d.lessons, reviews: d.reviews, pages: d.pages, ayahs: d.ayahs, nur: d.nur, excused: on);
    state = state.copyWith(days: {...state.days, day: n});
    _write(() => _putDay(day, n));
  }

  void setJournal(AyahRef r, String text) {
    final o = state.ayahs[r];
    if (o == null) return;
    final n = AyahProgress(learnedOn: o.learnedOn, schedule: o.schedule, prayer: o.prayer, actions: o.actions, journal: text);
    state = state.copyWith(ayahs: {...state.ayahs, r: n});
    _write(() => _putAyah(r, n));
  }

  List<BadgeId> _awardBadges() {
    final today = _today;
    final counts = ref.read(quranProvider).counts;
    final per = List.filled(114, 0);
    var tested = false;
    for (final e in state.ayahs.entries) {
      per[e.key.surah - 1]++;
      tested |= e.value.schedule.source == LearnSource.tested;
    }
    final longest = state.streak(today).longest;
    final earned = earnedBadges(learnedPerSurah: per, ayahCounts: counts, longestStreak: longest > state.longestBefore ? longest : state.longestBefore, anyTested: tested);
    final fresh = [for (final b in earned) if (!state.badges.containsKey(b)) b];
    if (fresh.isEmpty) return const [];
    state = state.copyWith(badges: {...state.badges, for (final b in fresh) b: today});
    _write(() async {
      for (final b in fresh) {
        await _db.into(_db.badgeRows).insertOnConflictUpdate(BadgeRow(badge: b.name, day: today));
      }
    });
    return fresh;
  }

  // ---- drafts, marks, garden -------------------------------------------

  void saveDraft(AyahRef r, Map<String, dynamic> data) {
    state = state.copyWith(drafts: {...state.drafts, r: data});
    final at = ref.read(nowProvider)();
    _write(() => _db.into(_db.draftRows).insertOnConflictUpdate(DraftRow(surah: r.surah, ayah: r.ayah, data: jsonEncode(data), updated: at)));
  }

  void setMark(AyahRef r, {bool? bookmarked, String? note}) {
    final o = state.marks[r];
    final m = Mark(bookmarked: bookmarked ?? o?.bookmarked ?? false, note: note ?? o?.note ?? '', updated: ref.read(nowProvider)());
    final empty = !m.bookmarked && m.note.isEmpty;
    state = state.copyWith(marks: {...state.marks, r: m}..removeWhere((k, _) => empty && k == r));
    _write(() => empty
        ? (_db.delete(_db.markRows)..where((t) => t.surah.equals(r.surah) & t.ayah.equals(r.ayah))).go()
        : _db.into(_db.markRows).insertOnConflictUpdate(MarkRow(surah: r.surah, ayah: r.ayah, bookmarked: m.bookmarked, note: m.note, updated: m.updated)));
  }

  void markBloomed(Iterable<String> slots) {
    final fresh = slots.where((s) => !state.bloomed.contains(s)).toList();
    if (fresh.isEmpty) return;
    state = state.copyWith(bloomed: {...state.bloomed, ...fresh});
    _write(() => _db.batch((b) => b.insertAllOnConflictUpdate(_db.bloomRows, [for (final s in fresh) BloomRow(slot: s)])));
  }

  // ---- rows ------------------------------------------------------------

  Future<void> _putAyah(AyahRef r, AyahProgress p) => putAyahRow(_db, r, p);
  Future<void> _putDay(Day d, DayActivity a) => putDayRow(_db, d, a);
}

Future<void> putAyahRow(AppDatabase db, AyahRef r, AyahProgress p) => db.into(db.ayahRows).insert(
  AyahRowsCompanion.insert(
    surah: r.surah, ayah: r.ayah, learnedOn: p.learnedOn, stage: p.schedule.stage, due: p.schedule.due, weak: Value(p.schedule.weak),
    lapses: Value(p.schedule.lapses), lastReview: Value(p.schedule.lastReview), source: p.schedule.source.name, prayer: Value(p.prayer),
    actions: Value(jsonEncode(p.actions)), journal: Value(p.journal),
  ),
  onConflict: DoUpdate.withExcluded(
    (o, e) => AyahRowsCompanion.custom(
      learnedOn: e.learnedOn, stage: e.stage, due: e.due, weak: e.weak, lapses: e.lapses, lastReview: e.lastReview, source: e.source,
      prayer: e.prayer, actions: e.actions, journal: e.journal,
    ),
  ),
);

Future<void> putDayRow(AppDatabase db, Day d, DayActivity a) => db.into(db.dayRows).insertOnConflictUpdate(
  DayRow(day: d, lessons: a.lessons, reviews: a.reviews, pages: a.pages, ayahs: a.ayahs, nur: a.nur, excused: a.excused),
);

final streakProvider = Provider<StreakInfo>((ref) => ref.watch(progressProvider).streak(ref.watch(todayProvider)));
final dueProvider = Provider<List<AyahRef>>((ref) => ref.watch(progressProvider).due(ref.watch(todayProvider)));
