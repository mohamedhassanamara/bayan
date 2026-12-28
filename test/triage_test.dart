// A report is compared with the original first, and never edits a published text.
import 'dart:convert';
import 'dart:io';

import 'package:bayan/data/published.dart';
import 'package:flutter_test/flutter_test.dart';

import '../tool/reports.dart' show publisherList;
import '../tool/src/triage.dart';

void main() {
  final o = Originals();
  final v = {for (final s in o.about['sources'] as List) (s as Map)['id'] as String: '${s['id']}@${s['version']}'};
  Map<String, dynamic> report(String field, {int s = 2, int a = 158, String? part, String? source, String? seen, String lang = 'ar'}) => {
    'ref': 'B-TEST23', 'surah': s, 'ayah': a, 'field': field, 'lang': lang, 'text': 'It looks wrong', 'part': ?part,
    if (source != null) 'work': v[source], if (seen != null) 'sum': Originals.sha(seen).substring(0, 16),
  };

  test('a text as published goes to its publisher, any other text is our bug', () {
    for (final (field, source, key, part) in [
      ('meaning', 'mukhtasar-ar', '2:158', null), ('meaning', 'mukhtasar-en', '2:158', null), ('meaning', 'reasons', '2:158', null), ('meaning', 'tafsir-tabary', '2:158', null),
      ('meaning', 'tafsir-moyassar', '2:158', null), ('benefits', 'page-benefits', '24/2', 'benefit:2'), ('surah', 'surah-info', '2/goals', 'goals'),
    ]) {
      final text = o.copy(source, key)! as String;
      final same = triage(report(field, part: part, source: source, seen: text), o);
      expect((same.side, same.source, same.key, same.original), (Side.publisher, source, key, text), reason: source);
      expect(triage(report(field, part: part, source: source, seen: '$text.'), o).side, Side.bug, reason: source);
    }
  });

  test('one word is compared alone, with a reminder that a wrong place is ours', () {
    final words = (o.copy('word-meanings', '2:158')! as List).cast<String>();
    final x = triage(report('words', part: 'word:2', source: 'word-meanings', seen: words[2]), o);
    expect((x.side, x.original), (Side.publisher, words[2]));
    expect(x.why, contains('ours to fix'));
    expect(triage(report('words', part: 'word:3', source: 'word-meanings', seen: words[2]), o).side, Side.bug);
    expect(triage(report('words', s: 15, a: 7, part: 'word:1'), o).side, Side.ours, reason: 'no word meanings there');
  });

  test('without a checksum our own copy is still compared', () {
    final x = triage(report('meaning', lang: 'en'), o);
    expect((x.side, x.source), (Side.publisher, 'mukhtasar-en'));
    expect(triage(report('translation'), o).side, Side.publisher);
    expect(triage(report('benefits'), o).side, Side.ours);
  });

  test('display, sound and exercises are ours, and so is the app', () {
    for (final f in ['text', 'tajweed', 'audio', 'similar', 'exercise']) {
      expect(triage(report(f), o).side, Side.ours, reason: f);
    }
    expect(triage({'ref': 'x', 'kind': 'app', 'lang': 'en'}, o).side, Side.ours);
    expect(triage(report('meaning')..['work'] = 'no-such@1', o).side, Side.ours);
  });

  test('pages are the pages of the app', () {
    expect([o.pageOf(1, 1), o.pageOf(2, 158), o.pageOf(2, 286), o.pageOf(114, 6)], [1, 24, 49, 604]);
  });

  group('in a copy of the project', () {
    late Directory dir;
    setUp(() {
      dir = Directory.systemTemp.createTempSync('bayan_hide');
      for (final f in ['assets/published/sources.json', 'assets/published/mukhtasar-ar/002.json', 'tool/published/hidden.json', 'tool/published/checksums/mukhtasar-ar.txt']) {
        File('${dir.path}/$f').parent.createSync(recursive: true);
        File(f).copySync('${dir.path}/$f');
      }
    });
    tearDown(() => dir.deleteSync(recursive: true));

    test('hide takes a text out of sight, show brings it back, neither changes it', () {
      final text = File('${dir.path}/assets/published/mukhtasar-ar/002.json'), before = text.readAsStringSync(), version = o.about['version'] as int;
      Sources about() => Sources(jsonDecode(File('${dir.path}/assets/published/sources.json').readAsStringSync()) as Map<String, dynamic>);
      expect(setHidden('mukhtasar-ar', '2:158', true, root: dir.path), version + 1);
      expect(setHidden('mukhtasar-ar', '2:158', true, root: dir.path), version + 1, reason: 'twice is once');
      expect(about().text('mukhtasar-ar', '2:158', 'x'), isNull);
      expect(about().text('mukhtasar-ar', '2:159', 'x'), isNotNull);
      expect(jsonDecode(File('${dir.path}/tool/published/hidden.json').readAsStringSync()), ['mukhtasar-ar 2:158']);
      expect(setHidden('mukhtasar-ar', '2:158', false, root: dir.path), version + 2);
      expect(about().text('mukhtasar-ar', '2:158', 'x'), isNotNull);
      expect(text.readAsStringSync(), before);
      expect(() => setHidden('mukhtasar-ar', '2:999', true, root: dir.path), throwsArgumentError);
    });

    test('a changed copy is found, whatever the report says', () {
      final f = File('${dir.path}/assets/published/mukhtasar-ar/002.json');
      final j = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      (j['texts'] as List)[157] = 'changed';
      f.writeAsStringSync(jsonEncode(j));
      expect(triage(report('meaning', source: 'mukhtasar-ar', seen: 'changed'), Originals(dir.path)).side, Side.bug);
    });
  });

  test('the list for publishers has the text and the question, and no contact', () {
    final r = report('meaning', source: 'mukhtasar-ar', seen: o.copy('mukhtasar-ar', '2:158')! as String)..['contact'] = 'reader@example.com';
    final list = publisherList([(r, triage(r, o))], o);
    expect(list, allOf(contains('Tafsir Center for Quranic Studies'), contains('2:158'), contains('It looks wrong'), isNot(contains('reader@example.com'))));
  });
}
