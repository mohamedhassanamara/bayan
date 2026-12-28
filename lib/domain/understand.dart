/// The check after reading a meaning, built by code from published texts. No
/// question is asked when its options could both be right.
library;

import 'dart:math';

import 'config.dart';
import 'published.dart';
import 'quran/letters.dart';
import 'quran/scramble.dart';

/// Whether two texts are identical or nearly so.
bool tooAlike(String a, String b) {
  final x = plainWords(a), y = plainWords(b);
  if (x == y || x.isEmpty || y.isEmpty) return true;
  final s = x.split(' ').toSet(), t = y.split(' ').toSet();
  final both = s.intersection(t).length;
  // one inside the other counts too: "Lord" and "your Lord"
  return both / min(s.length, t.length) > CheckRules.alike;
}

/// Match these words to their meanings. [shown] is the order of the meanings.
class WordMatch {
  const WordMatch(this.words, this.shown);
  final List<int> words, shown;
}

/// Null when fewer than three words of the ayah can be told apart by their meaning.
WordMatch? matchWords(List<String> words, List<String?> meanings, int seed) {
  final picked = <int>[];
  for (final i in seededShuffle([for (var i = 0; i < words.length; i++) i], seed)) {
    final m = meanings[i];
    if (m == null || plainWords(m).isEmpty || m.length > CheckRules.pairLength) continue;
    // the same word with the same or nearly the same meaning elsewhere in the ayah
    bool clash(int j) => lettersOf(words[i]) == lettersOf(words[j]) || tooAlike(m, meanings[j]!);
    if (picked.any(clash)) continue;
    picked.add(i);
    if (picked.length == CheckRules.pairs) break;
  }
  if (picked.length < CheckRules.minPairs) return null;
  picked.sort();
  var shown = seededShuffle(picked, seed + 1);
  if ('$shown' == '$picked') shown = [...shown.skip(1), shown.first];
  return WordMatch(picked, shown);
}

/// Which published meaning belongs to this ayah? Returns indexes into
/// [meanings], in the order shown, or null when no fair question exists.
/// [skip]: ayahs whose own words are the same or nearly the same.
List<int>? pickMeaning(List<String?> meanings, int right, int seed, {Set<int> skip = const {}}) {
  final mine = meanings[right];
  if (mine == null) return null;
  final others = [for (var i = 0; i < meanings.length; i++) if (i != right && meanings[i] != null && !skip.contains(i)) i];
  // texts of about the same length, so the length gives nothing away
  double off(int i) => (log(meanings[i]!.length / mine.length)).abs();
  others.sort((a, b) => off(a) == off(b) ? a.compareTo(b) : off(a).compareTo(off(b)));
  final near = seededShuffle(others.take(12).toList(), seed + 2);
  final chosen = [right];
  for (final i in [...near, ...others.skip(12)]) {
    if (chosen.any((j) => tooAlike(meanings[i]!, meanings[j]!))) continue;
    chosen.add(i);
    if (chosen.length == CheckRules.options) break;
  }
  return chosen.length < CheckRules.minOptions ? null : seededShuffle(chosen, seed + 3);
}
