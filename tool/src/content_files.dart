import 'dart:convert';
import 'dart:io';

import 'package:bayan/domain/config.dart';
import 'package:bayan/domain/quran/text.dart';
import 'package:bayan/domain/units.dart';

/// Letters only, for finding copied verse text however it was marked up.
String bareLetters(String s) => s.replaceAll(RegExp('[^\u0621-\u063A\u0641-\u064A\u0671]'), '').replaceAll(RegExp('[أإآٱ]'), 'ا').replaceAll('ى', 'ي').replaceAll('ة', 'ه');

final placeholder = RegExp(r'\{\{ayah:(\d+):(\d+):(\d+)-(\d+)\}\}');

/// Everything the checks need to know about the Quran, read once.
class QuranFacts {
  QuranFacts(String root) {
    for (final s in (jsonDecode(File('$root/assets/quran/quran.json').readAsStringSync()) as Map)['surahs'] as List) {
      final n = s['n'] as int;
      final list = (s['ayahs'] as List).cast<String>();
      counts[n] = list.length;
      names[n] = (s['tr'] as String, s['ar'] as String);
      units[n] = [for (final u in s['units'] as List) UnitDef(u[0] as String, u[1] as int, u[2] as int)];
      for (var a = 1; a <= list.length; a++) {
        final w = coreWords(list[a - 1]);
        words['$n:$a'] = w;
        final t = [for (final x in w) _spelling(x)];
        for (var i = 0; i + run <= t.length; i++) {
          _runs.add(t.sublist(i, i + run).join('|'));
          if (i + run < t.length) _runs.add(t.sublist(i, i + run + 1).join('|'));
        }
      }
      final info = jsonDecode(File('$root/assets/words/${'$n'.padLeft(3, '0')}.json').readAsStringSync()) as List;
      for (var a = 1; a <= info.length; a++) {
        roots['$n:$a'] = [for (final x in info[a - 1] as List? ?? const []) x is List ? x[0] as String? : null];
      }
    }
  }
  static const run = 5;
  final counts = <int, int>{};
  final names = <int, (String, String)>{};
  final units = <int, List<UnitDef>>{};
  final words = <String, List<String>>{};
  final roots = <String, List<String?>>{};
  final _runs = <String>{};

  /// The first five or more consecutive Quran words written out in [text]
  /// instead of quoted with a placeholder.
  String? verseRun(String text) {
    for (final sentence in text.replaceAll(placeholder, '.').split(RegExp('[.؟!:]'))) {
      final raw = sentence.split(RegExp(r'\s+')).where((x) => x.isNotEmpty).toList();
      final t = [for (final x in raw) _spelling(x)];
      for (var i = 0; i + run <= t.length; i++) {
        // Everyday phrases such as "the heavens and the earth" fill two of the words.
        final n = t.sublist(i, i + run).any(_stock.contains) ? run + 1 : run;
        if (i + n > t.length) continue;
        final w = t.sublist(i, i + n);
        if (w.every((x) => x.isNotEmpty) && _runs.contains(w.join('|'))) return raw.sublist(i, i + n).join(' ');
      }
    }
    return null;
  }

  /// The Arabic meaning opens with the word it explains. True when that word is elsewhere in the verse.
  bool glossOnWrongWord(String key, int w, String ar) {
    final head = _stem(ar.split(':').first), all = words[key]!;
    return ar.contains(':') && head != _stem(all[w]) && all.any((x) => _stem(x) == head);
  }

  /// Every quote points at words that exist.
  String? badQuote(String text) {
    for (final m in placeholder.allMatches(text)) {
      final w = words['${m[1]}:${m[2]}'];
      final a = int.parse(m[3]!), b = int.parse(m[4]!);
      if (w == null || a > b || b >= w.length) return m[0];
      // One word off can turn a "no" into a "yes".
      if (a > 0 && _negations.contains(bareLetters(w[a - 1]))) return '${m[0]} starts after "${w[a - 1]}"';
      if (_negations.contains(bareLetters(w[b]))) return '${m[0]} ends on "${w[b]}"';
    }
    return text.replaceAll(placeholder, '').contains(RegExp('[{}]')) ? 'malformed { }' : null;
  }
}

final _stock = {for (final w in ['السماوات', 'القيامة', 'والمؤمنات']) _spelling(w)};

/// Letters only, without alef: the Quran text often leaves out the long alef that ordinary spelling writes.
String _spelling(String s) => bareLetters(s).replaceAll('ا', '');

/// Bare letters without the long vowels, which the two spellings write differently.
String _stem(String s) => bareLetters(s).replaceAll(RegExp('[اوىيءؤئٱ]'), '');

const _negations = {'لا', 'ولا', 'فلا', 'الا', 'ما', 'وما', 'فما', 'لم', 'ولم', 'لن', 'ولن', 'فلن', 'ليس', 'وليس', 'غير'};

const cardFields = ['theme', 'note', 'reflection', 'action', 'prayer', 'similar'];
const schemaVersion = 1;
final _verseKeys = RegExp(r'^(text_uthmani|verse_text|ayah_text|arabic|verse)$', caseSensitive: false);

/// Checks the shape of one content file. Empty means it may ship.
List<String> checkContentFile(QuranFacts q, String path, String source) {
  final out = <String>[];
  final short = RegExp(r'^(\d{3})\.json$').firstMatch(path), long = RegExp(r'^(\d{3})/(rub_\d{2})\.json$').firstMatch(path);
  if (short == null && long == null) return ['file name must be NNN.json or NNN/rub_NN.json'];
  final surah = int.parse((short ?? long)![1]!);
  final count = q.counts[surah];
  if (count == null) return ['no such surah $surah'];
  if ((short != null) != (surah >= UnitRules.cutoffSurah)) return ['surah $surah uses the wrong layout'];
  final unitId = long?[2] ?? '$surah';
  final unit = q.units[surah]!.where((u) => u.id == unitId).firstOrNull;
  if (unit == null) return ['surah $surah has no unit $unitId'];
  final Object? j;
  try {
    j = jsonDecode(source);
  } on FormatException catch (e) {
    return ['not valid JSON (${e.message})'];
  }
  if (j is! Map<String, dynamic>) return ['not an object'];
  if (j['schema_version'] != schemaVersion) out.add('unsupported schema_version ${j['schema_version']}');
  if (j['surah'] != surah) out.add('surah is ${j['surah']}, the file belongs to $surah');
  if (j['unit'] != unitId) out.add('unit is ${j['unit']}, the file belongs to $unitId');
  void walk(Object? x, String at) {
    if (x is String) {
      if (q.verseRun(x) case final r?) out.add('$at: verse text outside a placeholder ("$r")');
      if (q.badQuote(x) case final b?) out.add('$at: bad quote $b');
    } else if (x is List) {
      for (var i = 0; i < x.length; i++) {
        walk(x[i], '$at[$i]');
      }
    } else if (x is Map) {
      for (final e in x.entries) {
        if (_verseKeys.hasMatch('${e.key}')) out.add('$at.${e.key}: looks like a verse text field');
        walk(e.value, '$at.${e.key}');
      }
    }
  }

  final ayahs = j['ayahs'];
  if (ayahs is! Map<String, dynamic>) return [...out, 'ayahs must be an object'];
  walk(ayahs, 'ayahs');
  for (final e in ayahs.entries) {
    final a = int.tryParse(e.key), c = e.value;
    if (a == null || a < 1 || a > count) {
      out.add('ayah ${e.key} is outside surah $surah (1-$count)');
      continue;
    }
    if (!unit.contains(a)) out.add('ayah $a is outside unit $unitId (${unit.from}-${unit.to})');
    if (c is! Map<String, dynamic>) {
      out.add('ayah $a: not an object');
      continue;
    }
    for (final k in c.keys) {
      if (!cardFields.contains(k) && k != 'vocab' && k != 'sources') out.add('ayah $a: unknown field $k');
    }
    bool both(Object? f) => f is Map && f['en'] is String && f['ar'] is String && (f['en'] as String).trim().isNotEmpty && (f['ar'] as String).trim().isNotEmpty;
    var filled = false;
    for (final f in cardFields) {
      if (!c.containsKey(f)) continue;
      filled = true;
      if (!both(c[f])) out.add('ayah $a: $f needs both languages');
    }
    if (!filled) out.add('ayah $a: empty card');
    final sources = c['sources'];
    if (sources is! List || sources.length < 2) {
      out.add('ayah $a: needs at least two sources');
    } else if (!sources.every((s) => s is Map && both(s['name']) && s['ref'] is String && (s['ref'] as String).isNotEmpty)) {
      out.add('ayah $a: a source needs a name in both languages and a reference');
    }
    final words = q.words['$surah:$a']!, roots = q.roots['$surah:$a'] ?? const [];
    final vocab = c['vocab'];
    for (final v in vocab is List ? vocab : const <Object?>[]) {
      final w = v is Map ? v['w'] : null;
      if (w is! int || w < 0 || w >= words.length) {
        out.add('ayah $a: word index $w is outside the verse (0-${words.length - 1})');
        continue;
      }
      if (!both(v)) out.add('ayah $a word $w: meaning needs both languages');
      if (q.glossOnWrongWord('$surah:$a', w, '${(v as Map)['ar']}')) out.add('ayah $a word $w: the meaning belongs to another word');
      if (v['root'] case final Object r) {
        final corpus = w < roots.length ? roots[w] : null;
        if (corpus == null || r is! String || bareLetters(r) != bareLetters(corpus)) out.add('ayah $a word $w: root $r differs from the corpus root $corpus');
      }
    }
  }
  return out;
}

/// Checks every shipped file.
Map<String, List<String>> checkContentFolder(QuranFacts q, String folder) => {
  for (final f in Directory(folder).listSync(recursive: true).whereType<File>())
    if (f.path.endsWith('.json') && !f.path.endsWith('/000.json') && !f.path.endsWith('/version.json')) f.path.substring(folder.length + 1): checkContentFile(q, f.path.substring(folder.length + 1), f.readAsStringSync()),
};
