import 'dart:convert';
import 'dart:io';

import 'package:bayan/services/content_pack.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

void main() {
  late Directory root;
  setUp(() => root = Directory.systemTemp.createTempSync('packs'));
  tearDown(() => root.deleteSync(recursive: true));

  Map<String, dynamic> files(int v, {String path = 'mukhtasar-ar/114.json', Map<String, dynamic>? file, int schema = 2}) => {
    'sources.json': {'schema_version': schema, 'version': v, 'sources': [{'id': 'mukhtasar-ar'}]},
    path: file ?? {'source': 'mukhtasar-ar', 'texts': ['v$v']},
  };
  List<int> pack(int v, {int schema = 2, Map<String, dynamic>? of}) => gzip.encode(utf8.encode(jsonEncode({'schema_version': schema, 'version': v, 'files': of ?? files(v)})));
  ContentPacks packs(int v, List<int> body, {String? sum, int bundled = 1, int status = 200, List<int>? served, int schema = 2}) => ContentPacks(
    root: root, bundled: bundled, base: 'https://x.test/content',
    client: MockClient((r) async => r.url.path.endsWith('texts.json')
        ? http.Response(jsonEncode({'schema_version': schema, 'version': v, 'file': 'texts-$v.json.gz', 'sha256': sum ?? '${sha256.convert(body)}'}), status)
        : http.Response.bytes(served ?? body, 200)),
  );

  test('a newer pack is checked, swapped in and kept', () async {
    final a = packs(2, pack(2));
    expect(a.current(), (1, ''));
    final dir = await a.refresh();
    expect(File('$dir/mukhtasar-ar/114.json').readAsStringSync(), contains('v2'));
    expect(a.current(), (2, dir));
    final b = packs(3, pack(3));
    await b.refresh();
    expect(b.current().$1, 3);
    expect(root.listSync().whereType<Directory>(), hasLength(1), reason: 'old packs are cleaned up');
    expect(await packs(3, pack(3)).refresh(), isNull, reason: 'same version, nothing to do');
  });

  test('a bad pack changes nothing', () async {
    await packs(2, pack(2)).refresh();
    final good = packs(2, pack(2)).current();
    for (final p in [
      packs(3, pack(3), sum: 'nope'),
      packs(3, pack(3), served: pack(3).sublist(0, 40)),
      packs(3, pack(3, of: files(3, path: '../../evil.json'))),
      packs(3, pack(3), status: 500),
      packs(3, utf8.encode('not gzip')),
    ]) {
      expect(await p.refresh(), isNull);
      expect(p.current(), good);
      expect(Directory('${root.path}/incoming').existsSync(), isFalse);
    }
  });

  test('the old commentary schema is refused at every level', () async {
    final card = {'schema_version': 1, 'surah': 114, 'unit': '114', 'ayahs': {'1': {'theme': {'en': 'x', 'ar': 'x'}}}};
    for (final p in [
      packs(3, pack(3), schema: 1),
      packs(3, pack(3, schema: 1)),
      packs(3, pack(3, of: files(3, schema: 1))),
      packs(3, pack(3, of: files(3, file: card))),
      packs(3, pack(3, of: files(3, file: {...card, 'source': 'mukhtasar-ar'}))),
      packs(3, pack(3, of: files(3, file: {'source': 'nobody', 'texts': ['x']}))),
      packs(3, pack(3, of: {'114.json': card})),
    ]) {
      expect(await p.refresh(), isNull);
      expect(p.current(), (1, ''));
    }
  });

  test('cards an older version downloaded are deleted, nothing else is', () {
    File('${root.path}/content/v19/114.json').createSync(recursive: true);
    File('${root.path}/content/current').writeAsStringSync('19');
    File('${root.path}/other/x').createSync(recursive: true);
    deleteOldCards(root);
    deleteOldCards(root);
    expect(root.listSync().map((e) => e.path.split('/').last), ['other']);
  });

  test('the pack for older app versions is newer than their last one and has no card in it', () {
    final m = jsonDecode(File('landing/public/content/manifest.json').readAsStringSync()) as Map<String, dynamic>;
    final bytes = File('landing/public/content/${m['file']}').readAsBytesSync();
    expect((m['schema_version'], m['version'], m['sha256']), (1, 20, '${sha256.convert(bytes)}'));
    final f = (jsonDecode(utf8.decode(gzip.decode(bytes))) as Map<String, dynamic>)['files'] as Map<String, dynamic>;
    expect(f, hasLength(193));
    expect(f.values.every((x) => ((x as Map)['ayahs'] as Map).isEmpty), isTrue);
  });

  test('texts bundled with a newer app win over an old download', () async {
    await packs(2, pack(2)).refresh();
    expect(packs(2, pack(2), bundled: 5).current(), (5, ''));
  });
  test('no address, no request', () async {
    final p = ContentPacks(root: root, bundled: 1, base: '', client: MockClient((_) => throw StateError('asked')));
    expect(await p.refresh(), isNull);
  });
}
