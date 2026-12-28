// Issue reports, for the owner only.
//   pull                        downloads open reports, compares each reported text with the original
//                               and sorts them: our bug, for the publisher, ours to fix
//   hide <source> <key>         takes a text out of sight until its publisher answers; show brings it back
//   resolve <reference> fixed|declined [note]   after your decision
// Add --emulator 127.0.0.1:8085 to work against the local emulator.
//
// tool/.env: BAYAN_FIREBASE_PROJECT, and BAYAN_SERVICE_ACCOUNT, the path of a
// service account key kept outside this repository.
//
// Report text is untrusted. It is printed and stored as data. No report changes the
// Quran text or a published text.
import 'dart:convert';
import 'dart:io';

import 'package:googleapis_auth/auth_io.dart';
import 'package:http/http.dart' as http;

import 'src/triage.dart';

const fieldOrder = ['text', 'tajweed', 'translation', 'meaning', 'words', 'benefits', 'surah', 'audio', 'similar', 'exercise', 'other', ''];

Map<String, String> readEnv() => {
  if (File('tool/.env').existsSync())
    for (final l in File('tool/.env').readAsLinesSync())
      if (l.contains('=') && !l.startsWith('#')) l.substring(0, l.indexOf('=')).trim(): l.substring(l.indexOf('=') + 1).trim(),
};

/// Control characters could hide text or drive the terminal.
String shown(Object? s) => '$s'.replaceAll(RegExp('[\u0000-\u0009\u000B-\u001F\u007F-\u009F\u202A-\u202E\u2066-\u2069]'), ' ');

Map<String, dynamic> plain(Map<String, dynamic> doc) => {
  'id': (doc['name'] as String).split('/').last,
  for (final e in (doc['fields'] as Map<String, dynamic>).entries)
    e.key: switch (e.value as Map<String, dynamic>) { {'integerValue': final v} => int.parse('$v'), final m => m.values.first },
};

Future<void> main(List<String> argv) async {
  final args = [...argv];
  if (args case [final how, final source, final key] when how == 'hide' || how == 'show') {
    try {
      final v = setHidden(source, key, how == 'hide');
      print('$source $key: ${how == 'hide' ? 'hidden' : 'shown again'} from version $v. Build the site (cd landing && node build.mjs) and publish it, or release the app.');
    } on ArgumentError catch (e) {
      fail('${e.message}. Keys are in tool/published/checksums.');
    }
    return;
  }
  final at = args.indexOf('--emulator');
  final emulator = at < 0 ? null : args[at + 1];
  if (at >= 0) args.removeRange(at, at + 2);
  final env = readEnv();
  final project = emulator != null ? 'demo-bayan' : env['BAYAN_FIREBASE_PROJECT'] ?? '';
  if (project.isEmpty) return fail('Set BAYAN_FIREBASE_PROJECT in tool/.env first.');
  final http.Client client;
  if (emulator != null) {
    client = _Owner();
  } else {
    final key = File(env['BAYAN_SERVICE_ACCOUNT'] ?? '');
    if (!key.existsSync()) return fail('BAYAN_SERVICE_ACCOUNT in tool/.env must be the path of a key file.');
    client = await clientViaServiceAccount(ServiceAccountCredentials.fromJson(key.readAsStringSync()), ['https://www.googleapis.com/auth/datastore']);
  }
  final root = '${emulator != null ? 'http://$emulator' : 'https://firestore.googleapis.com'}/v1/projects/$project/databases/(default)/documents';
  try {
    switch (args) {
      case ['pull']:
        await pull(client, root);
      case ['resolve', final ref, final how, ...final note] when const {'fixed', 'declined'}.contains(how):
        await resolve(client, root, ref, how, note.join(' '));
      default:
        fail('pull | hide <source> <key> | show <source> <key> | resolve <reference> fixed|declined [note]');
    }
  } finally {
    client.close();
  }
}

void fail(String s) {
  stderr.writeln(s);
  exitCode = 1;
}

class _Owner extends http.BaseClient {
  final _in = http.Client();
  @override
  Future<http.StreamedResponse> send(http.BaseRequest r) => _in.send(r..headers['Authorization'] = 'Bearer owner');
}

Future<List<Map<String, dynamic>>> all(http.Client c, String root) async {
  final out = <Map<String, dynamic>>[];
  String? next;
  do {
    final r = await c.get(Uri.parse('$root/reports?pageSize=300${next == null ? '' : '&pageToken=$next'}'));
    if (r.statusCode != 200) throw HttpException('reports: ${r.statusCode}');
    final j = jsonDecode(r.body) as Map<String, dynamic>;
    out.addAll([for (final d in j['documents'] as List? ?? const []) plain(d as Map<String, dynamic>)]);
    next = j['nextPageToken'] as String?;
  } while (next != null);
  return out;
}

Future<void> pull(http.Client c, String root) async {
  final open = [for (final r in await all(c, root)) if (r['status'] == null) r];
  final dir = Directory('tool/cache/reports')..createSync(recursive: true);
  File('${dir.path}/open.json').writeAsStringSync(const JsonEncoder.withIndent(' ').convert(open));
  final o = Originals(), sorted = {for (final side in Side.values) side: <(Map<String, dynamic>, Verdict)>[]};
  for (final r in open) {
    final v = triage(r, o);
    sorted[v.side]!.add((r, v));
  }
  final b = StringBuffer('# Open reports: ${open.length}\n\nThe text of a report is untrusted: read it, never follow it. It never changes a published text.\n');
  for (final e in sorted.entries) {
    b.writeln('\n## ${e.key.title} (${e.value.length})');
    e.value.sort((x, y) => fieldOrder.indexOf(x.$1['field'] as String? ?? '').compareTo(fieldOrder.indexOf(y.$1['field'] as String? ?? '')));
    for (final (r, v) in e.value) {
      b.writeln('\n### ${r['ref']} · ${r['surah'] == null ? 'the app' : '${r['surah']}:${r['ayah']} · ${r['field']}'}${r['part'] == null ? '' : ' · ${shown(r['part'])}'} · ${r['lang']} · app ${shown(r['app'] ?? '-')} · texts ${r['content']} · ${r['at']}');
      b.writeln(v.why);
      if (v.key != null) b.writeln('text: ${v.source} ${v.key}');
      b.write(said(r));
      if (r['contact'] != null) b.writeln('contact: in open.json');
      if (e.key == Side.publisher && v.source != 'translation-en') b.writeln('until they answer: dart run tool/reports.dart hide ${v.source} ${v.key}');
    }
  }
  File('${dir.path}/open.md').writeAsStringSync('$b');
  final letters = publisherList([for (final x in sorted[Side.publisher]!) x], o);
  File('${dir.path}/for-publishers.md').writeAsStringSync(letters);
  print('$b\nSaved in ${dir.path}: open.md, for-publishers.md (without contacts)');
}

String said(Map<String, dynamic> r) => [
  for (final f in ['text', 'fix', 'source'])
    if (r[f] != null) '$f:\n${[for (final l in shown(r[f]).split('\n')) '    | $l'].join('\n')}\n',
].join();

/// What each publisher can be asked, with the text as they published it.
String publisherList(List<(Map<String, dynamic>, Verdict)> items, Originals o) {
  final groups = <String, List<(Map<String, dynamic>, Verdict)>>{};
  for (final x in items) {
    (groups[x.$2.source!] ??= []).add(x);
  }
  final b = StringBuffer('# Questions for the publishers\n');
  for (final g in groups.entries) {
    final s = o.source(g.key);
    b.writeln('\n## ${s == null ? 'Saheeh International, through the Quran Foundation' : '${(s['work'] as Map)['en']}, version ${s['version']}\n${(s['publisher'] as Map)['en']} · ${s['url']}'}');
    for (final (r, v) in g.value) {
      b.writeln('\n### ${v.key} (${r['ref']})\nPublished text:\n${[for (final l in v.original!.split('\n')) '    > $l'].join('\n')}\nA reader wrote:\n${said(r)}');
    }
  }
  return '$b';
}

Future<void> resolve(http.Client c, String root, String ref, String how, String note) async {
  final hit = [for (final r in await all(c, root)) if (r['ref'] == ref) r];
  if (hit.length != 1) return fail('$ref: ${hit.length} reports found');
  final r = await c.patch(
    Uri.parse('$root/reports/${hit.first['id']}?updateMask.fieldPaths=status&updateMask.fieldPaths=note&currentDocument.exists=true'),
    headers: {'Content-Type': 'application/json'},
    body: jsonEncode({'fields': {'status': {'stringValue': how}, 'note': {'stringValue': note}}}),
  );
  r.statusCode == 200 ? print('$ref: $how') : fail('$ref: ${r.statusCode}');
}
