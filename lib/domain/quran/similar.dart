/// Ayahs with nearly the same words, found from the Quran text alone. The app
/// shows where they differ and never says why.
library;

import 'dart:math';
import 'dart:typed_data';

import '../config.dart';
import 'letters.dart';
import 'text.dart';

enum Likeness { same, near, opening, ending, phrase }

/// Another ayah ([other], its index 0-6235) that shares [length] words with this
/// one, starting at word [from] here and [otherFrom] there. For [Likeness.near]
/// the words are compared one by one instead, see [compareWords].
class Similar {
  const Similar(this.other, this.kind, this.from, this.otherFrom, this.length);
  Similar.fromJson(List<dynamic> j) : this(j[0] as int, Likeness.values[j[1] as int], j[2] as int, j[3] as int, j[4] as int);
  final int other, from, otherFrom, length;
  final Likeness kind;
  List<int> toJson() => [other, kind.index, from, otherFrom, length];
}

/// Which words of [a] have no partner in [b], and the other way round.
({Set<int> a, Set<int> b, int shared}) compareWords(List<String> a, List<String> b) {
  final x = a.map(lettersOf).toList(), y = b.map(lettersOf).toList();
  final w = y.length + 1, t = Uint16List((x.length + 1) * w);
  for (var i = x.length - 1; i >= 0; i--) {
    for (var j = y.length - 1; j >= 0; j--) {
      t[i * w + j] = x[i] == y[j] ? t[(i + 1) * w + j + 1] + 1 : max(t[(i + 1) * w + j], t[i * w + j + 1]);
    }
  }
  final da = <int>{}, db = <int>{};
  var i = 0, j = 0;
  while (i < x.length && j < y.length) {
    if (x[i] == y[j]) {
      if (!sameReading(a[i], b[j])) {
        da.add(i);
        db.add(j);
      }
      i++;
      j++;
    } else if (t[(i + 1) * w + j] >= t[i * w + j + 1]) {
      da.add(i++);
    } else {
      db.add(j++);
    }
  }
  da.addAll([for (; i < x.length; i++) i]);
  db.addAll([for (; j < y.length; j++) j]);
  return (a: da, b: db, shared: t[0]);
}

/// Words to highlight in both ayahs: where two near-identical ayahs differ, or
/// the words right beside a shared part, where memory takes the wrong turn.
({Set<int> a, Set<int> b}) differences(Similar s, List<String> a, List<String> b) {
  if (s.kind == Likeness.same) return (a: const {}, b: const {});
  if (s.kind == Likeness.near) {
    final c = compareWords(a, b);
    return (a: c.a, b: c.b);
  }
  Set<int> beside(int from, int n) => {
    if (s.kind != Likeness.opening) for (var i = max(0, from - SimilarRules.beside); i < from; i++) i,
    if (s.kind != Likeness.ending) for (var i = from + s.length; i < min(n, from + s.length + SimilarRules.beside); i++) i,
  };
  return (a: beside(s.from, a.length), b: beside(s.otherFrom, b.length));
}

/// Similar ayahs for every ayah of [ayahs], the whole Quran in order.
List<List<Similar>> findSimilar(List<String> ayahs) {
  final ids = <String, int>{};
  final t = [for (final a in ayahs) Int32List.fromList([for (final w in coreWords(a)) ids.putIfAbsent(lettersOf(w), () => ids.length)])];
  final df = Int32List(ids.length);
  for (final a in t) {
    for (final w in a.toSet()) {
      df[w]++;
    }
  }
  final weight = [for (final n in df) log(ayahs.length / n)];
  final pairs = <int, List<int>>{};
  for (final (i, a) in t.indexed) {
    for (final p in {for (var k = 0; k + 1 < a.length; k++) a[k] * ids.length + a[k + 1]}) {
      (pairs[p] ??= []).add(i);
    }
  }
  final whole = <String, List<int>>{};
  for (final (i, a) in t.indexed) {
    (whole[a.join(' ')] ??= []).add(i);
  }

  // how often a run of words stands in the Quran, so stock phrases are left out
  final runs = <String, int>{};
  int spread(Int32List a, int from, int n) => runs.putIfAbsent(a.sublist(from, from + n).join(' '), () {
    var least = pairs[a[from] * ids.length + a[from + 1]]!;
    for (var k = from + 1; k + 1 < from + n; k++) {
      final l = pairs[a[k] * ids.length + a[k + 1]]!;
      if (l.length < least.length) least = l;
    }
    return least.where((i) {
      final b = t[i];
      outer:
      for (var j = 0; j + n <= b.length; j++) {
        for (var k = 0; k < n; k++) {
          if (b[j + k] != a[from + k]) continue outer;
        }
        return true;
      }
      return false;
    }).length;
  });

  Similar? match(int i, int j) {
    final a = t[i], b = t[j];
    var best = 0, ai = 0, bj = 0;
    // longest run and longest common order of words, in one table
    var run = Int32List(b.length + 1), lcs = Int32List(b.length + 1);
    for (var x = 1; x <= a.length; x++) {
      final r2 = Int32List(b.length + 1), l2 = Int32List(b.length + 1);
      for (var y = 1; y <= b.length; y++) {
        if (a[x - 1] == b[y - 1]) {
          r2[y] = run[y - 1] + 1;
          l2[y] = lcs[y - 1] + 1;
          if (r2[y] > best) {
            best = r2[y];
            ai = x - best;
            bj = y - best;
          }
        } else {
          l2[y] = max(lcs[y], l2[y - 1]);
        }
      }
      run = r2;
      lcs = l2;
    }
    final shared = lcs[b.length], share = 2 * shared / (a.length + b.length);
    if (shared >= SimilarRules.nearWordsLong && share >= SimilarRules.nearShareLong || shared >= SimilarRules.nearWords && share >= SimilarRules.nearShare || shared == SimilarRules.nearWords - 1 && share >= SimilarRules.nearShareShort) return Similar(j, Likeness.near, 0, 0, shared);
    var head = 0, tail = 0;
    while (head < a.length && head < b.length && a[head] == b[head]) {
      head++;
    }
    while (tail < a.length && tail < b.length && a[a.length - 1 - tail] == b[b.length - 1 - tail]) {
      tail++;
    }
    bool rare(int from, int n) => spread(a, from, n) <= SimilarRules.stock;
    if (head >= SimilarRules.edgeWords && head >= tail && rare(0, head)) return Similar(j, Likeness.opening, 0, 0, head);
    if (tail >= SimilarRules.edgeWords && rare(a.length - tail, tail)) return Similar(j, Likeness.ending, a.length - tail, b.length - tail, tail);
    if (best >= SimilarRules.phraseWords && rare(ai, best)) return Similar(j, Likeness.phrase, ai, bj, best);
    return null;
  }

  final out = <List<Similar>>[];
  for (final (i, a) in t.indexed) {
    final same = whole[a.join(' ')]!;
    final seen = <int>{};
    for (var k = 0; k + 1 < a.length; k++) {
      final l = pairs[a[k] * ids.length + a[k + 1]]!;
      if (l.length <= SimilarRules.pairLimit) seen.addAll(l);
    }
    seen.removeAll(same);
    final found = <(Similar, double)>[];
    for (final j in seen) {
      final s = match(i, j);
      if (s == null) continue;
      var score = 0.0;
      if (s.kind == Likeness.near) {
        final c = t[j].toSet();
        score = 2 * [for (final w in a) if (c.contains(w)) weight[w]].fold(0.0, (x, y) => x + y);
      } else {
        for (var k = 0; k < s.length; k++) {
          score += weight[a[s.from + k]];
        }
      }
      found.add((s, score));
    }
    found.sort((x, y) => x.$2 == y.$2 ? x.$1.other.compareTo(y.$1.other) : y.$2.compareTo(x.$2));
    out.add([for (final j in same) if (j != i) Similar(j, Likeness.same, 0, 0, a.length), for (final f in found.take(SimilarRules.most)) f.$1]);
  }
  return out;
}
