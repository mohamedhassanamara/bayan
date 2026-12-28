/// dart run tool/import_sources.dart [--fetch] [--bump]
/// Builds assets/published/ and the optional tafsir files from the raw sources
/// in tool/cache. Texts are copied character by character. Whatever is cut off
/// or cannot be placed with certainty is left out and written down in docs/.
/// The same raw files always give the same result.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:bayan/domain/published.dart';
import 'package:bayan/domain/quran/letters.dart';
import 'package:bayan/domain/quran/text.dart';
import 'package:crypto/crypto.dart';
import 'package:http/http.dart' as http;
import 'package:sqlite3/sqlite3.dart';

import 'src/sources.dart';

const dbPath = 'tool/cache/tafsir/quran.db', out = 'assets/published', site = 'landing/public/content';
String nnn(int n) => n.toString().padLeft(3, '0');
String sha(String s) => '${sha256.convert(utf8.encode(s))}';

void write(String p, String s) => File(p)
  ..parent.createSync(recursive: true)
  ..writeAsStringSync(s);

Future<void> fetch() async {
  if (!File(dbPath).existsSync()) {
    final r = await http.Client().send(http.Request('GET', Uri.parse('https://huggingface.co/datasets/tafsircenter/tafsir-mcp-data/resolve/main/quran.db')));
    if (r.statusCode != 200) throw StateError('quran.db: HTTP ${r.statusCode}');
    File(dbPath).parent.createSync(recursive: true);
    await r.stream.pipe(File(dbPath).openWrite());
  }
  for (final key in ['arabic_mokhtasar', 'arabic_moyassar']) {
    for (var s = 1; s <= 114; s++) {
      final f = File('tool/cache/quranenc/s/${key}_$s.json');
      if (f.existsSync()) continue;
      final r = await http.get(Uri.parse('https://quranenc.com/api/v1/translation/sura/$key/$s'));
      if (r.statusCode != 200) throw StateError('$key $s: HTTP ${r.statusCode}');
      f
        ..parent.createSync(recursive: true)
        ..writeAsBytesSync(r.bodyBytes);
    }
  }
}

Future<void> main(List<String> args) async {
  if (args.contains('--fetch')) await fetch();
  final digest = await sha256.bind(File(dbPath).openRead()).first;
  if ('$digest' != dbSha256) throw StateError('quran.db is not the file its reader expects: $digest');
  final db = sqlite3.open(dbPath, mode: OpenMode.readOnly);
  final quran = [for (final s in (jsonDecode(File('assets/quran/quran.json').readAsStringSync()) as Map)['surahs'] as List) [for (final a in (s as Map)['ayahs'] as List) a as String]];
  final old = File('$out/sources.json');
  final version = (old.existsSync() ? (jsonDecode(old.readAsStringSync()) as Map)['version'] as int : 20) + (args.contains('--bump') ? 1 : 0);
  if (Directory(out).existsSync()) Directory(out).deleteSync(recursive: true);

  final sums = <String, StringBuffer>{};
  void sum(String source, String key, String original) => (sums[source] ??= StringBuffer()).writeln('$key ${sha(original)}');
  final left = <String>[]; // texts left out, for the report

  String? keep(String source, String key, String? raw) {
    if (raw == null || visible(raw).isEmpty) {
      left.add('| $source | $key | empty in the source |');
      return null;
    }
    if (cutOff['$source $key'] case final why?) {
      left.add('| $source | $key | $why |');
      return null;
    }
    sum(source, key, raw);
    return raw;
  }

  // --- one text per ayah
  List<List<String?>> perAyah(String source, String sql) {
    final rows = {for (final r in db.select(sql)) (r.columnAt(0) as int, r.columnAt(1) as int): r.columnAt(2) as String?};
    if (rows.length != 6236) throw StateError('$source has ${rows.length} rows');
    return [for (var s = 0; s < 114; s++) [for (var a = 0; a < quran[s].length; a++) keep(source, '${s + 1}:${a + 1}', rows[(s + 1, a + 1)])]];
  }

  for (final (id, column) in [('mukhtasar-ar', 'Mukhtasarar'), ('mukhtasar-en', 'Mukhtasaren')]) {
    perAyah(id, 'select surahNo, ayahNo, $column from QuranTafseer').indexed.forEach((e) => write('$out/$id/${nnn(e.$1 + 1)}.json', jsonEncode({'source': id, 'texts': e.$2})));
  }

  // --- words
  final stats = db.select('select surahNo s, ayahNo a, wordNo w, wordText t, repeatitionCount n, root r, rootRepeatitionCount c from word_statistics order by 1, 2, 3').toList();
  final meanings = {for (final r in db.select('select surahNo, ayahNo, wordNo, meaning from word_content_meaning')) (r.columnAt(0) as int, r.columnAt(1) as int, r.columnAt(2) as int): r.columnAt(3) as String};
  if (stats.length != meanings.length) throw StateError('word tables differ');
  final byAyah = <(int, int), List<Row>>{};
  for (final r in stats) {
    (byAyah[(r['s'] as int, r['a'] as int)] ??= []).add(r);
  }
  final forms = <String, List<Row>>{};
  String form(Row r) => '${lettersOf(r['t'] as String)} ${r['n']}';
  for (final r in stats) {
    (forms[form(r)] ??= []).add(r);
  }
  // Two different words can share their letters and their count: tell them apart by their vowels.
  String vowels(Row r) => (r['t'] as String).replaceAll(RegExp('[\u06D6-\u06ED\u0640\u200C\u200D]'), '').replaceFirstMapped(RegExp('^(.)\u0651'), (m) => m[1]!);
  final formOf = <Row, String>{};
  for (final e in forms.entries) {
    if (e.value.length == e.value.first['n']) {
      for (final r in e.value) {
        formOf[r] = e.key;
      }
      continue;
    }
    final split = <String, List<Row>>{};
    for (final r in e.value) {
      (split[vowels(r)] ??= []).add(r);
    }
    for (final v in split.entries) {
      if (v.value.length != v.value.first['n']) continue;
      for (final r in v.value) {
        formOf[r] = v.key;
      }
    }
  }
  final rootIds = <String, int>{}, rootCounts = <int>[], rootSize = <int, int>{}, formIds = <String, int>{};
  final rootLists = <String, List<int>>{};
  List<int> rootsOf(Row r) => rootLists.putIfAbsent('${r['r']}', () {
    final names = (r['r'] as String).split('/'), counts = '${r['c']}'.split('،');
    return [
      for (final (i, n) in names.indexed)
        rootIds.putIfAbsent(n, () {
          rootCounts.add(int.parse(counts[i].split(':').last.trim()));
          return rootIds.length;
        }),
    ];
  });
  final flatRoots = <Object>[], flatForms = <int>[], mismatched = <String>[], loose = <String, Object>{};
  var words = 0, noForm = 0;
  for (var s = 1; s <= 114; s++) {
    final texts = <List<String>?>[];
    for (var a = 1; a <= quran[s - 1].length; a++) {
      final mine = coreWords(quran[s - 1][a - 1]), theirs = byAyah[(s, a)]!;
      final fits = mine.length == theirs.length && [for (var i = 0; i < mine.length; i++) lettersOf(mine[i]) == lettersOf(theirs[i]['t'] as String)].every((x) => x);
      for (final r in theirs) {
        for (final id in rootsOf(r)) {
          rootSize[id] = (rootSize[id] ?? 0) + 1;
        }
      }
      sum('word-roots', '$s:$a', [for (final r in theirs) r['r']].join('\n'));
      int formId(Row r) => formOf[r] == null ? -1 : formIds.putIfAbsent(formOf[r]!, () => formIds.length);
      Object rootId(Row r) => rootsOf(r).length == 1 ? rootsOf(r).single : rootsOf(r);
      if (!fits) {
        mismatched.add('| $s:$a | ${mine.length} | ${theirs.length} | ${mine.join(' ')} | ${theirs.map((r) => r['t']).join(' ')} |');
        texts.add(null);
        flatRoots.addAll(List.filled(mine.length, -1));
        flatForms.addAll(List.filled(mine.length, -1));
        loose['$s:$a'] = {'roots': [for (final r in theirs) rootId(r)], 'forms': [for (final r in theirs) formId(r)]};
        continue;
      }
      final m = [for (final r in theirs) meanings[(s, a, r['w'] as int)]!];
      sum('word-meanings', '$s:$a', m.join('\n'));
      texts.add(m);
      for (final r in theirs) {
        flatRoots.add(rootId(r));
        final f = formId(r);
        flatForms.add(f);
        words++;
        if (f < 0) noForm++;
      }
    }
    write('$out/word-meanings/${nnn(s)}.json', jsonEncode({'source': 'word-meanings', 'texts': texts}));
  }
  for (final (i, n) in rootCounts.indexed) {
    if (rootSize[i] != n) throw StateError('root ${rootIds.keys.elementAt(i)}: published $n, found ${rootSize[i]}');
  }
  write('$out/word-roots.json', jsonEncode({'source': 'word-roots', 'roots': rootIds.keys.toList(), 'counts': rootCounts, 'root': flatRoots, 'form': flatForms, 'loose': loose}));

  // --- surahs, pages, reasons
  final seq = {for (final r in db.select('select surahNo, revelationSeq, makkiMadani from surah_stats')) r.columnAt(0) as int: (r.columnAt(1) as int, r.columnAt(2) as String)};
  for (final r in db.select('select surahNo s, surahGoals, surahNameInfo, surahNujoolInfo, surahFadael from surah_content order by 1')) {
    final s = r['s'] as int;
    sum('surah-info', '$s/order', '${seq[s]!.$1} ${seq[s]!.$2}');
    write('$out/surah-info/${nnn(s)}.json', jsonEncode({
      'source': 'surah-info', 'order': seq[s]!.$1, 'place': seq[s]!.$2,
      for (final (k, c) in [('goals', 'surahGoals'), ('names', 'surahNameInfo'), ('revelation', 'surahNujoolInfo'), ('virtues', 'surahFadael')]) k: keep('surah-info', '$s/$k', r[c] as String?),
    }));
  }
  final pages = [for (var p = 0; p < 604; p++) <String>[]];
  for (final r in db.select('select page, content from mokhtasar_fawaed order by rowid')) {
    final p = r['page'] as int, t = r['content'] as String;
    pages[p - 1].add(keep('page-benefits', '$p/${pages[p - 1].length + 1}', t)!);
  }
  write('$out/page-benefits.json', jsonEncode({'source': 'page-benefits', 'texts': pages}));
  final reasons = <String, String>{};
  for (final r in db.select('select surahNo s, ayahNo a, nozoolInfo t from ayah_content_nozool order by 1, 2')) {
    final k = '${r['s']}:${r['a']}';
    if (reasons.containsKey(k)) throw StateError('two reasons for $k');
    if (keep('reasons', k, r['t'] as String?) case final t?) reasons[k] = t;
  }
  write('$out/reasons.json', jsonEncode({'source': 'reasons', 'texts': reasons}));

  // --- longer tafsirs: one file per work, one gzip part per surah, so a single surah can be read alone
  Directory(site).createSync(recursive: true);
  for (final f in Directory(site).listSync()) {
    if (f.path.split('/').last.startsWith('tafsir-')) f.deleteSync();
  }
  final works = <Map<String, Object>>[];
  Map<(int, int), String> enc(String key) => {
    for (var s = 1; s <= 114; s++)
      for (final r in (jsonDecode(File('tool/cache/quranenc/s/${key}_$s.json').readAsStringSync()) as Map)['result'] as List) (int.parse('${(r as Map)['sura']}'), int.parse('${r['aya']}')): r['translation'] as String,
  };
  final moyassar = enc('arabic_moyassar');
  for (final (id, table) in [('tafsir-moyassar', ''), ('tafsir-saadi', 'tafsir_saadi'), ('tafsir-katheer', 'tafsir_katheer'), ('tafsir-baghawy', 'tafsir_baghawy'), ('tafsir-tabary', 'tafsir_tabary')]) {
    final texts = table.isEmpty ? [for (var s = 0; s < 114; s++) [for (var a = 0; a < quran[s].length; a++) keep(id, '${s + 1}:${a + 1}', moyassar[(s + 1, a + 1)])]] : perAyah(id, 'select sura, aya, tafsir from $table');
    final parts = [for (final t in texts) GZipCodec(level: 9).encode(utf8.encode(jsonEncode(t)))];
    var at = 0;
    final index = [for (final p in parts) [(at += p.length) - p.length, p.length]];
    final bytes = [...utf8.encode('${jsonEncode({'source': id, 'parts': index})}\n'), for (final p in parts) ...p];
    final hash = '${sha256.convert(bytes)}', file = '$id-${hash.substring(0, 8)}.bin';
    File('$site/$file').writeAsBytesSync(bytes);
    works.add({'source': id, 'file': file, 'bytes': bytes.length, 'sha256': hash, 'ayahs': texts.expand((x) => x).nonNulls.length});
  }
  write('$out/sources.json', const JsonEncoder.withIndent(' ').convert({'schema_version': 2, 'version': version, 'sources': sourceRecords, 'works': works, 'hidden': jsonDecode(File('tool/published/hidden.json').readAsStringSync())}));
  for (final e in sums.entries) {
    write('tool/published/checksums/${e.key}.txt', '${e.value}');
  }

  // --- reports
  write('docs/word-alignment.md', '''
# Words of the published data and of our Quran text

Written by `tool/import_sources.dart`. The Tafsir Center tables hold ${stats.length} words; the Tanzil text has ${quran.expand((s) => s).fold(0, (n, t) => n + coreWords(t).length)}. Both are compared word by word by their letters. An ayah gets word meanings only when every word fits.

- Ayahs that fit: ${6236 - mismatched.length} of 6236
- Ayahs without word meanings: ${mismatched.length}

| Ayah | Words here | Words there | Our words | Their words |
|---|---|---|---|---|
${mismatched.join('\n')}

## "Appears N times"
- **Roots:** ${rootIds.length} roots. The published count of every root equals the number of places found in the data, so the app can open all of them. A word made of two parts has two roots, as published. The ayahs above are listed as places without marking a word.
- **Same word:** the published count of the exact form is shown for ${words - noForm} of $words words. For the other $noForm the places could not be reproduced from the text, so only the count of the root is shown.
''');
  _inspection(db, left);
  _differences(db, enc('arabic_mokhtasar'));
  print('version $version, ${Directory(out).listSync(recursive: true).whereType<File>().fold(0, (n, f) => n + f.lengthSync()) ~/ 1024} KB bundled');
  for (final w in works) {
    print('${w['file']} ${(w['bytes'] as int) ~/ 1024} KB, ${w['ayahs']} ayahs');
  }
  print('left out: ${left.length}, ayahs without word meanings: ${mismatched.length}, words without a form count: $noForm of $words');
}

String _cell(Object? v) {
  final s = '$v'.replaceAll('\r', '').replaceAll('\n', ' ⏎ ').replaceAll('|', '\\|');
  return s.length > 140 ? '${s.substring(0, 140)}… (${s.length})' : s;
}

void _inspection(Database db, List<String> left) {
  final b = StringBuffer('''
# What the Tafsir Center database really contains

Written by `tool/import_sources.dart` from `quran.db` (SHA-256 `$dbSha256`, the value in the data_loader.py of `tafsir-mcp`). Long cells are shortened here only, with their full length in brackets.

$inspectionNotes

## Texts left out
| Source | Place | Why |
|---|---|---|
${left.join('\n')}

## Tables
| Table | Rows | Column | Empty | Shortest | Longest | Line breaks | HTML | Footnotes ¬…¥ | `*` | `_` | Latin text |
|---|---|---|---|---|---|---|---|---|---|---|---|
''');
  final samples = StringBuffer();
  for (final (table, s, a, cols) in inspected) {
    final n = db.select('select count(*) from $table').first.columnAt(0);
    for (final c in cols) {
      final v = [for (final r in db.select('select $c from $table')) '${r.columnAt(0) ?? ''}'];
      int has(Pattern p) => v.where((t) => t.contains(p)).length;
      final len = [for (final t in v) t.length];
      b.writeln('| $table | $n | $c | ${v.where((t) => t.trim().isEmpty).length} | ${len.reduce(min)} | ${len.reduce(max)} | ${has('\n')} | ${has(RegExp('</?[a-z]+|&[a-z]+;'))} | ${has('¬')} | ${has('*')} | ${has('_')} | ${has(RegExp('[A-Za-z]{3}'))} |');
    }
    // the same short and long surahs in every table; pages for the page table
    final wanted = a == null ? [1, 2, 3, 7, 9, 12, 18, 19, 26, 36, 55, 67, 73, 93, 103, 108, 110, 112, 113, 114] : const <int>[];
    final rows = a == null
        ? [for (final x in wanted) ...db.select('select $s, ${cols.join(', ')} from $table where $s = ? limit 1', [x])]
        : [for (final x in [1, 2, 3, 4, 9, 18, 24, 58, 73, 112]) ...db.select('select $s, $a, ${cols.join(', ')} from $table where $s = ? order by $a desc limit 2', [x])];
    final more = rows.length < 20 ? db.select('select $s, ${a == null ? '' : '$a, '}${cols.join(', ')} from $table order by rowid desc limit ${20 - rows.length}') : const <Row>[];
    samples.writeln('\n### $table\n| $s | ${a == null ? '' : '$a | '}${cols.join(' | ')} |\n|${'---|' * (cols.length + (a == null ? 1 : 2))}');
    for (final r in [...rows, ...more]) {
      samples.writeln('| ${r.values.map(_cell).join(' | ')} |');
    }
  }
  write('docs/source-inspection.md', '$b\n## Samples\n$samples');
}

void _differences(Database db, Map<(int, int), String> enc) {
  var raw = 0, seen = 0, same = 0;
  final rows = StringBuffer();
  for (final r in db.select('select surahNo s, ayahNo a, Mukhtasarar t from QuranTafseer order by 1, 2')) {
    final x = r['t'] as String, y = enc[(r['s'] as int, r['a'] as int)]!;
    if (x == y) raw++;
    if (visible(x, terms: true) == visible(y, terms: true)) {
      seen++;
      continue;
    }
    final words = plainWords(x.replaceAll('_', '')) == plainWords(y.replaceAll('_', ''));
    if (words) same++;
    String c(String s) => s.replaceAll('\r', '').replaceAll('\n', ' ⏎ ').replaceAll('|', '\\|');
    rows.writeln('| ${r['s']}:${r['a']} | ${words ? 'vowels or punctuation' : 'wording'} | ${c(x)} | ${c(y)} |');
  }
  write('docs/source-differences.md', '''
# Al-Mukhtasar in the two sources

Written by `tool/import_sources.dart`: the Tafsir Center database against QuranEnc.com (`arabic_mokhtasar`, version 1.0.0), ayah by ayah. Nothing was merged or repaired.

## Arabic
- Byte for byte the same: $raw of 6236
- The same for the reader (the database also marks words of the ayah with `_`): $seen
- Different vowels or punctuation: $same
- Different wording: ${6236 - seen - same}

## English
QuranEnc.com has no English edition of Al-Mukhtasar and no English page benefits (its list, its sitemap and the likely keys were checked on 28 Dec 2026). There is nothing to compare, and the page benefits stay Arabic only.

## Edition used
**The Tafsir Center database, for both languages.** It comes from the publisher of the work, marks the words of the ayah, is the only one with the English text, and has a clear licence (CC BY 4.0). QuranEnc.com is used for Al-Muyassar only.

## Every difference
| Ayah | Kind | Database (used) | QuranEnc.com 1.0.0 |
|---|---|---|---|
$rows''');
}
