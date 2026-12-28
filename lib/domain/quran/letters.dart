/// Letters for comparing two spellings of the same Quran text. For matching
/// only: nothing here is ever shown.
library;

const _map = {0x671: 0x627, 0x672: 0x627, 0x670: 0x627, 0x622: 0x627, 0x623: 0x627, 0x625: 0x627, 0x649: 0x64A, 0x626: 0x64A, 0x66E: 0x64A, 0x6CC: 0x64A, 0x6D2: 0x64A, 0x624: 0x648};

/// Comparison key of a letter, null for marks.
int? letterKey(int cp) {
  if (cp == 0x670 || cp == 0x671 || cp == 0x672 || cp == 0x66e) return _map[cp];
  if ((cp >= 0x621 && cp <= 0x63f) || (cp >= 0x641 && cp <= 0x64a) || (cp >= 0x6c0 && cp <= 0x6d3)) return _map[cp] ?? cp;
  return null;
}

/// Marks and the seat of a hamza differ between editions, so neither counts.
String lettersOf(String s) => String.fromCharCodes([for (final c in s.runes) if (letterKey(c) case final k? when c != 0x621 && c != 0x670) k]);

final _vowelMarks = RegExp('[^\u0621-\u063A\u0641-\u0650\u0651\u0671]');
String _voiced(String w) => w.replaceAll(_vowelMarks, '').replaceFirstMapped(RegExp('^(.)([\u064B-\u0650]*)\u0651'), (m) => '${m[1]}${m[2]}');
final _lastVowel = RegExp('[\u064B-\u0650]\$');

/// Whether two words with the same letters are also read the same. How a word
/// joins to its neighbour (a doubled first letter, a helping vowel) is not a difference.
bool sameReading(String a, String b) {
  var x = _voiced(a), y = _voiced(b);
  if (!_lastVowel.hasMatch(x) || !_lastVowel.hasMatch(y)) {
    x = x.replaceFirst(_lastVowel, '');
    y = y.replaceFirst(_lastVowel, '');
  }
  return x == y;
}
