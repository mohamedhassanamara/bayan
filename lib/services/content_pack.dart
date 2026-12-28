import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../domain/config.dart';

/// Folder of a downloaded text pack, empty when the bundled texts are used.
class PackFolder extends Notifier<String> {
  PackFolder([this._initial = '']);
  final String _initial;
  @override
  String build() => _initial;
  void use(String path) => state = path;
}

final packFolderProvider = NotifierProvider<PackFolder, String>(PackFolder.new);

/// Newer editions of the published texts without an app release. The manifest
/// names a version, one file and its SHA-256. A pack is used only when the
/// checksum matches, its schema is ours and every file names a source the pack
/// describes; until then the texts in use stay in use.
///
/// Schema 1 was the old commentary. It is refused everywhere.
class ContentPacks {
  ContentPacks({required this.root, required this.client, required this.bundled, this.base = ContentConfig.packBase});
  final Directory root;
  final http.Client client;
  final int bundled;
  final String base;

  File get _pointer => File(p.join(root.path, 'current'));

  /// Version and folder in use. An empty folder means the bundled texts.
  (int, String) current() {
    try {
      final v = int.parse(_pointer.readAsStringSync().trim());
      final dir = Directory(p.join(root.path, 'v$v'));
      // an app update can bring texts newer than the last download
      if (v > bundled && dir.existsSync()) return (v, dir.path);
    } on Object {
      // no pack yet
    }
    return (bundled, '');
  }

  /// Returns the new folder, or null when nothing changed.
  Future<String?> refresh() async {
    if (base.isEmpty) return null;
    final now = current().$1;
    final tmp = Directory(p.join(root.path, 'incoming'));
    try {
      final m = await client.get(Uri.parse('$base/${ContentConfig.manifest}')).timeout(ContentConfig.timeout);
      if (m.statusCode != 200) return null;
      final j = jsonDecode(utf8.decode(m.bodyBytes)) as Map<String, dynamic>;
      final v = j['version'] as int, file = j['file'] as String;
      if (j['schema_version'] != ContentConfig.schema || v <= now || !RegExp(r'^[\w.-]+$').hasMatch(file)) return null;
      final r = await client.get(Uri.parse('$base/$file')).timeout(ContentConfig.timeout);
      if (r.statusCode != 200 || r.bodyBytes.length > ContentConfig.maxBytes || '${sha256.convert(r.bodyBytes)}' != j['sha256']) return null;
      final pack = jsonDecode(utf8.decode(gzip.decode(r.bodyBytes))) as Map<String, dynamic>;
      final files = pack['files'] as Map<String, dynamic>;
      if (pack['schema_version'] != ContentConfig.schema || !validTextPack(files)) return null;
      if (tmp.existsSync()) tmp.deleteSync(recursive: true);
      for (final e in files.entries) {
        File(p.join(tmp.path, e.key))
          ..parent.createSync(recursive: true)
          ..writeAsStringSync(jsonEncode(e.value));
      }
      final dir = Directory(p.join(root.path, 'v$v'));
      if (dir.existsSync()) dir.deleteSync(recursive: true);
      tmp.renameSync(dir.path);
      // the pointer moves last, and in one step
      File('${_pointer.path}.new')
        ..writeAsStringSync('$v', flush: true)
        ..renameSync(_pointer.path);
      for (final d in root.listSync().whereType<Directory>()) {
        if (d.path != dir.path) d.deleteSync(recursive: true);
      }
      return dir.path;
    } on Object {
      if (tmp.existsSync()) tmp.deleteSync(recursive: true);
      return null;
    }
  }
}

/// Every file is where the app looks for it and names a described source.
bool validTextPack(Map<String, dynamic> files) {
  final about = files['sources.json'];
  if (about is! Map || about['schema_version'] != ContentConfig.schema) return false;
  final ids = {for (final s in about['sources'] as List) (s as Map)['id']};
  return files.entries.every((e) =>
      e.key == 'sources.json' || RegExp(r'^[a-z-]+(/\d{3})?\.json$').hasMatch(e.key) && e.value is Map && ids.contains((e.value as Map)['source']) && !(e.value as Map).containsKey('ayahs'));
}

/// The cards older versions downloaded. Nothing in them may be shown again.
void deleteOldCards(Directory support) {
  final old = Directory(p.join(support.path, 'content'));
  if (old.existsSync()) old.deleteSync(recursive: true);
}

Future<int> bundledContentVersion() async {
  try {
    return (jsonDecode(await rootBundle.loadString('assets/published/sources.json')) as Map<String, dynamic>)['version'] as int;
  } on Object {
    return 0;
  }
}

final contentVersionProvider = NotifierProvider<ContentVersion, int>(ContentVersion.new);

class ContentVersion extends Notifier<int> {
  @override
  int build() => 0;

  /// Uses the last good pack at once, then looks for a newer one.
  Future<void> start() async {
    final client = http.Client();
    try {
      final support = await getApplicationSupportDirectory();
      deleteOldCards(support);
      final packs = ContentPacks(root: Directory(p.join(support.path, 'texts'))..createSync(recursive: true), client: client, bundled: await bundledContentVersion());
      final (v, dir) = packs.current();
      state = v;
      if (dir.isNotEmpty) ref.read(packFolderProvider.notifier).use(dir);
      if (await packs.refresh() case final next?) {
        ref.read(packFolderProvider.notifier).use(next);
        state = packs.current().$1;
      }
    } on Object {
      // the bundled texts are always there
    } finally {
      client.close();
    }
  }
}
