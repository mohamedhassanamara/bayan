import '../quran/scramble.dart';
import '../quran/text.dart';

enum TajweedCategory { madd6, madd45, maddPermitted, maddNatural, ghunna, silent, tafkheemRaa, qalqalah }

const sourceClassToCategory = <String, TajweedCategory>{
  'm': TajweedCategory.madd6,
  'o': TajweedCategory.madd45,
  'p': TajweedCategory.maddPermitted,
  'n': TajweedCategory.maddNatural,
  'g': TajweedCategory.ghunna,
  'f': TajweedCategory.ghunna,
  'c': TajweedCategory.ghunna,
  'a': TajweedCategory.ghunna,
  'w': TajweedCategory.ghunna,
  'i': TajweedCategory.ghunna,
  'u': TajweedCategory.silent,
  'd': TajweedCategory.silent,
  'b': TajweedCategory.silent,
  's': TajweedCategory.silent,
  'l': TajweedCategory.silent,
  'h': TajweedCategory.silent,
  'q': TajweedCategory.qalqalah,
};

/// Coloured range by index: inclusive (word, cluster) positions.
class TajweedSpan {
  const TajweedSpan(this.cls, this.fromWord, this.fromCluster, this.toWord, this.toCluster);

  /// Compact storage form: `[class, fw, fc, tw, tc]`.
  factory TajweedSpan.fromJson(List<dynamic> j) => TajweedSpan(j[0] as String, j[1] as int, j[2] as int, j[3] as int, j[4] as int);
  final String cls;
  final int fromWord, fromCluster, toWord, toCluster;
  TajweedCategory get category => sourceClassToCategory[cls]!;
  List<dynamic> toJson() => [cls, fromWord, fromCluster, toWord, toCluster];

  bool covers(int w, int g) =>
      (w > fromWord || (w == fromWord && g >= fromCluster)) && (w < toWord || (w == toWord && g <= toCluster));

  @override
  bool operator ==(Object other) =>
      other is TajweedSpan && other.cls == cls && other.fromWord == fromWord && other.fromCluster == fromCluster && other.toWord == toWord && other.toCluster == toCluster;
  @override
  int get hashCode => Object.hash(cls, fromWord, fromCluster, toWord, toCluster);
}

/// A run of source text, coloured or not. Joining all runs rebuilds the text.
class TextRun {
  const TextRun(this.text, [this.span]);
  final String text;
  final TajweedSpan? span;
}

/// Runs grouped per word. A span that crosses words is cut at the space, so
/// joining the words with a space gives the source text.
List<List<TextRun>> runsByWord(String text, List<TajweedSpan> spans) {
  final a = AyahWords(text);
  return [
    for (var w = 0; w < a.words.length; w++) _wordRuns(a.clustersByWord[w], w, spans),
  ];
}

List<TextRun> _wordRuns(List<String> cs, int w, List<TajweedSpan> spans) {
  final here = [for (final s in spans) if (s.fromWord <= w && s.toWord >= w) s];
  if (here.isEmpty) return [TextRun(cs.join())];
  final out = <TextRun>[];
  final buf = StringBuffer();
  TajweedSpan? cur;
  void flush() {
    if (buf.isEmpty) return;
    out.add(TextRun(buf.toString(), cur));
    buf.clear();
  }

  for (var g = 0; g < cs.length; g++) {
    TajweedSpan? s;
    for (final x in here) {
      if (x.covers(w, g)) {
        s = x;
        break;
      }
    }
    if (s != cur) {
      flush();
      cur = s;
    }
    buf.write(cs[g]);
  }
  flush();
  return out;
}

/// Categories present in an ayah, most frequent first, "silent" last.
List<TajweedCategory> tajweedLegend(List<TajweedSpan> spans) {
  final n = <TajweedCategory, int>{};
  for (final s in spans) {
    n[s.category] = (n[s.category] ?? 0) + 1;
  }
  int rank(TajweedCategory c) => (c == TajweedCategory.silent ? 1000 : 0) - n[c]!;
  return n.keys.toList()..sort((a, b) => rank(a) != rank(b) ? rank(a) - rank(b) : a.index - b.index);
}

/// Most frequent category of an ayah. "Silent" is in nearly every ayah, so it
/// only wins when nothing else is tagged.
({TajweedCategory category, String cls, int count})? tajweedFocus(List<TajweedSpan> spans) {
  if (spans.isEmpty) return null;
  final byCat = <TajweedCategory, Map<String, int>>{};
  for (final s in spans) {
    final m = byCat.putIfAbsent(s.category, () => {});
    m[s.cls] = (m[s.cls] ?? 0) + 1;
  }
  int total(TajweedCategory c) => byCat[c]!.values.fold(0, (a, b) => a + b);
  final cats = byCat.keys.toList()
    ..sort((a, b) {
      final sa = a == TajweedCategory.silent ? 1 : 0, sb = b == TajweedCategory.silent ? 1 : 0;
      if (sa != sb) return sa - sb;
      final d = total(b) - total(a);
      return d != 0 ? d : a.name.compareTo(b.name);
    });
  final c = cats.first;
  final cls = (byCat[c]!.entries.toList()..sort((a, b) => b.value != a.value ? b.value - a.value : a.key.compareTo(b.key))).first.key;
  return (category: c, cls: cls, count: total(c));
}

/// The right class plus three deterministic distractors.
List<String> makeOptions(String answer, List<String> pool, int seed) {
  final others = seededShuffle([for (final c in pool) if (c != answer) c], seed).take(3).toList();
  return seededShuffle([answer, ...others], seed + 1);
}

const _qalqalahLetters = {0x0642, 0x0637, 0x0628, 0x062C, 0x062F};
final _vowels = RegExp('[\u064B-\u0650]');

/// Qalqalah letters that carry a vowel, so they certainly do not echo.
/// Untagged letters with a sukun are left out: the data does not decide them.
List<(int, int)> qalqalahNegatives(String text, List<TajweedSpan> spans) {
  final a = AyahWords(text);
  return [
    for (var w = 0; w < a.words.length; w++)
      for (var g = 0; g < a.clustersByWord[w].length; g++)
        if (_qalqalahLetters.contains(a.clustersByWord[w][g].codeUnitAt(0)) &&
            _vowels.hasMatch(a.clustersByWord[w][g]) &&
            !a.clustersByWord[w][g].contains('\u0651') &&
            !spans.any((s) => s.cls == 'q' && s.covers(w, g)))
          (w, g),
  ];
}
