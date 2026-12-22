/// Commentary card model. Cards never contain verse text: quotes are written
/// as `{{ayah:S:A:from-to}}` (0-based word indexes, inclusive) and filled in
/// from the Quran text when shown.
class Bi {
  const Bi(this.en, this.ar);

  /// Shows the other language when one is missing; nothing when both are.
  static Bi? parse(Object? j) {
    if (j is! Map) return null;
    final en = j['en'], ar = j['ar'];
    final b = Bi(en is String ? en.trim() : '', ar is String ? ar.trim() : '');
    return b.en.isEmpty && b.ar.isEmpty ? null : b;
  }

  final String en, ar;
  String of(bool arabic) => arabic ? (ar.isEmpty ? en : ar) : (en.isEmpty ? ar : en);
}

class VocabNote {
  const VocabNote(this.word, this.root, this.meaning);
  final int word;
  final String? root;
  final Bi meaning;
}

class SourceRef {
  const SourceRef(this.name, this.reference);
  final Bi name;
  final String reference;
}

class CommentaryCard {
  const CommentaryCard({this.theme, this.note, this.reflection, this.action, this.prayer, this.similar, this.vocab = const [], this.sources = const []});
  factory CommentaryCard.fromJson(Map<String, dynamic> j) => CommentaryCard(
    theme: Bi.parse(j['theme']), note: Bi.parse(j['note']), reflection: Bi.parse(j['reflection']), action: Bi.parse(j['action']),
    prayer: Bi.parse(j['prayer']), similar: Bi.parse(j['similar']),
    vocab: [for (final v in j['vocab'] as List? ?? const []) if (Bi.parse(v) case final m?) VocabNote(v['w'] as int, v['root'] as String?, m)],
    sources: [for (final s in j['sources'] as List? ?? const []) if (Bi.parse(s['name']) case final n?) SourceRef(n, s['ref'] as String)],
  );
  final Bi? theme, note, reflection, action, prayer, similar;
  final List<VocabNote> vocab;
  final List<SourceRef> sources;
}

final _quote = RegExp(r'\{\{ayah:(\d+):(\d+):(\d+)-(\d+)\}\}');

class TextPart {
  const TextPart(this.text, {this.quote = false, this.surah, this.ayah});
  final String text;
  final bool quote;
  final int? surah, ayah;
}

/// Splits [s] into plain parts and quoted words resolved by [words].
/// A quote that cannot be resolved is dropped, never guessed.
List<TextPart> resolveQuotes(String s, String? Function(int surah, int ayah, int from, int to) words) {
  final out = <TextPart>[];
  var at = 0;
  for (final m in _quote.allMatches(s)) {
    if (m.start > at) out.add(TextPart(s.substring(at, m.start)));
    final su = int.parse(m[1]!), a = int.parse(m[2]!);
    if (words(su, a, int.parse(m[3]!), int.parse(m[4]!)) case final t?) out.add(TextPart(t, quote: true, surah: su, ayah: a));
    at = m.end;
  }
  if (at < s.length) out.add(TextPart(s.substring(at)));
  return out;
}
