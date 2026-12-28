import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/published.dart';
import '../domain/quran/similar.dart';
import '../domain/quran/text.dart';
import '../domain/srs.dart';
import '../services/content_pack.dart';
import 'quran.dart';

/// Who wrote and published a text, as told on the Sources page.
class SourceInfo {
  SourceInfo(this._j);
  final Map<String, dynamic> _j;
  String get id => _j['id'] as String;
  String get lang => _j['lang'] as String;
  String? get version => _j['version'] as String?;
  String get licence => _j['licence'] as String;
  String get licenceUrl => _j['licence_url'] as String;
  String get url => _j['url'] as String;
  String _p(String k, bool ar) => (_j[k] as Map)[ar ? 'ar' : 'en'] as String;
  String work(bool ar) => _p('work', ar);
  String publisher(bool ar) => _p('publisher', ar);
  /// What Bayan changed, where it is more than the display.
  String? changes(bool ar) => _j['changes'] == null ? null : _p('changes', ar);
  String? author(bool ar) => _j['author'] == null ? null : _p('author', ar);
}

/// An optional download.
typedef TafsirWork = ({String source, String file, int bytes, String sha256, int ayahs});

class Sources {
  Sources(Map<String, dynamic> j)
    : version = j['version'] as int,
      all = {for (final s in j['sources'] as List) (s as Map)['id'] as String: SourceInfo(s.cast<String, dynamic>())},
      hidden = (j['hidden'] as List).cast<String>().toSet(),
      works = [
        for (final w in (j['works'] as List).cast<Map<String, dynamic>>())
          (source: w['source'] as String, file: w['file'] as String, bytes: w['bytes'] as int, sha256: w['sha256'] as String, ayahs: w['ayahs'] as int),
      ];
  final int version;
  final Map<String, SourceInfo> all;

  /// Texts taken out of sight until their publisher answers, as `source key`.
  final Set<String> hidden;
  final List<TafsirWork> works;

  String? edition(String id) => switch (all[id]) { final s? => '$id@${s.version}', null => null };

  /// A text the app may show: it exists, its source is known and it is not hidden.
  SourceText? text(String source, String key, Object? raw) {
    final info = all[source];
    if (info == null || raw is! String || hidden.contains('$source $key')) return null;
    return SourceText(info, key, raw);
  }
}

/// One published text with its credit. [raw] is exactly what the source stores.
class SourceText {
  SourceText(this.source, this.key, this.raw);
  final SourceInfo source;
  final String key, raw;
  bool get _terms => source.id == 'mukhtasar-ar';
  late final List<TextBlock> blocks = parseText(raw, terms: _terms);
  String get plain => blocks.map((b) => b.text).join('\n');

  /// Start of the checksum of the original, sent with a report.
  late final String sum = '${sha256.convert(utf8.encode(raw))}'.substring(0, 16);
  String get edition => '${source.id}@${source.version}';
}

String _nnn(int n) => n.toString().padLeft(3, '0');

Future<Map<String, dynamic>> _file(Ref ref, String name) async {
  final dir = ref.watch(packFolderProvider);
  if (dir.isNotEmpty) {
    try {
      return jsonDecode(await File('$dir/$name').readAsString()) as Map<String, dynamic>;
    } on Object {
      // a pack without this file: the bundled one is still right
    }
  }
  return jsonDecode(await rootBundle.loadString('assets/published/$name', cache: false)) as Map<String, dynamic>;
}

/// Everything else the app is built from: the Quran text, recitations, cities.
final creditsProvider = FutureProvider<List<SourceInfo>>((_) async => [for (final j in jsonDecode(await rootBundle.loadString('assets/credits.json')) as List) SourceInfo(j as Map<String, dynamic>)]);

final sourcesProvider = FutureProvider<Sources>((ref) async => Sources(await _file(ref, 'sources.json')));

/// Al-Mukhtasar of one surah, by ayah - 1. `en` is the publisher's own English edition.
final meaningsProvider = FutureProvider.family<List<SourceText?>, ({int surah, bool ar})>((ref, k) async {
  final id = 'mukhtasar-${k.ar ? 'ar' : 'en'}';
  final (src, j) = await (ref.watch(sourcesProvider.future), _file(ref, '$id/${_nnn(k.surah)}.json')).wait;
  return [for (final (i, t) in (j['texts'] as List).indexed) src.text(id, '${k.surah}:${i + 1}', t)];
});

/// Arabic meaning of every word, by ayah - 1. Null for an ayah whose words could not be matched.
final wordMeaningsProvider = FutureProvider.family<List<List<String>?>, int>((ref, s) async {
  final (src, j) = await (ref.watch(sourcesProvider.future), _file(ref, 'word-meanings/${_nnn(s)}.json')).wait;
  return [for (final (i, t) in (j['texts'] as List).indexed) t == null || src.hidden.contains('word-meanings $s:${i + 1}') ? null : (t as List).cast<String>()];
});

typedef SurahInfo = ({int order, String place, SourceText? goals, SourceText? names, SourceText? revelation, SourceText? virtues});
final surahInfoProvider = FutureProvider.family<SurahInfo, int>((ref, s) async {
  final (src, j) = await (ref.watch(sourcesProvider.future), _file(ref, 'surah-info/${_nnn(s)}.json')).wait;
  SourceText? t(String k) => src.text('surah-info', '$s/$k', j[k]);
  return (order: j['order'] as int, place: j['place'] as String, goals: t('goals'), names: t('names'), revelation: t('revelation'), virtues: t('virtues'));
});

/// Benefits by page - 1.
final benefitsProvider = FutureProvider<List<List<SourceText>>>((ref) async {
  final (src, j) = await (ref.watch(sourcesProvider.future), _file(ref, 'page-benefits.json')).wait;
  return [for (final (p, l) in (j['texts'] as List).indexed) [for (final (i, t) in (l as List).indexed) ?src.text('page-benefits', '${p + 1}/${i + 1}', t)]];
});

final reasonsProvider = FutureProvider<Map<AyahRef, SourceText>>((ref) async {
  final (src, j) = await (ref.watch(sourcesProvider.future), _file(ref, 'reasons.json')).wait;
  return {
    for (final e in (j['texts'] as Map<String, dynamic>).entries)
      if (src.text('reasons', e.key, e.value) case final t?) (surah: int.parse(e.key.split(':')[0]), ayah: int.parse(e.key.split(':')[1])): t,
  };
});

/// Where a word stands. A null [word] means only the ayah is known.
typedef Place = ({AyahRef r, int? word});

/// Roots and equal words over the whole Quran, with the published counts.
class WordIndex {
  WordIndex(Quran q, Map<String, dynamic> j)
    : roots = (j['roots'] as List).cast<String>(), counts = (j['counts'] as List).cast<int>(), _root = j['root'] as List, _form = (j['form'] as List).cast<int>(), _loose = j['loose'] as Map<String, dynamic> {
    var at = 0;
    for (var i = 0; i < 6236; i++) {
      _start.add(at);
      at += splitWords(q.text(q.refAt(i))).length;
    }
    _start.add(at);
    _q = q;
  }
  late final Quran _q;
  final List<String> roots;
  final List<int> counts;
  final List<Object?> _root;
  final List<int> _form;
  final Map<String, dynamic> _loose;
  final _start = <int>[];
  int get wordCount => _start.last;

  static List<int> _ids(Object? x) => x is List ? x.cast<int>() : (x as int) < 0 ? const [] : [x];
  List<int> rootsAt(AyahRef r, int word) => _ids(_root[_start[_q.indexOf(r)] + word]);
  int? formAt(AyahRef r, int word) => switch (_form[_start[_q.indexOf(r)] + word]) { < 0 => null, final f => f };

  List<Place> _where(bool Function(int i) here, bool Function(Map<String, dynamic> l, int i) there) {
    final out = <Place>[];
    for (var a = 0; a < 6236; a++) {
      final r = _q.refAt(a);
      if (_loose['${r.surah}:${r.ayah}'] case final Map<String, dynamic> l) {
        for (var i = 0; i < (l['roots'] as List).length; i++) {
          if (there(l, i)) out.add((r: r, word: null));
        }
        continue;
      }
      for (var i = _start[a]; i < _start[a + 1]; i++) {
        if (here(i)) out.add((r: r, word: i - _start[a]));
      }
    }
    return out;
  }

  List<Place> placesOfRoot(int id) => _where((i) => _root[i] == id || _root[i] is List && (_root[i]! as List).contains(id), (l, i) => _ids((l['roots'] as List)[i]).contains(id));
  List<Place> placesOfForm(int id) => _where((i) => _form[i] == id, (l, i) => (l['forms'] as List)[i] == id);
}

final wordIndexProvider = FutureProvider<WordIndex>((ref) async => WordIndex(ref.watch(quranProvider), await _file(ref, 'word-roots.json')));

/// Places of a word group, kept while a sheet is open.
final placesProvider = FutureProvider.autoDispose.family<List<Place>, ({bool root, int id})>((ref, k) async {
  final w = await ref.watch(wordIndexProvider.future);
  return k.root ? w.placesOfRoot(k.id) : w.placesOfForm(k.id);
});

/// Similar ayahs of a surah, by ayah - 1. Built from the Quran text by tool/build_similar.dart.
final similarProvider = FutureProvider.family<List<List<Similar>>, int>((ref, s) async {
  final j = jsonDecode(await rootBundle.loadString('assets/similar/${_nnn(s)}.json', cache: false)) as List;
  return [for (final a in j) [for (final x in a as List) Similar.fromJson(x as List)]];
});
