// The commentary engine. See docs/CONTENT.md.
//   status              coverage so far
//   next                what to do next
//   passages <unit>     passages to write from
//   write <unit> [file]  merges cards in the short form (from stdin or a file)
//   check <unit>        code checks on a draft
//   packet <unit>       writes tool/cache/review/<unit>.md for a fresh reviewer
//   record <unit>       stores tool/cache/review/<unit>.json, the reviewer's answers
//   failed <unit>       what the reviewer turned down, with reasons
//   finish <unit>       ships what was accepted, writes docs/content/<unit>.md and the ledger
// A unit is 114, or 2/rub_01 for surahs before 78.
import 'dart:convert';
import 'dart:io';

import 'src/content_engine.dart';
import 'src/content_files.dart';

void main(List<String> args) {
  final q = QuranFacts('.');
  final units = allUnits(q);
  Unit unit(String s) {
    final p = s.split('/');
    final n = int.parse(p[0]);
    return units.firstWhere((u) => u.surah == n && (p.length == 1 || u.id == p[1]), orElse: () => throw ArgumentError('no unit $s'));
  }

  void ledger() {
    final j = <String, dynamic>{};
    for (final u in units) {
      if (u.draft.isEmpty) continue;
      for (final a in u.ayahs) {
        final s = u.state(a);
        if (s != 'pending') j['${u.surah}:$a'] = {'state': s, 'fields': [for (final f in u.claims(a).keys) if (u.passed(a, f)) f]};
      }
    }
    File('tool/content_ledger.json').writeAsStringSync(const JsonEncoder.withIndent(' ').convert(j));
  }

  switch (args) {
    case ['status']:
      final n = <String, int>{}, launch = <String, int>{};
      for (final u in units) {
        for (final a in u.ayahs) {
          final s = u.draft.isEmpty ? 'pending' : u.state(a);
          n[s] = (n[s] ?? 0) + 1;
          if (u.surah == 1 || u.surah >= 78) launch[s] = (launch[s] ?? 0) + 1;
        }
      }
      print('launch set: $launch\nwhole Quran: $n');
    case ['next']:
      for (final u in units) {
        final p = [for (final a in u.ayahs) if (u.draft.isEmpty || u.card(a) == null) a];
        final name = u.surah >= 78 ? '${u.surah}' : '${u.surah}/${u.id}';
        if (u.draft.isEmpty || p.isNotEmpty) return print('write $name (${u.ayahs.length} ayahs)');
        if (u.open().isNotEmpty) return print('review $name: ${u.open().length} claims waiting');
        final f = [for (final (a, f) in u.failed()) if (u.failures(a, f) < 3) '$a.$f'];
        if (f.isNotEmpty) return print('fix $name: ${f.join(', ')}');
        if (!File('docs/content/${u.key}.md').existsSync()) return print('finish $name');
      }
      print('nothing left');
    case ['passages', final s, ...]:
      final u = unit(s);
      final r = args.length > 2 ? args[2].split('-').map(int.parse).toList() : [u.from, u.to];
      for (var a = r.first; a <= r.last; a++) {
        print('\n## ${u.surah}:$a  ${[for (final (i, w) in q.words['${u.surah}:$a']!.indexed) '$i $w'].join(' | ')}');
        (u.passages['$a'] as Map).forEach((k, v) => print('[$k] $v'));
      }
    case ['write', final s, ...]:
      final u = unit(s);
      final text = args.length > 2 ? File(args[2]).readAsStringSync() : [for (String? l; (l = stdin.readLineSync(encoding: utf8)) != null;) l].join('\n');
      final bad = [...u.write(text), ...u.check()];
      print('$s: ${bad.isEmpty ? 'clean, ${u.draft.length} cards' : '${bad.length} problems\n  ${bad.join('\n  ')}'}');
      exitCode = bad.isEmpty ? 0 : 1;
    case ['check', ...final list]:
      var bad = 0;
      for (final s in list) {
        final e = unit(s).check();
        bad += e.length;
        print('$s: ${e.isEmpty ? 'clean, ${unit(s).draft.length} cards' : '${e.length} problems\n  ${e.join('\n  ')}'}');
      }
      exitCode = bad == 0 ? 0 : 1;
    case ['packet', ...final list]:
      Directory('tool/cache/review').createSync(recursive: true);
      for (final s in list) {
        final u = unit(s), e = u.check();
        if (e.isNotEmpty) throw StateError('$s does not pass the code checks: ${e.first}');
        File('tool/cache/review/${u.key}.md').writeAsStringSync(u.packet());
        final old = File('tool/cache/review/${u.key}.json');
        if (old.existsSync()) old.deleteSync();
        print('tool/cache/review/${u.key}.md: ${u.open().length} claims');
      }
    case ['record', ...final list]:
      for (final s in list) {
        final u = unit(s);
        final bad = u.record(jsonDecode(File('tool/cache/review/${u.key}.json').readAsStringSync()) as List);
        print('$s: ${bad.isEmpty ? 'recorded' : 'not usable: ${bad.join('; ')}'}\n  open: ${u.open().map((x) => '${x.$1}.${x.$2}').join(' ')}');
        for (final (a, f) in u.failed()) {
          print('  $a.$f (${u.failures(a, f)}): ${u.verdict(a, f)!['verdict']}. ${u.verdict(a, f)!['why'] ?? ''}');
        }
      }
    case ['failed', ...final list]:
      for (final s in list) {
        final u = unit(s);
        for (final (a, f) in u.failed()) {
          print('$s @$a $f (turned down ${u.failures(a, f)}x): ${u.verdict(a, f)!['verdict']}. ${u.verdict(a, f)!['why'] ?? ''}\n   EN: ${u.claims(a)[f]!['en']}\n   AR: ${u.claims(a)[f]!['ar']}');
        }
      }
    case ['finish', ...final list]:
      for (final s in list) {
        final u = unit(s);
        final n = u.export();
        u.report();
        print('$s: $n of ${u.ayahs.length} ayahs shipped');
      }
      ledger();
    default:
      print('status | next | passages | write | check | packet | record | failed | finish');
  }
}
