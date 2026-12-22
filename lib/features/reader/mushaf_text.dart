import 'dart:ui' as ui;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/verse.dart';
import '../../domain/srs.dart';
import '../../domain/tajweed/tajweed.dart';

/// Several ayahs of one surah flowing as one paragraph, like a printed page.
/// The text of each ayah is untouched; highlights are painted behind it.
class MushafText extends StatefulWidget {
  const MushafText({super.key, required this.surah, required this.from, required this.texts, required this.size, this.spans, this.ayah, this.word = -1, this.selected, this.onTap, this.onLongPress});
  final int surah, from;
  final List<String> texts;
  final double size;

  /// Spans of the whole surah, by ayah - 1.
  final List<List<TajweedSpan>>? spans;
  final int? ayah, selected;
  final int word;
  final void Function(AyahRef r)? onTap;
  final void Function(AyahRef r, int word)? onLongPress;

  static const lineHeight = 2.0;

  /// Height at [size], for fitting a page to the screen.
  static double measure(BuildContext context, List<String> texts, double size, double width) {
    final p = TextPainter(
      textDirection: TextDirection.rtl, textAlign: TextAlign.justify,
      text: TextSpan(style: verseStyle(context, size, height: lineHeight), children: [for (final t in texts) ...[TextSpan(text: t), const WidgetSpan(child: SizedBox()), const TextSpan(text: ' ')]]),
    )..setPlaceholderDimensions([for (final _ in texts) PlaceholderDimensions(size: Size(size * 1.56, size * 1.12), alignment: PlaceholderAlignment.middle)]);
    p.layout(maxWidth: width);
    final h = p.height;
    p.dispose();
    return h;
  }

  @override
  State<MushafText> createState() => _MushafTextState();
}

class _MushafTextState extends State<MushafText> {
  final _key = GlobalKey();
  Offset? _down;
  RenderParagraph? get _para => _key.currentContext?.findRenderObject() as RenderParagraph?;

  /// Start of ayah [i] in the paragraph: text, one placeholder, one space each.
  int _start(int i) {
    var o = 0;
    for (var k = 0; k < i; k++) {
      o += widget.texts[k].length + 2;
    }
    return o;
  }

  (AyahRef, int)? _at(Offset p) {
    final para = _para;
    if (para == null) return null;
    final pos = para.getPositionForOffset(p).offset;
    var o = 0;
    for (var i = 0; i < widget.texts.length; i++) {
      final t = widget.texts[i];
      if (pos <= o + t.length + 1 || i == widget.texts.length - 1) {
        var w = 0, x = o;
        final words = ayahWords(t).words;
        while (w < words.length - 1 && pos > x + words[w].length) {
          x += words[w].length + 1;
          w++;
        }
        return ((surah: widget.surah, ayah: widget.from + i), w);
      }
      o += t.length + 2;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final guide = VerseScope.of(context);
    final dark = context.c.page.computeLuminance() < .3;
    final children = <InlineSpan>[];
    for (var i = 0; i < widget.texts.length; i++) {
      final t = widget.texts[i];
      final spans = widget.spans?[widget.from + i - 1] ?? const <TajweedSpan>[];
      final n = widget.from + i;
      if (spans.isEmpty || guide == null) {
        children.add(TextSpan(text: t, semanticsLabel: t));
      } else {
        final words = runsByWord(t, spans);
        for (var w = 0; w < words.length; w++) {
          if (w > 0) children.add(const TextSpan(text: ' '));
          for (final r in words[w]) {
            children.add(TextSpan(text: r.text, style: r.span == null ? null : TextStyle(color: guide.colors[r.span!.category]!.reading(dark))));
          }
        }
      }
      children
        ..add(ayahSign(context, n, widget.size))
        ..add(const TextSpan(text: ' '));
    }
    return RawGestureDetector(
      gestures: {
        TapGestureRecognizer: GestureRecognizerFactoryWithHandlers<TapGestureRecognizer>(TapGestureRecognizer.new, (r) {
          r
            ..onTapDown = ((d) => _down = d.localPosition)
            ..onTap = () {
              if (_at(_down!) case (final a, _)) widget.onTap?.call(a);
            };
        }),
        LongPressGestureRecognizer: GestureRecognizerFactoryWithHandlers<LongPressGestureRecognizer>(LongPressGestureRecognizer.new, (r) {
          r.onLongPressStart = (d) {
            if (_at(d.localPosition) case (final a, final w)) widget.onLongPress?.call(a, w);
          };
        }),
      },
      child: Semantics(
        attributedLabel: () {
          final all = [for (var i = 0; i < widget.texts.length; i++) '${widget.texts[i]} ${widget.from + i}.'].join(' ');
          return AttributedString(all, attributes: [LocaleStringAttribute(range: TextRange(start: 0, end: all.length), locale: const Locale('ar'))]);
        }(),
        textDirection: TextDirection.rtl, excludeSemantics: true,
        child: CustomPaint(
          painter: _Highlight(this, context.c.highlight, context.c.progressSoft),
          child: RichText(key: _key, textDirection: TextDirection.rtl, textAlign: TextAlign.justify, text: TextSpan(style: verseStyle(context, widget.size, height: MushafText.lineHeight), children: children)),
        ),
      ),
    );
  }
}

class _Highlight extends CustomPainter {
  _Highlight(this.s, this.wordColor, this.ayahColor) : w = s.widget;
  final _MushafTextState s;
  final MushafText w;
  final Color wordColor, ayahColor;

  void _draw(Canvas canvas, int a, int b, Color c, double pad) {
    final lines = <Rect>[];
    for (final ui.TextBox box in s._para!.getBoxesForSelection(TextSelection(baseOffset: a, extentOffset: b))) {
      final r = box.toRect();
      final i = lines.indexWhere((l) => (l.center.dy - r.center.dy).abs() < w.size * .6);
      i < 0 ? lines.add(r) : lines[i] = lines[i].expandToInclude(r);
    }
    for (final l in lines) {
      canvas.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: l.center, width: l.width + pad, height: w.size * 1.7), const Radius.circular(8)), Paint()..color = c);
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    if (s._para == null) return;
    for (final n in {w.selected, w.ayah}) {
      if (n == null || n < w.from || n >= w.from + w.texts.length) continue;
      final i = n - w.from, o = s._start(i);
      _draw(canvas, o, o + w.texts[i].length, ayahColor, 6);
      final words = ayahWords(w.texts[i]).words;
      if (n == w.ayah && w.word >= 0 && w.word < words.length) {
        var x = o;
        for (var k = 0; k < w.word; k++) {
          x += words[k].length + 1;
        }
        _draw(canvas, x, x + words[w.word].length, wordColor, 4);
      }
    }
  }

  @override
  bool shouldRepaint(_Highlight o) => o.w.ayah != w.ayah || o.w.word != w.word || o.w.selected != w.selected || o.wordColor != wordColor || o.w.size != w.size;
}
