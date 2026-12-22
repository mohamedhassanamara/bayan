import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' show BooleanExpressionOperators, OrderingTerm;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/dates.dart';
import '../domain/prayer/times.dart';
import 'clock.dart';
import 'db.dart';
import 'progress.dart';
import 'quran.dart';
import 'settings.dart';

/// ---- Prayers marked as prayed

class PrayedStore extends Notifier<Map<Day, Set<PrayerId>>> {
  AppDatabase get _db => ref.read(dbProvider);
  @override
  Map<Day, Set<PrayerId>> build() {
    unawaited(_load());
    return const {};
  }

  Future<void> _load() async {
    final rows = await _db.select(_db.prayerRows).get();
    if (!ref.mounted || rows.isEmpty) return;
    final m = <Day, Set<PrayerId>>{};
    for (final r in rows) {
      if (PrayerId.values.asNameMap()[r.prayer] case final p?) (m[r.day] ??= {}).add(p);
    }
    state = {...m, for (final e in state.entries) e.key: {...?m[e.key], ...e.value}};
  }

  void toggle(Day day, PrayerId p) {
    final now = {...?state[day]};
    final on = now.add(p);
    if (!on) now.remove(p);
    state = {...state, day: now};
    if (on) {
      unawaited(_db.into(_db.prayerRows).insertOnConflictUpdate(PrayerRowsCompanion.insert(day: day, prayer: p.name)));
    } else {
      unawaited((_db.delete(_db.prayerRows)..where((t) => t.day.equals(day) & t.prayer.equals(p.name))).go());
    }
  }
}

final prayedProvider = NotifierProvider<PrayedStore, Map<Day, Set<PrayerId>>>(PrayedStore.new);

/// ---- Duaa and adhkar

const duaCategories = ['morning', 'evening', 'prayer', 'sleep', 'wake', 'home', 'mosque', 'food', 'travel', 'distress', 'choice', 'illness', 'loss', 'weather', 'people', 'forgive', 'hajj'];
const dailyDuaCategories = ['morning', 'evening', 'prayer', 'sleep', 'wake'];

const _books = {
  'bukhari': ('Sahih al-Bukhari', 'صحيح البخاري'), 'muslim': ('Sahih Muslim', 'صحيح مسلم'), 'abudawud': ('Sunan Abi Dawud', 'سنن أبي داود'),
  'tirmidhi': ('Jami at-Tirmidhi', 'جامع الترمذي'), 'nasai': ("Sunan an-Nasa'i", 'سنن النسائي'), 'ibnmajah': ('Sunan Ibn Majah', 'سنن ابن ماجه'),
};
String hadithRef(String book, num number, bool arabic) => '${arabic ? _books[book]!.$2 : _books[book]!.$1} $number';

class Dua {
  Dua(Map<String, dynamic> j)
    : id = j['id'] as String, cats = (j['cats'] as List).cast(), repeat = j['repeat'] as int, _on = j['on'] as String, _onAr = j['on_ar'] as String,
      quran = [for (final x in j['q'] as List? ?? const []) (x[0] as int, x[1] as int)], ar = j['ar'] as String?, translit = j['tr'] as String?, en = j['en'] as String?,
      book = j['book'] as String?, number = j['number'] as num?, _cite = j['cite'] as String?, _citeAr = j['cite_ar'] as String?, from = j['from'] as String?;
  final String id, _on, _onAr;
  final List<String> cats;
  final int repeat;

  /// Surah and ayah; ayah 0 means the whole surah.
  final List<(int, int)> quran;
  final String? ar, translit, en, book, _cite, _citeAr, from;
  final num? number;
  String occasion(bool arabic) {
    final s = arabic ? _onAr : _on;
    return s[0].toUpperCase() + s.substring(1);
  }

  String reference(bool arabic) => book != null ? hadithRef(book!, number!, arabic) : (arabic ? _citeAr : _cite)!;

  List<({int surah, int ayah})> ayahs(Quran q) => [
    for (final (s, a) in quran)
      if (a > 0) (surah: s, ayah: a) else for (var i = 1; i <= q.surah(s).count; i++) (surah: s, ayah: i),
  ];
}

/// A short phrase for the counter, with where it comes from.
class Bead {
  Bead(Map<String, dynamic> j) : id = j['id'] as String, ar = j['ar'] as String, translit = j['tr'] as String, en = j['en'] as String, target = j['target'] as int, book = j['book'] as String, number = j['number'] as num;
  final String id, ar, translit, en, book;
  final int target;
  final num number;
}

class DuaLibrary {
  DuaLibrary(Map<String, dynamic> j) : items = [for (final x in j['items'] as List) Dua(x as Map<String, dynamic>)], beads = [for (final x in j['beads'] as List) Bead(x as Map<String, dynamic>)];
  final List<Dua> items;
  final List<Bead> beads;
  List<Dua> of(String cat) => [for (final d in items) if (d.cats.contains(cat)) d];

  static final _marks = RegExp('[\u064b-\u065f\u0670\u0640\u06d6-\u06ed]');
  static String foldArabic(String s) => s.replaceAll(_marks, '').replaceAll(RegExp('[أإآٱ]'), 'ا').replaceAll('ى', 'ي').replaceAll('ة', 'ه');

  List<Dua> search(String query, Quran q) {
    final a = foldArabic(query.trim()), e = query.trim().toLowerCase();
    if (e.length < 2) return const [];
    return [
      for (final d in items)
        if ([d._on, d.en ?? '', d.translit ?? '', d.reference(false), for (final (s, _) in d.quran) q.surah(s).name(false)].any((t) => t.toLowerCase().contains(e)) ||
            [d._onAr, d.ar ?? '', d.reference(true), for (final (s, _) in d.quran) q.surah(s).name(true)].any((t) => foldArabic(t).contains(a)))
          d,
    ];
  }
}

final duasProvider = FutureProvider<DuaLibrary>((_) async => DuaLibrary(jsonDecode(await rootBundle.loadString('assets/duas/duas.json', cache: false)) as Map<String, dynamic>));

class DuaFavourites extends Notifier<Set<String>> {
  AppDatabase get _db => ref.read(dbProvider);
  @override
  Set<String> build() {
    unawaited(_load());
    return const {};
  }

  Future<void> _load() async {
    final rows = await _db.select(_db.duaFavouriteRows).get();
    if (ref.mounted && rows.isNotEmpty) state = {for (final r in rows) r.duaId, ...state};
  }

  void toggle(String id) {
    if (state.contains(id)) {
      state = {...state}..remove(id);
      unawaited((_db.delete(_db.duaFavouriteRows)..where((t) => t.duaId.equals(id))).go());
    } else {
      state = {...state, id};
      unawaited(_db.into(_db.duaFavouriteRows).insertOnConflictUpdate(DuaFavouriteRowsCompanion.insert(duaId: id)));
    }
  }
}

final duaFavouritesProvider = NotifierProvider<DuaFavourites, Set<String>>(DuaFavourites.new);

/// How far each duaa was repeated today, so a list can be left and resumed.
class AdhkarToday extends Notifier<Map<String, int>> {
  @override
  Map<String, int> build() {
    final today = ref.watch(todayProvider);
    return switch (ref.read(progressProvider).kv['adhkar']) {
      {'day': final Object d, 'n': final Map<String, dynamic> n} when d == today => n.map((k, v) => MapEntry(k, v as int)),
      _ => const {},
    };
  }

  void put(String key, int n) {
    state = {...state, key: n};
    ref.read(progressProvider.notifier).setKv('adhkar', {'day': ref.read(todayProvider), 'n': state});
  }

  void clear(String cat) {
    state = {for (final e in state.entries) if (!e.key.startsWith('$cat/')) e.key: e.value};
    ref.read(progressProvider.notifier).setKv('adhkar', {'day': ref.read(todayProvider), 'n': state});
  }
}

final adhkarTodayProvider = NotifierProvider<AdhkarToday, Map<String, int>>(AdhkarToday.new);

/// ---- Tasbih

class CustomDhikr {
  const CustomDhikr(this.id, this.label);
  final int id;
  final String label;
  String get key => 'own$id';
}

typedef DhikrEntry = ({int id, String dhikr, int count, int target, DateTime at});

class Tasbih {
  const Tasbih({this.dhikr = 'subhan', this.target = 33, this.count = 0, this.own = const [], this.history = const []});
  final String dhikr;

  /// 0 means no target.
  final int target;
  final int count;
  final List<CustomDhikr> own;
  final List<DhikrEntry> history;
  int get inRound => target == 0 || count == 0 ? count : (count - 1) % target + 1;
  int get rounds => target == 0 ? 0 : count ~/ target;
  bool get atTarget => target > 0 && count > 0 && count % target == 0;
  Tasbih copyWith({String? dhikr, int? target, int? count, List<CustomDhikr>? own, List<DhikrEntry>? history}) =>
      Tasbih(dhikr: dhikr ?? this.dhikr, target: target ?? this.target, count: count ?? this.count, own: own ?? this.own, history: history ?? this.history);
}

class TasbihStore extends Notifier<Tasbih> {
  AppDatabase get _db => ref.read(dbProvider);
  Timer? _save;
  @override
  Tasbih build() {
    ref.onDispose(() => _save?.cancel());
    unawaited(_load());
    return const Tasbih();
  }

  Future<void> _load() async {
    final kv = await (_db.select(_db.kvItems)..where((t) => t.key.equals('tasbih'))).getSingleOrNull();
    final own = await _db.select(_db.customDhikrRows).get();
    final rows = await (_db.select(_db.dhikrRows)..orderBy([(t) => OrderingTerm.desc(t.at)])..limit(200)).get();
    if (!ref.mounted) return;
    final j = kv == null ? const <String, dynamic>{} : jsonDecode(kv.value) as Map<String, dynamic>;
    state = Tasbih(
      dhikr: j['dhikr'] as String? ?? state.dhikr, target: j['target'] as int? ?? state.target, count: (j['count'] as int? ?? 0) + state.count,
      own: [for (final r in own) CustomDhikr(r.id, r.label)],
      history: [for (final r in rows) (id: r.id, dhikr: r.dhikr, count: r.count, target: r.target, at: r.at)],
    );
  }

  void _put(Tasbih t) {
    state = t;
    _save ??= Timer(const Duration(milliseconds: 600), flush);
  }

  void flush() {
    _save?.cancel();
    _save = null;
    unawaited(_db.putKv('tasbih', jsonEncode({'dhikr': state.dhikr, 'target': state.target, 'count': state.count})));
  }

  void tap() => _put(state.copyWith(count: state.count + 1));
  void undo() {
    if (state.count > 0) _put(state.copyWith(count: state.count - 1));
  }

  /// Keeps what was counted, then starts at zero.
  Future<void> finish() async {
    final t = state;
    if (t.count == 0) return;
    _put(t.copyWith(count: 0));
    final at = ref.read(nowProvider)();
    final id = await _db.into(_db.dhikrRows).insert(DhikrRowsCompanion.insert(dhikr: t.dhikr, count: t.count, target: t.target, at: at));
    if (ref.mounted) state = state.copyWith(history: [(id: id, dhikr: t.dhikr, count: t.count, target: t.target, at: at), ...state.history]);
  }

  Future<void> choose(String dhikr, int target) async {
    if (dhikr != state.dhikr) await finish();
    _put(state.copyWith(dhikr: dhikr, target: target));
  }

  void setTarget(int n) => _put(state.copyWith(target: n));

  Future<void> addOwn(String label) async {
    final id = await _db.into(_db.customDhikrRows).insert(CustomDhikrRowsCompanion.insert(label: label));
    state = state.copyWith(own: [...state.own, CustomDhikr(id, label)]);
    await choose('own$id', state.target);
  }

  Future<void> removeOwn(CustomDhikr d) async {
    if (state.dhikr == d.key) await choose('subhan', 33);
    state = state.copyWith(own: [for (final x in state.own) if (x.id != d.id) x]);
    await (_db.delete(_db.customDhikrRows)..where((t) => t.id.equals(d.id))).go();
  }
}

final tasbihProvider = NotifierProvider<TasbihStore, Tasbih>(TasbihStore.new);
