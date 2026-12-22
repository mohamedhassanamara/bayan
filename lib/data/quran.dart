import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/audio/timings.dart';
import '../domain/quran/text.dart';
import '../domain/srs.dart';
import '../domain/tajweed/tajweed.dart';
import '../domain/units.dart';

class Surah {
  Surah(Map<String, dynamic> j)
    : n = j['n'] as int,
      ar = j['ar'] as String,
      tr = j['tr'] as String,
      en = j['en'] as String,
      meccan = j['meccan'] as bool,
      units = [for (final u in j['units'] as List) UnitDef(u[0] as String, u[1] as int, u[2] as int)],
      ayahs = (j['ayahs'] as List).cast<String>();
  final int n;
  final String ar, tr, en;
  final bool meccan;
  final List<UnitDef> units;
  final List<String> ayahs;
  int get count => ayahs.length;
  String text(int ayah) => ayahs[ayah - 1];
  String name(bool arabic) => arabic ? ar : tr;
  UnitDef unitOf(int ayah) => units.firstWhere((u) => u.contains(ayah));

  /// Opens its ayahs directly on the path; longer ones go through units.
  bool get isShort => units.length == 1;
}

/// The bundled Quran: text exactly as published by Tanzil, plus metadata.
class Quran {
  Quran(Map<String, dynamic> q, Map<String, dynamic> meta)
    : basmala = q['basmala'] as String,
      surahs = [for (final s in q['surahs'] as List) Surah(s as Map<String, dynamic>)],
      _pages = _starts(meta['pages'] as List),
      _juz = _starts(meta['juz'] as List),
      quarters = _starts(meta['quarters'] as List),
      sajda = {for (final s in meta['sajda'] as List) (surah: s[0] as int, ayah: s[1] as int)};

  static List<AyahRef> _starts(List l) => [for (final p in l) (surah: p[0] as int, ayah: p[1] as int)];

  final String basmala;
  final List<Surah> surahs;
  final List<AyahRef> _pages, _juz;
  final List<AyahRef> quarters;
  final Set<AyahRef> sajda;
  static const pageCount = 604;

  late final List<int> counts = [for (final s in surahs) s.count];
  late final List<int> _offsets = () {
    var t = 0;
    return [for (final s in surahs) (t += s.count) - s.count];
  }();

  Surah surah(int n) => surahs[n - 1];
  String text(AyahRef r) => surah(r.surah).text(r.ayah);
  bool isValid(int s, int a) => s >= 1 && s <= 114 && a >= 1 && a <= counts[s - 1];

  /// Position 0..6235.
  int indexOf(AyahRef r) => _offsets[r.surah - 1] + r.ayah - 1;
  AyahRef refAt(int index) {
    var lo = 0, hi = 113;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (_offsets[mid] <= index) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return (surah: lo + 1, ayah: index - _offsets[lo] + 1);
  }

  AyahRef? next(AyahRef r) => indexOf(r) >= 6235 ? null : refAt(indexOf(r) + 1);
  AyahRef? previous(AyahRef r) => indexOf(r) <= 0 ? null : refAt(indexOf(r) - 1);

  static int _find(List<AyahRef> starts, AyahRef r) {
    var lo = 0, hi = starts.length - 1;
    while (lo < hi) {
      final mid = (lo + hi + 1) >> 1;
      if (compareRefs(starts[mid], r) <= 0) {
        lo = mid;
      } else {
        hi = mid - 1;
      }
    }
    return lo + 1;
  }

  int pageOf(AyahRef r) => _find(_pages, r).clamp(1, pageCount);
  int juzOf(AyahRef r) => _find(_juz, r).clamp(1, 30);
  AyahRef pageStart(int page) => _pages[page - 1];
  AyahRef juzStart(int juz) => _juz[juz - 1];
  List<AyahRef> page(int p) {
    final from = indexOf(_pages[p - 1]);
    final to = p >= pageCount ? 6236 : indexOf(_pages[p]);
    return [for (var i = from; i < to; i++) refAt(i)];
  }
}

/// Root, lemma and English gloss of one word.
typedef WordInfo = ({String? root, String? lemma, String? gloss});

class RuleText {
  RuleText(Map<String, dynamic> j) : _j = j;
  final Map<String, dynamic> _j;
  String _p(String k, bool ar) => _j['${k}_${ar ? 'ar' : 'en'}'] as String;
  String name(bool ar) => _p('name', ar);
  String counts(bool ar) => _p('counts', ar);
  String mechanism(bool ar) => _p('mechanism', ar);
  String mistake(bool ar) => _p('mistake', ar);
}

class TajweedColor {
  TajweedColor(this._j);
  final Map<String, dynamic> _j;
  static Color _hex(String s) => Color(0xFF000000 | int.parse(s.substring(1), radix: 16));
  Color reading(bool dark) => _hex(_j[dark ? 'reading_dark' : 'reading_light'] as String);
  Color get base => _hex(_j['base'] as String);
  String label(bool ar) => _j[ar ? 'ar' : 'en'] as String;
  String colorName(bool ar) => _j[ar ? 'color_ar' : 'color_en'] as String;
}

class TajweedGuide {
  TajweedGuide(Map<String, dynamic> rules, Map<String, dynamic> colors, Map<String, dynamic> examples)
    : rules = {for (final e in rules.entries) e.key: RuleText(e.value as Map<String, dynamic>)},
      colors = {for (final c in TajweedCategory.values) c: TajweedColor(colors[c.name] as Map<String, dynamic>)},
      examples = {
        for (final e in examples.entries)
          e.key: [for (final x in e.value as List) (surah: x['s'] as int, ayah: x['a'] as int)],
      };
  final Map<String, RuleText> rules;
  final Map<TajweedCategory, TajweedColor> colors;
  final Map<String, List<AyahRef>> examples;
}

Map<String, dynamic> _decode(String s) => jsonDecode(s) as Map<String, dynamic>;
String _nnn(int n) => n.toString().padLeft(3, '0');

Future<(Quran, TajweedGuide)> loadQuran([AssetBundle? b]) async {
  final bundle = b ?? rootBundle;
  final r = await Future.wait([
    for (final f in ['quran/quran', 'quran/meta', 'tajweed/rules', 'tajweed/colors', 'tajweed/examples']) bundle.loadString('assets/$f.json', cache: false),
  ]);
  final q = r[0].length > 100000 && !kDebugMode ? await compute(_decode, r[0]) : _decode(r[0]);
  return (Quran(q, _decode(r[1])), TajweedGuide(_decode(r[2]), _decode(r[3]), _decode(r[4])));
}

/// Overridden in main() after the assets are loaded.
final quranProvider = Provider<Quran>((_) => throw UnimplementedError());
final tajweedGuideProvider = Provider<TajweedGuide>((_) => throw UnimplementedError());

final translationProvider = FutureProvider<List<List<String>>>((ref) async {
  final j = jsonDecode(await rootBundle.loadString('assets/quran/en.json', cache: false)) as List;
  return [for (final s in j) (s as List).cast<String>()];
});

/// Tajweed spans of a surah, by ayah - 1.
final spansProvider = FutureProvider.family<List<List<TajweedSpan>>, int>((ref, s) async {
  final j = jsonDecode(await rootBundle.loadString('assets/tajweed/${_nnn(s)}.json', cache: false)) as List;
  return [for (final a in j) [for (final x in a as List) TajweedSpan.fromJson(x as List)]];
});

final wordInfoProvider = FutureProvider.family<List<List<WordInfo>>, int>((ref, s) async {
  final j = jsonDecode(await rootBundle.loadString('assets/words/${_nnn(s)}.json', cache: false)) as List;
  return [
    for (final a in j)
      [for (final w in a as List) (root: w[0] as String?, lemma: w[1] as String?, gloss: w[2] as String?)],
  ];
});

final timingsProvider = FutureProvider.family<Map<int, WordTimings>, ({String reciter, int surah})>((ref, k) async {
  try {
    final j = _decode(await rootBundle.loadString('assets/segments/${k.reciter}/${_nnn(k.surah)}.json', cache: false));
    return {for (final e in j.entries) int.parse(e.key): WordTimings((e.value as List).cast<int>())};
  } on FlutterError {
    return const {};
  }
});

/// Splitting is cheap but happens on every rebuild of a verse, so keep it.
final _wordCache = <String, AyahWords>{};
AyahWords ayahWords(String text) {
  if (_wordCache.length > 400) _wordCache.clear();
  return _wordCache[text] ??= AyahWords(text);
}
