/// Aligns the tajweed edition (different orthography) to the Tanzil text by
/// letters only, and re-expresses its tags as (word, cluster) positions.
library;

import 'dart:typed_data';

import 'package:bayan/domain/quran/markup.dart';
import 'package:bayan/domain/quran/text.dart';
import 'package:bayan/domain/tajweed/tajweed.dart';

const _map = {0x671: 0x627, 0x672: 0x627, 0x670: 0x627, 0x622: 0x627, 0x623: 0x627, 0x625: 0x627, 0x649: 0x64A, 0x626: 0x64A, 0x66E: 0x64A, 0x6CC: 0x64A, 0x6D2: 0x64A, 0x624: 0x648};

/// Comparison key of a letter, null for marks.
int? letterKey(int cp) {
  if (cp == 0x670 || cp == 0x671 || cp == 0x672 || cp == 0x66e) return _map[cp];
  if ((cp >= 0x621 && cp <= 0x63f) || (cp >= 0x641 && cp <= 0x64a) || (cp >= 0x6c0 && cp <= 0x6d3)) return _map[cp] ?? cp;
  return null;
}

List<(int key, int idx)> _items(String s) => [
  for (var i = 0; i < s.length; i++)
    if (letterKey(s.codeUnitAt(i)) case final k?) (k, i),
];

(Int32List, bool) _lcs(List<int> a, List<int> b) {
  final map = Int32List(a.length)..fillRange(0, a.length, -1);
  var equal = a.length == b.length;
  for (var i = 0; equal && i < a.length; i++) {
    equal = a[i] == b[i];
  }
  if (equal) {
    for (var i = 0; i < a.length; i++) {
      map[i] = i;
    }
    return (map, true);
  }
  final n = a.length, m = b.length, w = m + 1;
  final dp = Uint16List((n + 1) * w);
  for (var i = n - 1; i >= 0; i--) {
    for (var j = m - 1; j >= 0; j--) {
      final x = dp[(i + 1) * w + j], y = dp[i * w + j + 1];
      dp[i * w + j] = a[i] == b[j] ? dp[(i + 1) * w + j + 1] + 1 : (x > y ? x : y);
    }
  }
  var i = 0, j = 0;
  while (i < n && j < m) {
    if (a[i] == b[j]) {
      map[i++] = j++;
    } else if (dp[(i + 1) * w + j] >= dp[i * w + j + 1]) {
      i++;
    } else {
      j++;
    }
  }
  return (map, false);
}

({List<TajweedSpan> spans, bool exact, int dropped}) alignSpans(ParsedMarkup src, String text) {
  final a = AyahWords(text);
  if (a.words.join(' ') != text) throw StateError('words do not rejoin');
  final flat = <(int, int)>[];
  final clusterAt = Int32List(text.length)..fillRange(0, text.length, -1);
  var off = 0;
  for (var w = 0; w < a.words.length; w++) {
    for (var g = 0; g < a.clustersByWord[w].length; g++) {
      final c = a.clustersByWord[w][g];
      if (!c.startsWith(' ')) {
        for (var k = 0; k < c.length; k++) {
          clusterAt[off + k] = flat.length;
        }
        flat.add((w, g));
      }
      off += c.length;
    }
    off += 1;
  }
  final si = _items(src.plain), ti = _items(text);
  final (map, equal) = _lcs([for (final x in si) x.$1], [for (final x in ti) x.$1]);
  final winner = Int32List(flat.length)..fillRange(0, flat.length, -1);
  final kept = <RawSpan>[];
  var dropped = 0;
  for (final sp in src.spans) {
    if (!sourceClassToCategory.containsKey(sp.code)) {
      dropped++;
      continue;
    }
    final inRange = [for (var i = 0; i < si.length; i++) if (si[i].$2 >= sp.start && si[i].$2 < sp.end) i];
    var mapped = [for (final i in inRange) if (map[i] >= 0) map[i]];
    if (inRange.isEmpty) {
      // marks only: attach to the letter that owns them
      final prev = si.where((x) => x.$2 < sp.start).length - 1;
      mapped = prev >= 0 && map[prev] >= 0 ? [map[prev]] : [];
    }
    if (mapped.isEmpty) {
      dropped++;
      continue;
    }
    final cl = [for (final j in mapped) clusterAt[ti[j].$2]]..sort();
    for (var c = cl.first; c <= cl.last; c++) {
      winner[c] = kept.length; // inner spans come later and win
    }
    kept.add(sp);
  }
  final spans = <TajweedSpan>[];
  for (var c = 0; c < flat.length;) {
    final wi = winner[c];
    if (wi < 0) {
      c++;
      continue;
    }
    var e = c;
    while (e + 1 < flat.length && winner[e + 1] == wi) {
      e++;
    }
    spans.add(TajweedSpan(kept[wi].code, flat[c].$1, flat[c].$2, flat[e].$1, flat[e].$2));
    c = e + 1;
  }
  return (spans: spans, exact: equal, dropped: dropped);
}
