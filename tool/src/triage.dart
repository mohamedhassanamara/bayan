/// Compares a reported text with the original before anyone acts on it.
/// A report never changes a published text: it either shows that our copy is
/// wrong, or it is a question for the publisher.
library;

import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

enum Side {
  /// What the reader saw is not what the source published. Fix the import.
  bug('Our bug: the text is not the original'),

  /// Word for word as published. Only its publisher can change it.
  publisher('For the publisher: the text is as published'),

  /// A wrong place, an exercise, a colour, sound or display problem, or the app.
  ours('Ours to fix');

  const Side(this.title);
  final String title;
}

/// [source] and [key] name the text, as in tool/published/checksums.
typedef Verdict = ({Side side, String why, String? source, String? key, String? original});

class Originals {
  Originals([this.root = '.']);
  final String root;
  final _files = <String, Object?>{};
  final _sums = <String, Map<String, String>>{};

  static String nnn(int n) => n.toString().padLeft(3, '0');
  static String sha(String s) => '${sha256.convert(utf8.encode(s))}';
  Object? _json(String p) => _files.putIfAbsent(p, () => jsonDecode(File('$root/$p').readAsStringSync()));
  Map<String, dynamic> get about => _json('assets/published/sources.json')! as Map<String, dynamic>;
  Map<String, dynamic>? source(String id) => (about['sources'] as List).cast<Map<String, dynamic>>().where((s) => s['id'] == id).firstOrNull;

  /// The checksum taken from the raw file when it was imported.
  String? published(String source, String key) => _sums.putIfAbsent(source, () {
    final f = File('$root/tool/published/checksums/$source.txt');
    return {if (f.existsSync()) for (final l in f.readAsLinesSync()) l.split(' ')[0]: l.split(' ')[1]};
  })[key];

  int pageOf(int s, int a) => 1 + ((_json('assets/quran/meta.json')! as Map)['pages'] as List).lastIndexWhere((p) => (p as List)[0] as int < s || p[0] == s && p[1] as int <= a);

  /// The app's own copy of a text.
  Object? copy(String source, String key) {
    final at = key.split(RegExp('[:/]')), s = int.parse(at[0]);
    switch (source) {
      case 'mukhtasar-ar' || 'mukhtasar-en' || 'word-meanings':
        return ((_json('assets/published/$source/${nnn(s)}.json')! as Map)['texts'] as List)[int.parse(at[1]) - 1];
      case 'surah-info':
        return (_json('assets/published/surah-info/${nnn(s)}.json')! as Map)[at[1]];
      case 'page-benefits':
        return (((_json('assets/published/page-benefits.json')! as Map)['texts'] as List)[s - 1] as List).elementAtOrNull(int.parse(at[1]) - 1);
      case 'reasons':
        return ((_json('assets/published/reasons.json')! as Map)['texts'] as Map)[key];
      case 'translation-en':
        return ((_json('assets/quran/en.json')! as List)[s - 1] as List)[int.parse(at[1]) - 1];
      default:
        final work = (about['works'] as List).cast<Map<String, dynamic>>().where((w) => w['source'] == source).firstOrNull;
        if (work == null) return null;
        final bytes = File('$root/landing/public/content/${work['file']}').readAsBytesSync(), end = bytes.indexOf(10) + 1;
        final [from, length] = ((jsonDecode(utf8.decode(bytes.sublist(0, end))) as Map)['parts'] as List)[s - 1] as List;
        return (jsonDecode(utf8.decode(gzip.decode(bytes.sublist(end + (from as int), end + from + (length as int))))) as List)[int.parse(at[1]) - 1];
    }
  }

  /// Proof that the bundled Quran text is the Tanzil text. A leading basmalah
  /// line is part of ayah 1 in that file.
  bool quranIsTanzil(int s, int a) {
    final bundled = (((_json('assets/quran/quran.json')! as Map)['surahs'] as List)[s - 1] as Map)['ayahs'][a - 1] as String;
    return File('$root/tool/sources/tanzil-uthmani-marks.txt').readAsLinesSync().any((l) => l.startsWith('$s|$a|') && l.trim().endsWith(bundled));
  }
}

Verdict triage(Map<String, dynamic> r, Originals o) {
  Verdict is_(Side side, String why, {String? source, String? key, String? original}) => (side: side, why: why, source: source, key: key, original: original);
  final field = r['field'] as String?, s = r['surah'] as int?, a = r['ayah'] as int?, part = r['part'] as String?;
  if (field == null || s == null || a == null) return is_(Side.ours, 'About the app itself.');
  final n = int.tryParse(part?.split(':').last ?? '');
  switch (field) {
    case 'text':
      return o.quranIsTanzil(s, a) ? is_(Side.ours, 'The bundled ayah equals the Tanzil file, so look at how it is displayed.') : is_(Side.bug, 'The bundled ayah differs from the Tanzil file. Stop and look.');
    case 'tajweed' || 'audio' || 'similar' || 'exercise' || 'other':
      return is_(Side.ours, switch (field) {
        'tajweed' => 'Compare the colours with the tajweed edition named in docs/SOURCES.md.',
        'audio' => 'Listen to the recording and check the word timings.',
        'similar' => 'Found by code: see lib/domain/quran/similar.dart.',
        'exercise' => 'Built by code: see lib/domain/lesson.dart.',
        _ => 'Read it and decide.',
      });
  }
  final [named, ...edition] = '${r['work'] ?? ''}'.split('@');
  final source = named.isNotEmpty ? named : switch (field) { 'meaning' => 'mukhtasar-${r['lang']}', 'words' => 'word-meanings', 'benefits' => 'page-benefits', 'surah' => 'surah-info', _ => 'translation-en' };
  final info = o.source(source);
  if (info == null && source != 'translation-en') return is_(Side.ours, 'It names a source the app does not have.');
  final key = switch (source) {
    'page-benefits' => n == null ? null : '${o.pageOf(s, a)}/$n',
    'surah-info' => const {'goals', 'names', 'revelation', 'virtues'}.contains(part) ? '$s/$part' : null,
    _ => '$s:$a',
  };
  if (key == null) return is_(Side.ours, 'It does not say which text. Read it, then compare that text by hand.', source: source);
  final copy = o.copy(source, key);
  if (copy == null) return is_(Side.ours, 'The app shows no text here: the source has none, or it was left out.', source: source, key: key);
  final whole = copy is List ? copy.join('\n') : copy as String;
  if (Originals.sha(whole) != o.published(source, key)) return is_(Side.bug, 'Our copy differs from the checksum of the original. Run the import again.', source: source, key: key);
  final word = copy is List && n != null && n < copy.length ? copy[n] as String : null, text = word ?? whole;
  final note = source == 'word-meanings' ? ' If the meaning is right but stands under the wrong word, it is ours to fix. English word meanings come from the Quran Foundation.' : '';
  if (edition.isNotEmpty && info != null && edition.first != info['version']) {
    return is_(Side.publisher, 'The reader had edition ${edition.first}, the app now has ${info['version']}. Read the current text first.$note', source: source, key: key, original: text);
  }
  if (r['sum'] case final String sum when !Originals.sha(text).startsWith(sum)) {
    return is_(Side.bug, 'The text on the reader\'s screen was not the original of this edition.', source: source, key: key, original: text);
  }
  return is_(Side.publisher, '${r['sum'] == null ? 'Our copy equals the original. The report has no checksum of what was on the screen.' : 'What the reader saw equals the original.'}$note', source: source, key: key, original: text);
}

/// Takes a text out of sight, or brings it back. The text itself stays as it is.
/// The version rises, so the next pack carries the change to every phone.
int setHidden(String source, String key, bool hide, {String root = '.'}) {
  final o = Originals(root);
  if (o.source(source) == null || o.published(source, key) == null) throw ArgumentError('no text $source $key');
  final list = File('$root/tool/published/hidden.json'), about = File('$root/assets/published/sources.json');
  final hidden = {...(jsonDecode(list.readAsStringSync()) as List).cast<String>()};
  if (!(hide ? hidden.add('$source $key') : hidden.remove('$source $key'))) return o.about['version'] as int;
  final sorted = hidden.toList()..sort();
  final j = o.about..['hidden'] = sorted;
  j['version'] = (j['version'] as int) + 1;
  list.writeAsStringSync('${const JsonEncoder.withIndent(' ').convert(sorted)}\n');
  about.writeAsStringSync(const JsonEncoder.withIndent(' ').convert(j));
  return j['version'] as int;
}
