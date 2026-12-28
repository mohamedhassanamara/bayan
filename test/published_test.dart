import 'dart:convert';
import 'dart:io';

import 'package:bayan/domain/published.dart';
import 'package:bayan/domain/quran/text.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

const dir = 'assets/published';
String nnn(int n) => n.toString().padLeft(3, '0');
Map<String, dynamic> load(String f) => jsonDecode(File('$dir/$f').readAsStringSync()) as Map<String, dynamic>;
String sha(String s) => '${sha256.convert(utf8.encode(s))}';

void main() {
  final about = load('sources.json');
  final sources = {for (final s in about['sources'] as List) (s as Map)['id'] as String: s};
  final surahs = [for (final s in (jsonDecode(File('assets/quran/quran.json').readAsStringSync()) as Map)['surahs'] as List) ((s as Map)['ayahs'] as List).cast<String>()];

  Map<String, String> sums(String id) => {
    for (final l in const LineSplitter().convert(File('tool/published/checksums/$id.txt').readAsStringSync())) l.split(' ')[0]: l.split(' ')[1],
  };

  /// Every published text the app holds, `key -> original`.
  Map<String, String> texts(String id) {
    final out = <String, String>{};
    void perSurah(String Function(Object? t) read) {
      for (var s = 1; s <= 114; s++) {
        final j = load('$id/${nnn(s)}.json');
        expect(j['source'], id);
        expect(j['texts'], hasLength(surahs[s - 1].length));
        for (final (i, t) in (j['texts'] as List).indexed) {
          if (t != null) out['$s:${i + 1}'] = read(t);
        }
      }
    }

    switch (id) {
      case 'mukhtasar-ar' || 'mukhtasar-en':
        perSurah((t) => t! as String);
      case 'word-meanings':
        perSurah((t) => (t! as List).join('\n'));
      case 'surah-info':
        for (var s = 1; s <= 114; s++) {
          final j = load('surah-info/${nnn(s)}.json');
          out['$s/order'] = '${j['order']} ${j['place']}';
          for (final k in ['goals', 'names', 'revelation', 'virtues']) {
            if (j[k] != null) out['$s/$k'] = j[k] as String;
          }
        }
      case 'page-benefits':
        for (final (p, l) in (load('page-benefits.json')['texts'] as List).indexed) {
          for (final (i, t) in (l as List).indexed) {
            out['${p + 1}/${i + 1}'] = t as String;
          }
        }
      case 'reasons':
        out.addAll((load('reasons.json')['texts'] as Map).cast<String, String>());
      default:
        final w = (about['works'] as List).cast<Map<String, dynamic>>().singleWhere((w) => w['source'] == id);
        final bytes = File('landing/public/content/${w['file']}').readAsBytesSync();
        expect((bytes.length, '${sha256.convert(bytes)}'), (w['bytes'], w['sha256']));
        final nl = bytes.indexOf(10), head = jsonDecode(utf8.decode(bytes.sublist(0, nl))) as Map<String, dynamic>;
        expect(head['source'], id);
        for (final (s, p) in (head['parts'] as List).indexed) {
          final [from as int, n as int] = p as List;
          final part = jsonDecode(utf8.decode(gzip.decode(bytes.sublist(nl + 1 + from, nl + 1 + from + n)))) as List;
          expect(part, hasLength(surahs[s].length));
          for (final (i, t) in part.indexed) {
            if (t != null) out['${s + 1}:${i + 1}'] = t as String;
          }
        }
        expect(out, hasLength(w['ayahs'] as int));
    }
    return out;
  }

  test('every work names its publisher, version, licence and address', () {
    expect(about['schema_version'], 2);
    for (final s in sources.values) {
      for (final k in ['work', 'publisher']) {
        expect((s[k] as Map)['en'], isNotEmpty);
        expect((s[k] as Map)['ar'], isNotEmpty);
      }
      expect(s['version'], matches(RegExp(r'^[A-Za-z0-9.-]{1,19}$')));
      expect(s['licence'], isNotEmpty);
      expect(Uri.parse(s['licence_url'] as String).isScheme('https') && Uri.parse(s['url'] as String).isScheme('https'), isTrue);
    }
  });

  for (final id in ['mukhtasar-ar', 'mukhtasar-en', 'word-meanings', 'surah-info', 'page-benefits', 'reasons', 'tafsir-moyassar', 'tafsir-saadi', 'tafsir-katheer', 'tafsir-baghawy', 'tafsir-tabary']) {
    test('$id: unchanged, and shown as it was published', () {
      final all = texts(id);
      final want = sums(id);
      expect(all.keys.toSet(), want.keys.toSet());
      final terms = id == 'mukhtasar-ar';
      for (final e in all.entries) {
        if (sha(e.value) != want[e.key]) fail('$id ${e.key} is not the published text');
        if (id == 'word-meanings' || e.key.endsWith('/order')) continue;
        final shown = parseText(e.value, terms: terms).map((b) => b.text).join().replaceAll(RegExp(r'\s+'), '');
        if (shown != visible(e.value, terms: terms)) fail('$id ${e.key} is shown with other characters');
        if (shown.isEmpty) fail('$id ${e.key} is empty');
      }
    });
  }

  test('the translation and the English word meanings are as we received them', () {
    final en = jsonDecode(File('assets/quran/en.json').readAsStringSync()) as List;
    expect({for (final (s, l) in en.indexed) for (final (a, t) in (l as List).indexed) '${s + 1}:${a + 1}': sha(t as String)}, sums('translation-en'));
    expect({for (var s = 1; s <= 114; s++) '$s': '${sha256.convert(File('assets/words/${nnn(s)}.json').readAsBytesSync())}'}, sums('word-glosses-en'));
  });

  test('Al-Mukhtasar is complete in both languages, word meanings miss one ayah', () {
    expect((texts('mukhtasar-ar').length, texts('mukhtasar-en').length, texts('word-meanings').length), (6236, 6236, 6235));
    expect(texts('reasons'), hasLength(201));
    for (var s = 1; s <= 114; s++) {
      for (final (i, t) in (load('word-meanings/${nnn(s)}.json')['texts'] as List).indexed) {
        if (t == null) {
          expect('$s:${i + 1}', '15:7');
        } else {
          expect(t, hasLength(coreWords(surahs[s - 1][i]).length));
        }
      }
    }
  });

  test('roots and equal words: as published, and every counted place exists', () {
    final j = load('word-roots.json');
    final roots = (j['roots'] as List).cast<String>(), root = j['root'] as List, form = (j['form'] as List).cast<int>(), loose = j['loose'] as Map<String, dynamic>;
    List<int> ids(Object? x) => x is List ? x.cast<int>() : (x! as int) < 0 ? const [] : [x as int];
    final n = List.filled(roots.length, 0), want = sums('word-roots');
    var at = 0;
    for (final (s, l) in surahs.indexed) {
      for (final (i, t) in l.indexed) {
        final k = '${s + 1}:${i + 1}', len = coreWords(t).length;
        final here = loose[k] == null ? root.sublist(at, at + len) : (loose[k] as Map)['roots'] as List;
        at += len;
        expect(sha([for (final x in here) ids(x).map((r) => roots[r]).join('/')].join('\n')), want[k], reason: k);
        for (final r in here.expand(ids)) {
          n[r]++;
        }
      }
    }
    expect((at, root.length, form.length), (77433, 77433, 77433));
    expect(n, j['counts']);
  });

  test('no explanation without a source, and nothing of the old commentary is left', () {
    final known = {'sources.json', for (var s = 1; s <= 114; s++) for (final d in ['mukhtasar-ar', 'mukhtasar-en', 'word-meanings', 'surah-info']) '$d/${nnn(s)}.json', 'page-benefits.json', 'reasons.json', 'word-roots.json'};
    final files = {for (final f in Directory(dir).listSync(recursive: true).whereType<File>()) f.path.substring(dir.length + 1)}..removeWhere((f) => f.endsWith('.DS_Store'));
    expect(files, known);
    for (final f in files.where((f) => f != 'sources.json')) {
      expect(sources, contains(load(f)['source']), reason: f);
    }
    for (final gone in ['assets/commentary', 'tool/content', 'tool/review', 'tool/content.dart', 'docs/content', 'lib/domain/commentary.dart']) {
      expect(FileSystemEntity.typeSync(gone), FileSystemEntityType.notFound, reason: gone);
    }
    // the folders the app ships, and nothing that explains among the rest
    final shipped = RegExp(r'^    - (assets/.+)$', multiLine: true).allMatches(File('pubspec.yaml').readAsStringSync()).map((m) => m[1]!).toList();
    expect(shipped.where((s) => s.contains('comment')), isEmpty);
    final rules = File('assets/tajweed/rules.json').readAsStringSync();
    for (final field in ['mechanism', 'mistake', 'reflection', 'suggestion', '"theme"', '"vocab"']) {
      expect(rules, isNot(contains(field)));
    }
    final old = RegExp(r'commentary|reflectionLabel|suggestionTag|actionDefault|written with AI|بالذكاء الاصطناعي', caseSensitive: false);
    for (final f in [File('lib/l10n/app_en.arb'), File('lib/l10n/app_ar.arb'), File('landing/src/strings.mjs')]) {
      expect(old.hasMatch(f.readAsStringSync()), isFalse, reason: f.path);
    }
  });

  test('markup becomes style, never text', () {
    final b = parseText('*عنوان*\r\nقال {نص} ثم ¬حاشية.¥ انتهى<br>سطر');
    expect(b.map((x) => (x.heading, x.text)), [(true, 'عنوان'), (false, 'قال {نص} ثم حاشية. انتهى'), (false, 'سطر')]);
    expect(b[1].runs.map((r) => r.kind), [RunKind.plain, RunKind.quote, RunKind.plain, RunKind.note, RunKind.plain]);
    expect(parseText('ثناء _كلمة_ بعد_', terms: true).single.runs.map((r) => (r.text, r.kind)), [('ثناء ', RunKind.plain), ('كلمة', RunKind.term), (' بعد', RunKind.plain)]);
    expect(parseText('a_b').single.text, 'a_b');
  });
}
