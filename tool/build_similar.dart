/// dart run tool/build_similar.dart
/// Finds the similar ayahs from the bundled Quran text and writes assets/similar/.
library;

import 'dart:convert';
import 'dart:io';

import 'package:bayan/domain/quran/similar.dart';

void main() {
  final surahs = [for (final s in (jsonDecode(File('assets/quran/quran.json').readAsStringSync()) as Map)['surahs'] as List) ((s as Map)['ayahs'] as List).cast<String>()];
  final all = findSimilar([for (final s in surahs) ...s]);
  var i = 0;
  Directory('assets/similar').createSync(recursive: true);
  for (final (n, s) in surahs.indexed) {
    File('assets/similar/${'${n + 1}'.padLeft(3, '0')}.json').writeAsStringSync(jsonEncode([for (final _ in s) all[i++]]));
  }
  final kinds = <Likeness, int>{};
  for (final l in all) {
    for (final k in l.map((x) => x.kind).toSet()) {
      kinds[k] = (kinds[k] ?? 0) + 1;
    }
  }
  print('${all.where((l) => l.isNotEmpty).length} of 6236 ayahs have similar ones: ${kinds.entries.map((e) => '${e.key.name} ${e.value}').join(', ')}');
}
