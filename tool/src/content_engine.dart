import 'dart:convert';
import 'dart:io';

import 'package:bayan/domain/config.dart';

import 'content_files.dart';

/// Names a card may only use when the cited sentence names them too.
const people = <String, List<String>>{
  'Tabari': ['الطبري', 'ابن جرير'], 'Kathir': ['ابن كثير'], 'Baghawi': ['البغوي'], 'Sa\'di': ['السعدي'], 'Saadi': ['السعدي'],
  'Ibn Abbas': ['ابن عباس'], 'Ibn Mas\'ud': ['ابن مسعود', 'عبد الله بن مسعود'], 'Mujahid': ['مجاهد'], 'Qatada': ['قتادة'], 'Hasan': ['الحسن'], 'Ikrima': ['عكرمة'],
  'Dahhak': ['الضحاك'], 'Suddi': ['السدي'], 'Ata': ['عطاء'], 'Muqatil': ['مقاتل'], 'Zajjaj': ['الزجاج'], 'Farra': ['الفراء'], 'Zamakhshari': ['الزمخشري'], 'Qurtubi': ['القرطبي'],
  'Razi': ['الرازي'], 'Ibn Zayd': ['ابن زيد'], 'Shafi\'i': ['الشافعي'], 'Abu Hanifa': ['أبو حنيفة', 'أبي حنيفة'], 'Bukhari': ['البخاري'], 'Muslim reported': ['مسلم'], 'Aisha': ['عائشة'],
  'Ali ibn': ['علي'], 'Umar': ['عمر'], 'Abu Bakr': ['أبو بكر', 'أبي بكر'], 'Abu Hurayra': ['أبو هريرة', 'أبي هريرة'], 'Bilal': ['بلال'], 'Sa\'id ibn Jubayr': ['سعيد بن جبير'], 'Abu Ubayda': ['أبو عبيدة', 'أبي عبيدة'],
  'Prophet said': ['صلى الله', 'رسول الله', 'النبي'], 'hadith': ['صلى الله', 'رسول الله', 'النبي', 'الحديث', 'حديث'],
};

/// Grammar words, with what must stand in the cited sentence.
const grammar = <String, List<String>>{
  'plural': ['جمع'], 'past tense': ['ماض'], 'present tense': ['مضارع'], 'imperative': ['أمر', 'الأمر'], 'definite': ['معرف', 'التعريف', 'الألف واللام'], 'indefinite': ['نكرة', 'منكر', 'تنكير'],
  'emphatic': ['تأكيد', 'توكيد', 'مؤكد', 'المبالغة', 'مبالغة'], 'emphasis': ['تأكيد', 'توكيد', 'أكد', 'مبالغة'], 'passive': ['مجهول', 'لم يسم فاعله', 'مفعول'], 'intensive': ['مبالغة'], 'verbal noun': ['مصدر'], 'noun': ['اسم', 'مصدر'], 'adjective': ['صفة', 'نعت'],
  'subject': ['فاعل', 'مبتدأ'], 'object of the verb': ['مفعول'], 'grammatical': ['إعراب', 'نصب', 'رفع', 'خفض', 'جر'],
};

// "The Prophet is told to..." is the verse speaking, and حديث alone can mean any talk.
final _hadith = RegExp(r'\bhadiths?\b|\bProphet\b(?![^.]{0,40}\b(is|was|to|had) (told|taught))[^.]{0,50}\b(said|says|told|answered|replied|taught|would not|used to)\b', caseSensitive: false);
final _hadithAr = RegExp('(في الحديث (أن|عن|الصحيح)|الحديث الشريف|(قال|أجابها|أجابه|أجاب)( لها| له)? (النبي|رسول الله)|كان (النبي|رسول الله) [^.]{0,25}(يقول|يقرأ|لا يعرف))');
String _norm(String s) => bareLetters(s);
String hashOf(Object? v) {
  // FNV-1a, enough to notice that a text changed
  var h = 0xcbf29ce484222325;
  for (final b in utf8.encode(jsonEncode(v))) {
    h = (h ^ b) * 0x100000001b3;
  }
  return h.toUnsigned(64).toRadixString(16).padLeft(16, '0');
}

const factual = {'theme', 'note', 'similar'};
const suggested = {'reflection', 'action', 'prayer'};
const maxWords = {'theme': 48, 'note': 55, 'similar': 50, 'reflection': 45, 'action': 30, 'prayer': 30};

/// One content unit: a short surah, or one part of a long one.
class Unit {
  Unit(this.q, this.surah, this.id);
  final QuranFacts q;
  final int surah;
  final String id;
  String get sss => '$surah'.padLeft(3, '0');
  String get path => surah >= UnitRules.cutoffSurah ? '$sss.json' : '$sss/$id.json';
  String get key => surah >= UnitRules.cutoffSurah ? sss : '${sss}_$id';
  int get from => q.units[surah]!.firstWhere((u) => u.id == id).from;
  int get to => q.units[surah]!.firstWhere((u) => u.id == id).to;

  Map<String, dynamic> _json(String p) => File(p).existsSync() ? jsonDecode(File(p).readAsStringSync()) as Map<String, dynamic> : {};
  File get draftFile => File('tool/content/$key.json');
  File get reviewFile => File('tool/content/reviews/$key.json');
  late final Map<String, dynamic> draft = _json(draftFile.path);
  late final Map<String, dynamic> passages = _json('tool/cache/passages/$sss.json');

  /// Verdicts by `ayah.field.hash`.
  late final Map<String, dynamic> verdicts = _json(reviewFile.path);

  Iterable<int> get ayahs => [for (var a = from; a <= to; a++) a];
  Map<String, dynamic>? card(int a) => draft['$a'] as Map<String, dynamic>?;

  /// The parts of a card that are judged one by one.
  Map<String, Map<String, dynamic>> claims(int a) => {
    for (final f in cardFields) if (card(a)?[f] case final Map<String, dynamic> m) f: m,
    for (final v in card(a)?['vocab'] as List? ?? const []) 'vocab${(v as Map)['w']}': v as Map<String, dynamic>,
  };

  Map<String, dynamic>? verdict(int a, String f) => claims(a)[f] == null ? null : verdicts['$a.$f.${hashOf(claims(a)[f])}'] as Map<String, dynamic>?;
  bool passed(int a, String f) => switch (verdict(a, f)?['verdict']) { 'supported' || 'follows' => true, _ => false };

  /// How many versions of a field a reviewer has turned down.
  int failures(int a, String f) => verdicts.entries.where((e) => e.key.startsWith('$a.$f.') && e.value['verdict'] != 'supported' && e.value['verdict'] != 'follows').length;

  /// Merges cards written in the short form (docs/CONTENT.md) into the draft.
  List<String> write(String text) {
    final bad = <String>[];
    int? a;
    for (final (i, raw) in text.split('\n').indexed) {
      final line = raw.trim();
      if (line.isEmpty || line.startsWith('#')) continue;
      if (RegExp(r'^@(\d+)$').firstMatch(line) case final m?) {
        a = int.parse(m[1]!);
        draft.putIfAbsent('$a', () => <String, dynamic>{});
        continue;
      }
      final p = line.replaceAllMapped(RegExp(r'\{(?:S:)?(\d+:\d+:\d+-\d+)\}'), (m) => '{{ayah:${m[1]}}}').split('|').map((x) => x.trim()).toList();
      final head = p[0].split(RegExp(r'[\s,]+')).where((x) => x.isNotEmpty).toList(), f = head[0];
      if (a == null) {
        bad.add('line ${i + 1}: no @ayah before it');
        continue;
      }
      final c = draft['$a'] as Map<String, dynamic>;
      if (f == 'drop') {
        if (head[1].startsWith('vocab')) {
          (c['vocab'] as List?)?.removeWhere((v) => 'vocab${v['w']}' == head[1]);
        } else {
          c.remove(head[1]);
        }
        continue;
      }
      if (p.length != 3) {
        bad.add('line ${i + 1}: needs "head | English | Arabic"');
        continue;
      }
      if (f == 'vocab') {
        final w = int.parse(head[1]), l = (c['vocab'] ??= <dynamic>[]) as List;
        l
          ..removeWhere((v) => v['w'] == w)
          ..add({'w': w, 'en': p[1], 'ar': p[2], 'src': head.sublist(2)})
          ..sort((x, y) => (x['w'] as int).compareTo(y['w'] as int));
      } else {
        c[f] = {'en': p[1], 'ar': p[2], if (head.length > 1 && head[1].startsWith('<')) 'from': head[1].substring(1) else 'src': head.sublist(1)};
      }
    }
    final sorted = {for (final k in draft.keys.toList()..sort((x, y) => int.parse(x).compareTo(int.parse(y)))) k: draft[k]};
    draftFile.writeAsStringSync(const JsonEncoder.withIndent(' ').convert(sorted));
    return bad;
  }

  /// Checks by code. Nothing goes to a reviewer before this list is empty.
  List<String> check() {
    final out = <String>[];
    final seen = <(int, String, Set<String>)>[];
    Set<String> grams(String s) {
      final w = s.toLowerCase().split(RegExp('[^a-z]+')).where((x) => x.isNotEmpty).toList();
      return {for (var i = 0; i + 3 <= w.length; i++) w.sublist(i, i + 3).join(' ')};
    }

    for (final e in draft.entries) {
      final a = int.tryParse(e.key);
      if (a == null || a < from || a > to) out.add('${e.key}: not in this unit ($from-$to)');
    }
    for (final a in ayahs) {
      final p = (passages['$a'] as Map?)?.cast<String, String>() ?? const {};
      final c = card(a);
      if (c == null) continue;
      for (final k in c.keys) {
        if (!cardFields.contains(k) && k != 'vocab') out.add('$a: unknown field $k');
      }
      for (final MapEntry(key: f, value: m) in claims(a).entries) {
        final at = '$a.$f', en = m['en'], ar = m['ar'];
        if (en is! String || ar is! String || en.trim().isEmpty || ar.trim().isEmpty) {
          out.add('$at: needs both languages');
          continue;
        }
        if (RegExp('[\u0660-\u0669\u06F0-\u06F9]').hasMatch(en + ar)) out.add('$at: use digits 0-9');
        if (en.contains('\u2014') || ar.contains('\u2014')) out.add('$at: no long dashes');
        for (final (lang, s) in [('en', en), ('ar', ar)]) {
          if (q.verseRun(s) case final r?) out.add('$at.$lang: verse text outside a placeholder ("$r")');
          if (q.badQuote(s) case final b?) out.add('$at.$lang: bad quote $b');
        }
        if (en.contains(RegExp('[\u0600-\u06FF]'))) out.add('$at.en: Arabic letters in the English text');
        final quotes = [for (final s in [en, ar]) {for (final x in placeholder.allMatches(s)) x[0]}];
        if (quotes[0].length != quotes[1].length || !quotes[0].containsAll(quotes[1])) out.add('$at: the two languages quote different words');
        String plain(String s) => s.replaceAll(placeholder, '');
        final ratio = plain(ar).length / plain(en).length;
        if (!f.startsWith('vocab') && (ratio < .45 || ratio > 1.25)) out.add('$at: lengths differ too much (${ratio.toStringAsFixed(2)})');
        final words = plain(en).split(RegExp(r'\s+')).length;
        if (words > (maxWords[f] ?? 14)) out.add('$at: $words words, at most ${maxWords[f] ?? 14}');
        if (f.startsWith('vocab')) {
          final w = m['w'];
          if (w is! int || w < 0 || w >= q.words['$surah:$a']!.length) {
            out.add('$at: word index out of range');
          } else if (q.glossOnWrongWord('$surah:$a', w, '${m['ar']}')) {
            out.add('$at: the meaning belongs to another word');
          }
        }
        // grounding
        final src = (m['src'] as List? ?? const []).cast<String>();
        if (suggested.contains(f)) {
          final from = m['from'];
          if (from is! String || !factual.contains(from) || c[from] == null) out.add('$at: "from" must name a claim of this card');
          if (src.isNotEmpty) out.add('$at: a suggestion cites a claim, not passages');
        } else {
          if (src.isEmpty) out.add('$at: no citation');
          for (final id in src) {
            if (!p.containsKey(id)) out.add('$at: no passage $id');
          }
        }
        final cited = suggested.contains(f) ? ((c[m['from']] as Map?)?['src'] as List? ?? const []).cast<String>() : src;
        final works = {for (final id in cited) _work(id)};
        final hay = _norm([for (final id in cited) p[id] ?? ''].join(' '));
        // the author's own name is fine when that work is cited
        const authors = {'Tabari': 'T', 'Kathir': 'K', 'Baghawi': 'B', 'Sa\'di': 'S', 'Saadi': 'S'};
        for (final n in people.entries) {
          final inEn = RegExp('\\b${RegExp.escape(n.key)}\\b', caseSensitive: false).hasMatch(en);
          if (inEn && !works.contains(authors[n.key]) && !n.value.any((x) => hay.contains(_norm(x)))) out.add('$at: "${n.key}" is not in the cited passage');
        }
        if (_hadith.hasMatch(en) || _hadithAr.hasMatch(ar)) out.add('$at: reports a hadith; without book and number it is left out');
        for (final g in grammar.entries) {
          if (RegExp('\\b${g.key}\\b', caseSensitive: false).hasMatch(en) && !g.value.any((x) => hay.contains(_norm(x)))) out.add('$at: "${g.key}" is not in the cited passage');
        }
        for (final x in RegExp(r'\d+').allMatches(plain(en))) {
          if (!plain(ar).contains(x[0]!)) out.add('$at: the number ${x[0]} is only in English');
        }
        if (cardFields.contains(f)) {
          final g = grams(plain(en));
          for (final (b, h, other) in seen) {
            if (g.isEmpty || other.isEmpty) continue;
            final same = g.intersection(other).length / (g.length < other.length ? g.length : other.length);
            if (same > .5) out.add('$at: nearly the same as $b.$h');
          }
          seen.add((a, f, g));
        }
      }
    }
    return out;
  }

  static String _work(String id) => id[0] == 'E' ? 'M' : id[0];

  /// What is still waiting for a reviewer.
  List<(int, String)> open() => [
    for (final a in ayahs) for (final f in claims(a).keys) if (verdict(a, f) == null) (a, f),
  ];
  List<(int, String)> failed() => [
    for (final a in ayahs) for (final f in claims(a).keys) if (verdict(a, f) != null && !passed(a, f)) (a, f),
  ];

  /// Everything the reviewer may see: the passages and the card, no reasons.
  String packet() {
    final o = open(), b = StringBuffer('# Surah $surah (${q.names[surah]!.$1}), ayahs $from-$to\n');
    for (final a in {for (final x in o) x.$1}) {
      b.writeln('\n## Ayah $a\nWords: ${[for (final (i, w) in q.words['$surah:$a']!.indexed) '$i $w'].join(' | ')}\n\nPassages');
      (passages['$a'] as Map).forEach((k, v) => b.writeln('[$k] $v'));
      b.writeln('\nCard');
      for (final (x, f) in o) {
        if (x != a) continue;
        final m = claims(a)[f]!;
        b.writeln('- $f ${f.startsWith('vocab') ? '(word ${m['w']}: ${q.words['$surah:$a']![m['w'] as int]}) ' : ''}${m['from'] != null ? '[suggestion from ${m['from']}: "${(card(a)![m['from']] as Map)['en']}"]' : '[cites ${(m['src'] as List).join(', ')}]'}\n  EN: ${m['en']}\n  AR: ${m['ar']}');
        for (final p in placeholder.allMatches('${m['en']}')) {
          b.writeln('  Quote ${p[1]}:${p[2]} reads: ${q.words['${p[1]}:${p[2]}']!.sublist(int.parse(p[3]!), int.parse(p[4]!) + 1).join(' ')}');
        }
      }
    }
    return b.toString();
  }

  /// Stores a reviewer's answers. An answer without a real quote is not one.
  List<String> record(List<dynamic> answers) {
    final bad = <String>[];
    for (final r in answers.cast<Map<String, dynamic>>()) {
      final a = r['ayah'] as int, f = r['field'] as String, v = r['verdict'] as String?;
      final claim = claims(a)[f];
      if (claim == null) {
        bad.add('$a.$f: no such field');
        continue;
      }
      if (!const {'supported', 'partly', 'unsupported', 'follows', 'misleading'}.contains(v) || suggested.contains(f) != const {'follows', 'misleading'}.contains(v)) {
        bad.add('$a.$f: verdict $v does not fit');
        continue;
      }
      if (v == 'supported') {
        final text = _norm((passages['$a'] as Map)[r['id']] as String? ?? ''), quote = _norm(r['quote'] as String? ?? '');
        final english = '${r['id']}'.startsWith('E');
        final ok = english ? '${(passages['$a'] as Map)[r['id']]}'.contains('${r['quote']}'.trim()) && '${r['quote']}'.length > 8 : quote.length >= 5 && text.contains(quote);
        if (!ok) {
          bad.add('$a.$f: the quoted sentence is not in ${r['id']}');
          continue;
        }
      }
      verdicts['$a.$f.${hashOf(claim)}'] = {'verdict': v, if (r['id'] != null) 'id': r['id'], if ((r['why'] as String? ?? '').isNotEmpty) 'why': r['why']};
    }
    reviewFile.writeAsStringSync(const JsonEncoder.withIndent(' ').convert(verdicts));
    return bad;
  }

  static const _sources = {
    'M': ('Al-Mukhtasar fi al-Tafsir, Tafsir Center', 'المختصر في التفسير، مركز تفسير'),
    'N': ('Al-Tafsir al-Muyassar, King Fahd Complex', 'التفسير الميسر، مجمع الملك فهد'),
    'S': ('Tafsir al-Sa\'di', 'تفسير السعدي'),
    'B': ('Tafsir al-Baghawi', 'تفسير البغوي'),
    'K': ('Tafsir Ibn Kathir', 'تفسير ابن كثير'),
    'T': ('Tafsir al-Tabari', 'تفسير الطبري'),
  };

  /// The card as shipped: accepted fields only, with roots from the corpus.
  Map<String, dynamic>? shipped(int a) {
    final c = card(a);
    if (c == null) return null;
    final out = <String, dynamic>{}, works = <String>{};
    for (final f in cardFields) {
      final m = c[f] as Map<String, dynamic>?;
      if (m == null || !passed(a, f) || (suggested.contains(f) && !passed(a, m['from'] as String))) continue;
      out[f] = {'en': m['en'], 'ar': m['ar']};
      works.addAll([for (final id in (m['src'] as List? ?? const [])) _work(id as String)]);
    }
    final vocab = [
      for (final v in c['vocab'] as List? ?? const [])
        if (passed(a, 'vocab${(v as Map)['w']}'))
          {'w': v['w'], 'root': ?_root(a, v['w'] as int), 'en': v['en'], 'ar': v['ar']},
    ];
    // a theme alone is too little: the generic lesson serves better
    if (out['theme'] == null || (out.length < 2 && vocab.isEmpty)) return null;
    if (vocab.isNotEmpty) {
      out['vocab'] = vocab;
      for (final v in c['vocab'] as List) {
        if (passed(a, 'vocab${(v as Map)['w']}')) works.addAll([for (final id in v['src'] as List) _work(id as String)]);
      }
    }
    if (works.length < 2) return null;
    out['sources'] = [for (final k in _sources.keys) if (works.contains(k)) {'name': {'en': _sources[k]!.$1, 'ar': _sources[k]!.$2}, 'ref': '$surah:$a'}];
    return out;
  }

  String? _root(int a, int w) {
    final r = q.roots['$surah:$a'];
    return r == null || w >= r.length ? null : r[w];
  }

  /// pending, written, failed, dropped or accepted.
  String state(int a) {
    if (card(a) == null) return 'pending';
    if (open().any((x) => x.$1 == a)) return 'written';
    if (failed().any((x) => x.$1 == a && failures(a, x.$2) < 3)) return 'failed';
    return shipped(a) == null ? 'dropped' : 'accepted';
  }

  int export() {
    final cards = {for (final a in ayahs) if (state(a) == 'accepted') '$a': shipped(a)};
    final f = File('assets/commentary/$path');
    if (cards.isEmpty) {
      if (f.existsSync()) f.deleteSync();
      return 0;
    }
    final s = jsonEncode({'schema_version': schemaVersion, 'surah': surah, 'unit': id, 'ayahs': cards});
    final bad = checkContentFile(q, path, s);
    if (bad.isNotEmpty) throw StateError('$path refused: ${bad.join('; ')}');
    f.parent.createSync(recursive: true);
    f.writeAsStringSync(s);
    return cards.length;
  }

  void report() {
    final b = StringBuffer('# $surah ${q.names[surah]!.$1}${surah >= UnitRules.cutoffSurah ? '' : ', $id (ayahs $from-$to)'}\n\nWritten by `dart run tool/content.dart finish`. Reviewed by a separate AI reviewer against the cited passages, not by a scholar.\n\n| Ayah | State | Accepted | Dropped | Fixed |\n|---|---|---|---|---|\n');
    final why = <String>[];
    for (final a in ayahs) {
      final s = shipped(a), all = claims(a).keys;
      final ok = [for (final f in all) if (passed(a, f)) f], no = [for (final f in all) if (!passed(a, f)) f];
      final gone = {for (final k in verdicts.keys) if (k.startsWith('$a.')) k.split('.')[1]}.where((f) => !all.contains(f));
      final fixed = [for (final f in ok) if (failures(a, f) > 0) f];
      b.writeln('| $a | ${state(a)}${s == null && card(a) != null ? ' (generic lesson)' : ''} | ${ok.join(', ')} | ${[...no, ...gone].join(', ')} | ${fixed.join(', ')} |');
      for (final e in verdicts.entries) {
        if (e.key.startsWith('$a.') && !const {'supported', 'follows'}.contains(e.value['verdict'])) why.add('- $a, ${e.key.split('.')[1]}: ${e.value['verdict']}. ${e.value['why'] ?? ''}');
      }
    }
    if (why.isNotEmpty) b.writeln('\n## What the reviewer turned down\n\n${why.join('\n')}');
    File('docs/content/$key.md').writeAsStringSync(b.toString());
  }
}

/// Launch order: Al-Fatihah, 114 to 78, then 77 back to 2.
List<Unit> allUnits(QuranFacts q) => [
  for (final s in [1, for (var s = 114; s > 1; s--) s])
    for (final u in q.units[s]!) Unit(q, s, u.id),
];
