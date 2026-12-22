/// dart run tool/build_data.dart
/// Builds assets/ from the Tanzil file (tool/sources) and cached downloads
/// (tool/cache/raw). Quran text is copied, never edited; everything else is
/// derived by index. Prints a parity check against the old web app's output.
library;

import 'dart:convert';
import 'dart:io';

import 'package:bayan/domain/quran/markup.dart';
import 'package:bayan/domain/quran/text.dart';
import 'package:bayan/domain/tajweed/tajweed.dart';
import 'package:bayan/domain/units.dart';
import 'package:crypto/crypto.dart';

import 'src/align.dart';

String nnn(int n) => n.toString().padLeft(3, '0');
dynamic readJson(String p) => jsonDecode(File(p).readAsStringSync());
void writeJson(String p, Object data) {
  File(p)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(jsonEncode(data));
}

String letters(String s) => String.fromCharCodes([for (final c in s.runes) ?letterKey(c)]);

void main() {
  const src = 'tool/sources', raw = 'tool/cache/raw', legacy = 'tool/cache';
  final tz = <String, String>{};
  final line = RegExp(r'^(\d+)\|(\d+)\|(.+)$');
  final tanzil = File('$src/tanzil-uthmani-marks.txt').readAsStringSync();
  for (final l in tanzil.split('\n')) {
    final m = line.firstMatch(l);
    if (m != null) tz['${m[1]}:${m[2]}'] = m[3]!;
  }
  if (tz.length != 6236) throw StateError('expected 6236 ayahs, got ${tz.length}');
  final basmala = tz['1:1']!;

  final qd = File('$src/quran-data.js').readAsStringSync();
  List<(int, int)> section(String name) {
    final from = qd.indexOf('QuranData.$name =');
    final to = qd.indexOf('];', from);
    return [for (final m in RegExp(r'\[(\d+),\s*(\d+)').allMatches(qd.substring(from, to))) (int.parse(m[1]!), int.parse(m[2]!))];
  }

  final quarters = section('HizbQaurter'), juz = section('Juz'), pages = section('Page'), sajda = section('Sajda');
  if (quarters.length != 241 || juz.length != 31 || pages.length != 605 || sajda.length != 15) {
    throw StateError('metadata: ${quarters.length} ${juz.length} ${pages.length} ${sajda.length}');
  }
  final names = readJson('$src/surah-names.json') as List;
  final counts = [for (final n in names) n['ayah_count'] as int];
  final units = allUnits(counts, quarters);

  final morph = <String, Map<int, (String?, String?)>>{};
  for (final l in File('$raw/quran-morphology.txt').readAsLinesSync()) {
    final p = l.split('\t');
    if (p.length < 4) continue;
    final id = p[0].split(':');
    final feats = p[3].split('|');
    String? feat(String k) => feats.where((f) => f.startsWith(k)).firstOrNull?.substring(k.length);
    final root = feat('ROOT:'), lemma = feat('LEM:');
    final m = morph.putIfAbsent('${id[0]}:${id[1]}', () => {});
    final w = int.parse(id[2]);
    var (r, le) = m[w] ?? (null, null);
    r ??= root;
    if (lemma != null && root != null) {
      le = lemma;
    } else if (lemma != null && le == null && !feats.contains('PREF') && !feats.contains('SUFF')) {
      le = lemma;
    }
    m[w] = (r, le);
  }

  final surahs = <Map<String, dynamic>>[];
  final translation = <List<String>>[];
  final gaps = <String>[];
  var spansTotal = 0, spanDiff = 0, wordDiff = 0, textDiff = 0, inexact = 0;
  for (var s = 1; s <= 114; s++) {
    final name = names[s - 1];
    final oldText = readJson('$legacy/legacy-quran/${nnn(s)}.json')['ayahs'] as List;
    final oldTaj = readJson('$legacy/legacy-tajweed/${nnn(s)}.json') as Map;
    final oldWords = readJson('$legacy/legacy-words/${nnn(s)}.json') as Map;
    final tj = readJson('$raw/tajweed/$s.json')['data']['ayahs'] as List;
    final qf = readJson('$raw/qf-words/$s.json')['verses'] as List;
    final texts = <String>[], spansOut = <List<dynamic>>[], wordsOut = <List<dynamic>>[];
    for (var n = 1; n <= counts[s - 1]; n++) {
      var t = tz['$s:$n']!;
      if (n == 1 && s != 1 && s != 9) {
        var cut = stripBasmala(t, basmala);
        if (cut == null) {
          // 95:1 and 97:1 order the marks differently: cut four words after
          // confirming the letters are the basmala's.
          final head = t.split(' ').take(4).join(' ');
          if (letters(head) == letters(basmala)) cut = t.substring(head.length + 1);
        }
        t = cut ?? (throw StateError('$s:1 has no basmala'));
      }
      texts.add(t);
      if (t.replaceAll(RegExp(' [\u06D6-\u06DC\u06E9]'), '') != oldText[n - 1]['t']) textDiff++;
      final words = splitWords(t);

      var spans = const <TajweedSpan>[];
      try {
        final a = alignSpans(parseTaggedText(tj[n - 1]['text'] as String), t);
        spans = a.spans;
        if (!a.exact) inexact++;
      } on FormatException {
        gaps.add('$s:$n: tajweed markup unusable in the source, shown without colours');
      }
      spansTotal += spans.length;
      spansOut.add([for (final x in spans) x.toJson()]);
      final old = [for (final x in (oldTaj['$n'] as List? ?? [])) TajweedSpan(x['c'], x['f'][0], x['f'][1], x['t'][0], x['t'][1])];
      if (old.length != spans.length || [for (var i = 0; i < old.length; i++) old[i] == spans[i]].contains(false)) spanDiff++;

      final mo = morph['$s:$n'] ?? {};
      final moOk = mo.isNotEmpty && mo.keys.reduce((a, b) => a > b ? a : b) == words.length;
      final gloss = [for (final w in qf.firstWhere((v) => v['verse_number'] == n)['words'] as List) if (w['char_type_name'] == 'word') w['translation']?['text'] as String?];
      final glossOk = gloss.length == words.length;
      if (!moOk || !glossOk) gaps.add('$s:$n: ${moOk ? '' : 'roots '}${glossOk ? '' : 'glosses '}unavailable (word segmentation differs)');
      final w = [for (var i = 0; i < words.length; i++) [moOk ? mo[i + 1]?.$1 : null, moOk ? mo[i + 1]?.$2 : null, glossOk ? gloss[i] : null]];
      wordsOut.add(w);
      if (jsonEncode(w) != jsonEncode(oldWords['$n'])) wordDiff++;
    }
    surahs.add({
      'n': s, 'ar': name['name_ar'], 'tr': name['name_translit'], 'en': name['name_en_translation'],
      'meccan': name['revelation_place'] == 'Meccan',
      'units': [for (final u in units[s - 1]) [u.id, u.from, u.to]],
      'ayahs': texts,
    });
    translation.add([for (final a in oldText) a['en'] as String]);
    writeJson('assets/tajweed/${nnn(s)}.json', spansOut);
    writeJson('assets/words/${nnn(s)}.json', wordsOut);
    for (final r in const ['Husary_128kbps', 'Alafasy_128kbps', 'Minshawy_Murattal_128kbps']) {
      writeJson('assets/segments/$r/${nnn(s)}.json', readJson('$legacy/legacy-segments/$r/${nnn(s)}.json') as Object);
    }
  }
  List<List<int>> pairs(List<(int, int)> x) => [for (final (a, b) in x) [a, b]];
  writeJson('assets/quran/quran.json', {'basmala': basmala, 'surahs': surahs});
  writeJson('assets/quran/en.json', translation);
  writeJson('assets/quran/meta.json', {'pages': pairs(pages), 'juz': pairs(juz), 'quarters': pairs(quarters), 'sajda': pairs(sajda)});
  File('docs/data-gaps.md').writeAsStringSync(
    '# Data gaps (generated by tool/build_data.dart)\n\nTanzil file sha256 `${sha256.convert(utf8.encode(tanzil))}`\n\n${gaps.map((g) => '- $g').join('\n')}\n- $inexact ayahs differ by a letter between the tajweed edition and Tanzil; spans are mapped by aligned letters only.\n',
  );
  stdout.writeln('spans $spansTotal | vs web app: text $textDiff, spans $spanDiff, words $wordDiff ayahs differ | gaps ${gaps.length}');
}
