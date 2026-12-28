/// Published texts, exactly as their source stores them. Only markup is turned
/// into styles for display; [visible] is what must survive that unchanged.
library;

enum RunKind { plain, term, quote, note }

class TextRun {
  const TextRun(this.text, this.kind);
  final String text;
  final RunKind kind;
}

class TextBlock {
  const TextBlock(this.runs, {this.heading = false});
  final List<TextRun> runs;
  final bool heading;
  String get text => runs.map((r) => r.text).join();
}

final _breaks = RegExp(r'<br\s*/?>|</?p>|</div>|\r\n|\r');
final _heading = RegExp(r'^\s*\*([^*\n]+)\*\s*$');
final _runs = RegExp('\u00AC([^\u00AC\u00A5]*)\u00A5|(\uFD3F[^\uFD3E]*\uFD3E|\\{[^{}\u00AC\u00A5]*\\})');
final _term = RegExp('_([^_]+)_');

final _note = RegExp('\u00AC[^\u00AC\u00A5]*\u00A5');

/// One line per paragraph; a footnote that runs over several lines stays in its paragraph.
String _open(String raw) =>
    raw.replaceAll(_breaks, '\n').replaceAll('&nbsp;', ' ').replaceAll('\uFEFF', '').replaceAllMapped(_note, (m) => m[0]!.replaceAll('\n', ' '));

/// The words a reader must see: the original without its markup. White space is
/// layout, so it is folded. Written apart from [parseText] so one can test the other.
String visible(String raw, {bool terms = false}) {
  var s = _open(raw).replaceAll('\u00AC', '').replaceAll('\u00A5', '');
  s = s.split('\n').map((l) => _heading.hasMatch(l) ? l.replaceAll('*', '') : l).join('\n');
  if (terms) s = s.replaceAll('_', '');
  return s.replaceAll(RegExp(r'\s+'), '');
}

/// [terms]: the source marks words of the ayah with underscores (Al-Mukhtasar in Arabic).
List<TextBlock> parseText(String raw, {bool terms = false}) {
  final out = <TextBlock>[];
  for (final line in _open(raw).split('\n')) {
    if (line.trim().isEmpty) continue;
    if (_heading.firstMatch(line) case final h?) {
      out.add(TextBlock([TextRun(_clean(h[1]!), RunKind.plain)], heading: true));
      continue;
    }
    final runs = <TextRun>[];
    void plain(String s) {
      if (!terms) return s.isEmpty ? null : runs.add(TextRun(_clean(s), RunKind.plain));
      var at = 0;
      for (final m in _term.allMatches(s)) {
        if (m.start > at) runs.add(TextRun(_clean(s.substring(at, m.start)), RunKind.plain));
        runs.add(TextRun(_clean(m[1]!), RunKind.term));
        at = m.end;
      }
      if (at < s.length) runs.add(TextRun(_clean(s.substring(at)).replaceAll('_', ''), RunKind.plain));
    }

    final l = line.trim();
    var at = 0;
    for (final m in _runs.allMatches(l)) {
      plain(l.substring(at, m.start));
      runs.add(m[1] != null ? TextRun(m[1]!, RunKind.note) : TextRun(_clean(m[2]!).replaceAll(terms ? '_' : '\u00AC', ''), RunKind.quote));
      at = m.end;
    }
    plain(l.substring(at));
    out.add(TextBlock([for (final r in runs) if (r.text.isNotEmpty) r]));
  }
  return out;
}

String _clean(String s) => s.replaceAll('\u00AC', '').replaceAll('\u00A5', '');

/// Letters only, for telling whether two texts are nearly the same.
String plainWords(String raw) => raw.replaceAll(RegExp('[\u064B-\u065F\u0670\u0640\u200C-\u200F]'), '').replaceAll(RegExp(r'[^\p{L}\p{N}]+', unicode: true), ' ').trim().toLowerCase();
