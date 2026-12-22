// Builds a content pack from assets/commentary into landing/public/content.
//   dart run tool/build_pack.dart          same version as bundled
//   dart run tool/build_pack.dart --bump   next version (after accepted changes)
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';

import 'src/content_files.dart';

void main(List<String> args) {
  final q = QuranFacts('.');
  final bad = [for (final e in checkContentFolder(q, 'assets/commentary').entries) for (final x in e.value) '${e.key}: $x'];
  if (bad.isNotEmpty) {
    stderr.writeln('Not built:\n${bad.join('\n')}');
    exit(1);
  }
  final vf = File('assets/commentary/version.json');
  var v = vf.existsSync() ? (jsonDecode(vf.readAsStringSync()) as Map)['version'] as int : 1;
  if (args.contains('--bump')) v++;
  vf.writeAsStringSync('{"version":$v}\n');
  final names = [for (final f in Directory('assets/commentary').listSync(recursive: true).whereType<File>()) if (f.path.endsWith('.json') && !f.path.endsWith('version.json') && !f.path.endsWith('/000.json')) f.path.substring('assets/commentary/'.length)]..sort();
  final bytes = gzip.encode(utf8.encode(jsonEncode({'schema_version': schemaVersion, 'version': v, 'files': {for (final n in names) n: jsonDecode(File('assets/commentary/$n').readAsStringSync())}})));
  final out = Directory('landing/public/content')..createSync(recursive: true);
  for (final f in out.listSync().whereType<File>()) {
    if (RegExp(r'pack-\d+\.json\.gz$').hasMatch(f.path)) f.deleteSync();
  }
  final name = 'pack-$v.json.gz';
  File('${out.path}/$name').writeAsBytesSync(bytes);
  File('${out.path}/manifest.json').writeAsStringSync('${const JsonEncoder.withIndent(' ').convert({'schema_version': schemaVersion, 'version': v, 'file': name, 'sha256': '${sha256.convert(bytes)}', 'files': names.length})}\n');
  print('pack $v: ${names.length} files, ${bytes.length ~/ 1024} KB');
}
