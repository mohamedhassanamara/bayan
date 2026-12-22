/// Parser for the alquran.cloud `quran-tajweed` markup: `[h:12[x]`.
/// Strict: bad data throws, so it can never render silently wrong.
class RawSpan {
  const RawSpan(this.code, this.start, this.end);
  final String code;
  final int start;
  final int end;
}

class ParsedMarkup {
  const ParsedMarkup(this.plain, this.spans);
  final String plain;
  final List<RawSpan> spans;
}

final _open = RegExp(r'\[([a-z])(?::(\d+))?\[');

ParsedMarkup parseTaggedText(String tagged) {
  final plain = StringBuffer();
  final spans = <RawSpan>[];
  final stack = <(String, int)>[];
  var i = 0;
  while (i < tagged.length) {
    final ch = tagged[i];
    if (ch == '[') {
      final m = _open.matchAsPrefix(tagged, i);
      if (m == null) throw FormatException('Bad tag opening', tagged, i);
      i = m.end;
      stack.add((m[1]!, plain.length));
    } else if (ch == ']') {
      if (stack.isEmpty) throw FormatException('Unmatched ]', tagged, i);
      final (code, start) = stack.removeLast();
      if (plain.length == start) throw FormatException('Empty tag $code', tagged, i);
      spans.add(RawSpan(code, start, plain.length));
      i++;
    } else {
      plain.write(ch);
      i++;
    }
  }
  if (stack.isNotEmpty) throw FormatException('Unclosed tag ${stack.last.$1}', tagged);
  final idx = List.generate(spans.length, (i) => i)
    ..sort((a, b) {
      final x = spans[a], y = spans[b];
      return x.start != y.start ? x.start - y.start : (x.end != y.end ? y.end - x.end : a - b);
    });
  return ParsedMarkup(plain.toString(), [for (final k in idx) spans[k]]);
}
