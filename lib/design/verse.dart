import 'dart:ui' as ui;

import 'package:flutter/foundation.dart' show setEquals;
import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../data/quran.dart';
import '../domain/tajweed/tajweed.dart';
import 'tokens.dart';

TextStyle verseStyle(BuildContext context, double size, {Color? color, double height = 2.1}) =>
    TextStyle(fontFamily: 'Amiri Quran', fontSize: size, height: height, color: color ?? context.c.ink, leadingDistribution: TextLeadingDistribution.even);

/// End-of-ayah marker with its number in normal digits. Decoration, not part
/// of the text, so it is drawn and never typed into the verse.
InlineSpan ayahSign(BuildContext context, int n, double size) => WidgetSpan(
  alignment: PlaceholderAlignment.middle,
  child: Padding(
    padding: EdgeInsets.symmetric(horizontal: size * .22),
    child: ExcludeSemantics(
      child: CustomPaint(
        painter: _SignPainter(context.c.gold),
        child: SizedBox.square(
          dimension: size * 1.12,
          child: Center(
            child: Text('$n', textDirection: TextDirection.ltr, textScaler: TextScaler.noScaling, style: TextStyle(fontFamily: 'Plus Jakarta Sans', fontWeight: FontWeight.w700, height: 1, letterSpacing: 0, fontSize: size * (n > 99 ? .36 : .43), color: context.c.goldInk)),
          ),
        ),
      ),
    ),
  ),
);

class _SignPainter extends CustomPainter {
  _SignPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final r = Rect.fromCenter(center: size.center(Offset.zero), width: size.width * .74, height: size.width * .74);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * .035
      ..color = color;
    // two overlapping rounded squares: the eight-pointed rosette of a mushaf
    for (final a in [0.0, .7853981633974483]) {
      canvas
        ..save()
        ..translate(r.center.dx, r.center.dy)
        ..rotate(a)
        ..drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset.zero, width: r.width, height: r.height), Radius.circular(size.width * .1)), p)
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_SignPainter o) => o.color != color;
}

/// Quran text exactly as published. Colours and highlights are laid over it
/// by position; the characters are never touched and never move.
class VerseText extends StatefulWidget {
  const VerseText(this.text, {super.key, this.size = 30, this.spans = const [], this.underline = false, this.highlightWord, this.highlightRange, this.marks = const {}, this.covers = const {}, this.strength = 1, this.selectedSpan, this.onWordTap, this.onWordAt, this.onWordLongPress, this.onSpanTap, this.ayah, this.align = TextAlign.center, this.color});
  final String text;
  final double size;
  final List<TajweedSpan> spans;
  final bool underline;
  final int? highlightWord;

  /// Words of a chosen loop range, inclusive.
  final (int, int)? highlightRange;
  /// Words with a calm colour behind them, and words hidden under a tile.
  /// [strength] fades these colours; the text itself never changes.
  final Set<int> marks, covers;
  final double strength;
  final TajweedSpan? selectedSpan;

  /// Like [onWordTap], with the word's place on the screen. Wins over [onSpanTap].
  final void Function(int word, Rect place)? onWordAt;
  final ValueChanged<int>? onWordTap, onWordLongPress;
  final ValueChanged<TajweedSpan>? onSpanTap;
  final int? ayah;
  final TextAlign align;
  final Color? color;
  @override
  State<VerseText> createState() => _VerseTextState();
}

class _VerseTextState extends State<VerseText> {
  final _key = GlobalKey();
  Offset? _down;

  RenderParagraph? get _para {
    RenderObject? r = _key.currentContext?.findRenderObject();
    return r is RenderParagraph ? r : null;
  }

  Rect _place(int word) {
    final para = _para!, words = ayahWords(widget.text).words;
    var o = 0;
    for (var i = 0; i < word; i++) {
      o += words[i].length + 1;
    }
    final boxes = para.getBoxesForSelection(TextSelection(baseOffset: o, extentOffset: o + words[word].length));
    final r = boxes.isEmpty ? Rect.zero : boxes.map((b) => b.toRect()).reduce((a, b) => a.expandToInclude(b));
    return para.localToGlobal(r.topLeft) & r.size;
  }

  int? _wordAt(Offset p) {
    final para = _para;
    if (para == null) return null;
    final pos = para.getPositionForOffset(p).offset;
    var o = 0;
    final words = ayahWords(widget.text).words;
    for (var i = 0; i < words.length; i++) {
      if (pos <= o + words[i].length) return i;
      o += words[i].length + 1;
    }
    return words.length - 1;
  }

  /// The coloured span nearest the touch, within a comfortable distance.
  TajweedSpan? _spanAt(Offset p) {
    final para = _para;
    if (para == null) return null;
    TajweedSpan? best;
    var bd = 18.0;
    for (final s in widget.spans) {
      final (a, b) = _range(s);
      for (final box in para.getBoxesForSelection(TextSelection(baseOffset: a, extentOffset: b))) {
        final r = box.toRect();
        final dx = p.dx < r.left ? r.left - p.dx : (p.dx > r.right ? p.dx - r.right : 0.0);
        final dy = p.dy < r.top ? r.top - p.dy : (p.dy > r.bottom ? p.dy - r.bottom : 0.0);
        final d = dx + dy;
        if (d < bd) {
          bd = d;
          best = s;
        }
      }
    }
    return best;
  }

  (int, int) _range(TajweedSpan s) {
    final w = ayahWords(widget.text);
    int offset(int word, int cluster) {
      var o = 0;
      for (var i = 0; i < word; i++) {
        o += w.words[i].length + 1;
      }
      for (var g = 0; g < cluster; g++) {
        o += w.clustersByWord[word][g].length;
      }
      return o;
    }

    return (offset(s.fromWord, s.fromCluster), offset(s.toWord, s.toCluster) + w.clustersByWord[s.toWord][s.toCluster].length);
  }

  @override
  Widget build(BuildContext context) {
    final style = verseStyle(context, widget.size, color: widget.color);
    final guide = VerseScope.of(context);
    final dark = context.isDark;
    final children = <InlineSpan>[];
    if (widget.covers.isNotEmpty) {
      // a long tail or a vowel can reach past the tile: the hidden word itself is not drawn
      final words = widget.text.split(' ');
      final core = ayahWords(widget.text).words;
      if (words.length == core.length) {
        for (final (i, w) in words.indexed) {
          children.add(TextSpan(text: i == 0 ? w : ' $w', style: widget.covers.contains(i) ? const TextStyle(color: Colors.transparent) : null));
        }
      } else {
        children.add(TextSpan(text: widget.text));
      }
    } else if (widget.spans.isEmpty || guide == null) {
      children.add(TextSpan(text: widget.text));
    } else {
      final words = runsByWord(widget.text, widget.spans);
      for (var i = 0; i < words.length; i++) {
        if (i > 0) children.add(const TextSpan(text: ' '));
        for (final r in words[i]) {
          final s = r.span;
          final color = s == null ? null : guide.colors[s.category]!.reading(dark);
          children.add(TextSpan(
            text: r.text,
            style: s == null
                ? null
                : TextStyle(
                    color: color,
                    decoration: widget.underline ? TextDecoration.underline : null,
                    decorationColor: color?.withValues(alpha: .55),
                    decorationThickness: 1,
                  ),
          ));
        }
      }
    }
    if (widget.ayah != null) children.add(ayahSign(context, widget.ayah!, widget.size));
    final interactive = widget.onWordTap != null || widget.onWordAt != null || widget.onSpanTap != null || widget.onWordLongPress != null;
    return Semantics(
      attributedLabel: AttributedString(widget.text, attributes: [LocaleStringAttribute(range: TextRange(start: 0, end: widget.text.length), locale: const Locale('ar'))]),
      excludeSemantics: true,
      textDirection: TextDirection.rtl,
      child: RawGestureDetector(
        gestures: !interactive
            ? const {}
            : {
                TapGestureRecognizer: GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(TapGestureRecognizer.new, (r) {
                  r
                    ..onTapDown = ((d) => _down = d.localPosition)
                    ..onTap = () {
                      final p = _down;
                      if (p == null) return;
                      if (widget.onWordAt != null) {
                        if (_wordAt(p) case final w?) widget.onWordAt!(w, _place(w));
                        return;
                      }
                      if (widget.onSpanTap != null) {
                        if (_spanAt(p) case final s?) {
                          widget.onSpanTap!(s);
                          return;
                        }
                      }
                      if (_wordAt(p) case final w?) widget.onWordTap?.call(w);
                    };
                }),
                if (widget.onWordLongPress != null)
                  LongPressGestureRecognizer: GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(LongPressGestureRecognizer.new, (r) {
                    r.onLongPressStart = (d) {
                      if (_wordAt(d.localPosition) case final w?) widget.onWordLongPress!(w);
                    };
                  }),
              },
        child: CustomPaint(
          painter: _HighlightPainter(this, context.c.highlight, context.c.progressSoft),
          foregroundPainter: widget.covers.isEmpty ? null : _HighlightPainter(this, context.c.line, context.c.line, over: true),
          child: RichText(key: _key, textDirection: TextDirection.rtl, textAlign: widget.align, textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.4), text: TextSpan(style: style, children: children)),
        ),
      ),
    );
  }
}

class _HighlightPainter extends CustomPainter {
  _HighlightPainter(this.s, this.color, this.rangeColor, {this.over = false}) : w = s.widget;
  final bool over;
  final _VerseTextState s;
  final VerseText w;
  final Color color, rangeColor;

  void _draw(Canvas canvas, RenderParagraph para, int a, int b, Color c) {
    // boxes of one line are merged so the highlight is one calm shape
    final lines = <Rect>[];
    for (final ui.TextBox box in para.getBoxesForSelection(TextSelection(baseOffset: a, extentOffset: b))) {
      final r = box.toRect();
      final i = lines.indexWhere((l) => (l.center.dy - r.center.dy).abs() < w.size * .6);
      if (i < 0) {
        lines.add(r);
      } else {
        lines[i] = lines[i].expandToInclude(r);
      }
    }
    for (final l in lines) {
      final h = w.size * 1.72;
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: l.center.translate(0, w.size * .04), width: l.width + 6, height: h), const Radius.circular(9)), Paint()..color = c);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    final para = s._para;
    if (para == null) return;
    final words = ayahWords(w.text).words;
    int start(int k) {
      var o = 0;
      for (var i = 0; i < k; i++) {
        o += words[i].length + 1;
      }
      return o;
    }

    if (over) {
      // neighbours share one tile, so it does not tell how many words it hides
      for (final i in w.covers) {
        if (w.covers.contains(i - 1)) continue;
        var to = i;
        while (w.covers.contains(to + 1)) {
          to++;
        }
        _draw(canvas, para, start(i), start(to) + words[to].length, color);
      }
      return;
    }
    for (final i in w.marks) {
      _draw(canvas, para, start(i), start(i) + words[i].length, color.withValues(alpha: color.a * w.strength));
    }
    if (w.highlightRange case (final a, final b)) _draw(canvas, para, start(a), start(b) + words[b].length, rangeColor);
    if (w.highlightWord case final h? when h >= 0 && h < words.length) _draw(canvas, para, start(h), start(h) + words[h].length, color);
    if (w.selectedSpan case final x?) {
      final (a, b) = s._range(x);
      _draw(canvas, para, a, b, color);
    }
  }

  @override
  bool shouldRepaint(_HighlightPainter o) => o.w.highlightWord != w.highlightWord || o.w.highlightRange != w.highlightRange || !setEquals(o.w.marks, w.marks) || !setEquals(o.w.covers, w.covers) || o.w.strength != w.strength || o.w.selectedSpan != w.selectedSpan || o.color != color || o.w.text != w.text || o.w.size != w.size;
}

/// Gives verses the tajweed colours without passing them through every widget.
class VerseScope extends InheritedWidget {
  const VerseScope({super.key, required this.guide, required super.child});
  final TajweedGuide guide;
  static TajweedGuide? of(BuildContext context) => context.dependOnInheritedWidgetOfExactType<VerseScope>()?.guide;
  @override
  bool updateShouldNotify(VerseScope o) => o.guide != guide;
}
