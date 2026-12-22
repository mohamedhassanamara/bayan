/// Pure helpers over Quranic text. Nothing here produces Quranic characters:
/// every function returns substrings of its input, so joining the output
/// rebuilds the source exactly.
library;

final _waqf = RegExp('[\u06D6-\u06DC]');
final _hasLetter = RegExp('[\u0621-\u063F\u0641-\u064A\u066E-\u06D3\u06FA-\u06FF]');

/// Splits on spaces. A token without any letter (pause or sajdah sign)
/// attaches to the preceding word with its separator, so
/// `splitWords(t).join(' ') == t`.
List<String> splitWords(String text) {
  final out = <String>[];
  for (final tok in text.split(' ')) {
    if (tok.isEmpty) {
      if (out.isNotEmpty) out[out.length - 1] += ' ';
      continue;
    }
    if (out.isNotEmpty && !_hasLetter.hasMatch(tok)) {
      out[out.length - 1] += ' $tok';
    } else {
      out.add(tok);
    }
  }
  return out;
}

bool hasWaqf(String s) => _waqf.hasMatch(s);

/// End index of the word itself, before an attached pause or sajdah sign.
/// Tiles show `word.substring(0, coreLength(word))`.
int coreLength(String word) {
  final i = word.indexOf(' ');
  return i < 0 ? word.length : i;
}

/// Words without their attached pause or sajdah signs (for tiles and tests).
List<String> coreWords(String text) => [for (final w in splitWords(text)) w.substring(0, coreLength(w))];

bool isCombining(int cp) =>
    (cp >= 0x064b && cp <= 0x065f) ||
    cp == 0x0670 ||
    (cp >= 0x06d6 && cp <= 0x06ed) ||
    cp == 0x200c ||
    cp == 0x200d ||
    (cp >= 0x0610 && cp <= 0x061a);

/// One base character plus its marks. Own rule, independent of the platform's
/// grapheme tables, so stored indexes never shift.
List<String> clusters(String s) {
  final out = <String>[];
  for (final cp in s.runes) {
    final ch = String.fromCharCode(cp);
    if (out.isNotEmpty && isCombining(cp)) {
      out[out.length - 1] += ch;
    } else {
      out.add(ch);
    }
  }
  return out;
}

class AyahWords {
  AyahWords(this.text) : words = splitWords(text) {
    clustersByWord = [for (final w in words) clusters(w)];
  }
  final String text;
  final List<String> words;
  late final List<List<String>> clustersByWord;
}

/// Removes the basmala prefix; null when the text does not start with it.
String? stripBasmala(String text, String basmala) => text.startsWith('$basmala ') ? text.substring(basmala.length + 1) : null;

/// Words [from]..[to] inclusive joined with single spaces, null out of range.
String? sliceWords(List<String> words, int from, int to) =>
    (from < 0 || to < from || to >= words.length) ? null : words.sublist(from, to + 1).join(' ');
