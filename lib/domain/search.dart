/// Search over the Uthmani text with everyday spelling. Used for matching
/// only: results always show the original text.
library;

final _marks = RegExp('[\u0610-\u061A\u064B-\u065F\u06D6-\u06DC\u06DF-\u06E8\u06EA-\u06ED\u0640\u200C\u200D]');

String _letters(String s) => s
    .replaceAll(_marks, '')
    .replaceAll(RegExp('[\u0623\u0625\u0622\u0671]'), '\u0627')
    .replaceAll('\u0624', '\u0648')
    .replaceAll('\u0626', '\u064A')
    .replaceAll('\u0621', '')
    .replaceAll('\u0649', '\u064A')
    .replaceAll('\u0629', '\u0647');

/// What the reader types.
String foldQuery(String s) => _letters(s.replaceAll('\u0670', '')).trim();

/// The dagger alef may be typed as alef, left out, or (after waw) replace it.
Set<String> foldWord(String w) => {
  _letters(w.replaceAll('\u0670', '')),
  _letters(w.replaceAll('\u0648\u0670', '\u0627').replaceAll('\u0649\u0670', '\u0649').replaceAll('\u0670', '\u0627')),
};

class QuranIndex {
  QuranIndex(List<String> ayahs) : _words = [for (final a in ayahs) [for (final w in a.split(' ')) if (foldWord(w).any((x) => x.isNotEmpty)) foldWord(w)]];
  final List<List<Set<String>>> _words;

  /// Indexes of ayahs that contain the words of [query] next to each other.
  List<int> arabic(String query, {int limit = 300}) {
    final q = foldQuery(query).split(RegExp(r'\s+')).where((x) => x.isNotEmpty).toList();
    if (q.isEmpty) return const [];
    final out = <int>[];
    for (var i = 0; i < _words.length && out.length < limit; i++) {
      final w = _words[i];
      for (var k = 0; k + q.length <= w.length; k++) {
        var ok = true;
        for (var j = 0; j < q.length && ok; j++) {
          // inside a phrase only the ends may be partial words
          ok = w[k + j].any((f) => q.length == 1 ? f.contains(q[0]) : (j == 0 ? f.endsWith(q[j]) : (j == q.length - 1 ? f.startsWith(q[j]) : f == q[j])));
        }
        if (ok) {
          out.add(i);
          break;
        }
      }
    }
    return out;
  }
}

/// `2:255`, `2 255` or `2.255`.
(int, int)? parseReference(String s) {
  final m = RegExp(r'^\s*(\d{1,3})\s*[:.\s]\s*(\d{1,3})\s*$').firstMatch(s);
  return m == null ? null : (int.parse(m[1]!), int.parse(m[2]!));
}

bool hasArabic(String s) => RegExp('[\u0621-\u064A]').hasMatch(s);

/// Latin text without accents, for the English translation.
String foldEnglish(String s) => s.toLowerCase().replaceAll(RegExp('[āáàâ]'), 'a').replaceAll(RegExp('[īíì]'), 'i').replaceAll(RegExp('[ūúù]'), 'u').replaceAll(RegExp('[ḥḫ]'), 'h').replaceAll('ṣ', 's').replaceAll('ṭ', 't').replaceAll('ḍ', 'd').replaceAll('ẓ', 'z').replaceAll(RegExp("[’‘ʿʾ`']"), '');
