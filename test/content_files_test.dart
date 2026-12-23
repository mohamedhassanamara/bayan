import 'dart:convert';

import 'package:bayan/domain/commentary.dart';
import 'package:flutter_test/flutter_test.dart';

import '../tool/src/content_files.dart';

void main() {
  final q = QuranFacts('.');
  Map<String, dynamic> bi(String en, [String ar = 'نص']) => {'en': en, 'ar': ar};
  Map<String, dynamic> card([Map<String, dynamic> more = const {}]) => {
    'theme': bi('A theme'),
    'sources': [for (final n in ['One', 'Two']) {'name': bi(n), 'ref': '114:1'}],
    ...more,
  };
  String file(Map<String, dynamic> ayahs, {int surah = 114, String unit = '114', int schema = 1}) => jsonEncode({'schema_version': schema, 'surah': surah, 'unit': unit, 'ayahs': ayahs});
  List<String> check(Map<String, dynamic> c, {String ayah = '1'}) => checkContentFile(q, '114.json', file({ayah: c}));

  test('every shipped content file passes', () {
    final bad = checkContentFolder(q, 'assets/commentary')..removeWhere((_, v) => v.isEmpty);
    expect(bad, isEmpty);
  });

  test('a good card passes', () => expect(check(card({'note': bi('It opens with {{ayah:114:1:0-1}}.')})), isEmpty));

  test('verse text is refused, with or without marks', () {
    final five = q.words['2:255']!.take(5).join(' ');
    expect(check(card({'note': bi('x', five)})).single, contains('verse text outside a placeholder'));
    expect(check(card({'note': bi('x', bareLetters(q.words['2:255']!.take(5).join('~')).isEmpty ? '' : q.words['2:255']!.take(5).map(bareLetters).join(' '))})).single, contains('verse text'));
    expect(check(card({'note': bi('x', q.words['2:255']!.take(4).join(' '))})), isEmpty);
    expect(check(card({'verse_text': 'x'})), isNotEmpty);
  });

  test('copied verse words are found in ordinary spelling, but not across sentences or for a stock phrase', () {
    List<String> say(Iterable<String> w, [String join = ' ']) => check(card({'note': bi('x', w.join(join))}));
    final w = [for (final x in q.words['41:34']!) bareLetters(x)];
    expect(say(w.take(5).map((x) => x.replaceAll('ا', ''))).single, contains('verse text'));
    expect(say(w.take(5), '. '), isEmpty);
    final v = q.words['2:255']!, at = v.indexWhere((x) => bareLetters(x).replaceAll('ا', '') == 'السماوات'.replaceAll('ا', ''));
    expect(at, greaterThan(1));
    expect(say(v.sublist(at - 2, at + 3)), isEmpty);
    expect(say(v.sublist(at - 2, at + 4)).single, contains('verse text'));
  });

  test('a quote may not lose a negation, and a meaning sits on its own word', () {
    expect(check(card({'note': bi('{{ayah:14:22:13-17}}')})).single, contains('bad quote'));
    expect(check(card({'note': bi('{{ayah:14:22:12-17}}')})), isEmpty);
    expect(check(card({'note': bi('{{ayah:2:255:37-44}}')})).single, contains('ends on'));
    final word = bareLetters(q.words['114:1']![1]);
    expect(check(card({'vocab': [{'w': 0, ...bi('x', '$word: نص')}]})).single, contains('another word'));
    expect(check(card({'vocab': [{'w': 1, ...bi('x', '$word: نص')}]})), isEmpty);
  });

  test('bad indexes, quotes, roots and layouts are refused', () {
    expect(check(card(), ayah: '7').single, contains('outside surah'));
    expect(check(card({'note': bi('{{ayah:114:1:0-9}}')})).single, contains('bad quote'));
    expect(check(card({'note': bi('{{ayah:114:1}}')})).single, contains('bad quote'));
    expect(check(card({'vocab': [{'w': 99, ...bi('x')}]})).single, contains('word index'));
    expect(check(card({'vocab': [{'w': 0, 'root': 'ك ت ب', ...bi('x')}]})).single, contains('differs from the corpus'));
    expect(check(card({'note': bi('x', '')})).single, contains('both languages'));
    expect(check({...card(), 'sources': <Object>[]}).single, contains('two sources'));
    expect(checkContentFile(q, '114.json', file({'1': card()}, schema: 2)).single, contains('schema_version'));
    expect(checkContentFile(q, '113.json', file({'1': card()})), isNotEmpty);
    expect(checkContentFile(q, '002.json', file({}, surah: 2)).single, contains('wrong layout'));
    expect(checkContentFile(q, '002/rub_01.json', file({}, surah: 2, unit: 'rub_01')), isEmpty);
    expect(checkContentFile(q, '114.json', '{').single, contains('not valid JSON'));
  });

  test('quotes are filled in from the Quran text, never guessed', () {
    String? words(int s, int a, int f, int t) => q.words['$s:$a'] == null || t >= q.words['$s:$a']!.length ? null : q.words['$s:$a']!.sublist(f, t + 1).join(' ');
    final p = resolveQuotes('a {{ayah:114:1:0-1}} b {{ayah:114:1:0-99}}c', words);
    expect(p.map((x) => x.text).join(), 'a ${q.words['114:1']!.take(2).join(' ')} b c');
    expect(p.where((x) => x.quote).length, 1);
  });

  test('a missing language falls back to the other', () {
    expect(Bi.parse({'en': 'x'})!.of(true), 'x');
    expect(Bi.parse({'ar': 'س'})!.of(false), 'س');
    expect(Bi.parse({'en': ' ', 'ar': ''}), isNull);
    expect(Bi.parse('x'), isNull);
  });
}
