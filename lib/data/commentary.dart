import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/commentary.dart';
import '../domain/config.dart';
import 'quran.dart';

/// Folder of a downloaded content pack, empty when the bundled one is used.
class PackFolder extends Notifier<String> {
  PackFolder([this._initial = '']);
  final String _initial;
  @override
  String build() => _initial;
  void use(String path) => state = path;
}

final packFolderProvider = NotifierProvider<PackFolder, String>(PackFolder.new);

String commentaryPath(int surah, String unit) {
  final n = surah.toString().padLeft(3, '0');
  return surah >= UnitRules.cutoffSurah ? '$n.json' : '$n/$unit.json';
}

typedef UnitKey = ({int surah, String unit});

/// Cards of one unit by ayah. The downloaded pack wins; anything wrong with it
/// falls back to the bundled content. No file means no cards, not an error.
final cardsProvider = FutureProvider.family<Map<int, CommentaryCard>, UnitKey>((ref, k) async {
  final path = commentaryPath(k.surah, k.unit);
  final pack = ref.watch(packFolderProvider);
  Map<int, CommentaryCard> parse(String s) {
    final j = jsonDecode(s) as Map<String, dynamic>;
    // a pack made for a newer app is left alone
    if (j['schema_version'] != 1) throw FormatException('schema ${j['schema_version']}');
    return {for (final e in (j['ayahs'] as Map<String, dynamic>).entries) int.parse(e.key): CommentaryCard.fromJson(e.value as Map<String, dynamic>)};
  }
  if (pack.isNotEmpty) {
    try {
      final f = File('$pack/$path');
      if (f.existsSync()) return parse(await f.readAsString());
    } on Object catch (e) {
      debugPrint('content pack: $e');
    }
  }
  try {
    return parse(await rootBundle.loadString('assets/commentary/$path', cache: false));
  } on FlutterError {
    return const {};
  }
});

final cardProvider = Provider.family<AsyncValue<CommentaryCard?>, ({int surah, int ayah})>((ref, r) {
  final u = ref.watch(quranProvider).surah(r.surah).unitOf(r.ayah);
  return ref.watch(cardsProvider((surah: r.surah, unit: u.id))).whenData((m) => m[r.ayah]);
});
