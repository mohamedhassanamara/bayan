import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/orchard.dart';
import 'tokens.dart';

/// Colours of the olive tree, the same in the Garden, the path and rewards.
class GroveColors {
  const GroveColors(this.bark, this.leafDark, this.leaf, this.leafLight, this.bud, this.olive, this.gold);
  final Color bark, leafDark, leaf, leafLight, bud, olive, gold;
  static const day = GroveColors(Color(0xFF6B5A43), Color(0xFF3F6B4A), Color(0xFF5B8A60), Color(0xFF86AC78), Color(0xFFDCE6C4), Color(0xFF9DB35C), Color(0xFFE0A72E));
  static const night = GroveColors(Color(0xFF54483A), Color(0xFF27493A), Color(0xFF376650), Color(0xFF4F8465), Color(0xFF9FB59A), Color(0xFF9DB35C), Color(0xFFEDBB4B));
  static GroveColors lerp(double night) {
    Color l(Color a, Color b) => Color.lerp(a, b, night)!;
    const a = day, b = GroveColors.night;
    return GroveColors(l(a.bark, b.bark), l(a.leafDark, b.leafDark), l(a.leaf, b.leaf), l(a.leafLight, b.leafLight), l(a.bud, b.bud), l(a.olive, b.olive), l(a.gold, b.gold));
  }
}

/// One olive tree. Foliage grows and olives fill smoothly when progress
/// changes; olives listed in [blooming] swell once.
class TreeView extends StatefulWidget {
  const TreeView({super.key, required this.surah, required this.slots, required this.states, this.blooming = const {}, this.sway = true, this.night = 0, this.onOlive, this.selected, this.simple = false});
  final int surah;
  final List<OliveSlot> slots;
  final List<SlotState> states;
  final Set<int> blooming;
  final bool sway;
  final double night;
  final void Function(int index)? onOlive;
  final int? selected;

  /// Small trees leave out leaf detail.
  final bool simple;
  @override
  State<TreeView> createState() => _TreeViewState();
}

class _TreeViewState extends State<TreeView> with TickerProviderStateMixin {
  final _t = ValueNotifier<double>(0);
  Ticker? _ticker;
  late final _bloom = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void initState() {
    super.initState();
    if (widget.blooming.isNotEmpty) _bloom.forward();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final run = widget.sway && !context.reduceMotion;
    if (run && _ticker == null) {
      _ticker = createTicker((d) {
        final t = d.inMilliseconds / 1000;
        if (t - _t.value >= .04) _t.value = t;
      })..start();
    } else if (!run) {
      _ticker?.dispose();
      _ticker = null;
    }
  }

  @override
  void didUpdateWidget(TreeView old) {
    super.didUpdateWidget(old);
    if (widget.blooming.isNotEmpty && widget.blooming != old.blooming) _bloom.forward(from: 0);
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _bloom.dispose();
    _t.dispose();
    super.dispose();
  }

  double get _mastery {
    var m = 0.0, total = 0;
    for (final s in widget.states) {
      m += s.mastered + (s.learned - s.mastered) * .45 + math.max(0, s.understood - s.learned) * .15;
      total += s.total;
    }
    return total == 0 ? 0 : m / total;
  }

  int? _hit(Offset p, Size size) {
    final k = math.min(size.width / treeW, size.height / treeH);
    final o = Offset((size.width - treeW * k) / 2, size.height - treeH * k);
    final q = (p - o) / k;
    int? best;
    var bd = math.max(20.0 / k, oliveRadius(widget.slots.length) * 1.5);
    for (var i = 0; i < widget.slots.length; i++) {
      final (x, y) = olivePosition(widget.surah, i, widget.slots.length);
      final d = (q - Offset(x, y)).distance;
      if (d < bd) {
        bd = d;
        best = i;
      }
    }
    return best;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true, // the list under the tree says the same in words
      onTapUp: widget.onOlive == null
          ? null
          : (d) {
              final i = _hit(d.localPosition, box.biggest);
              if (i != null) widget.onOlive!(i);
            },
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: _mastery),
        duration: context.motion(const Duration(milliseconds: 900)),
        curve: Curves.easeOutCubic,
        builder: (_, m, _) => CustomPaint(
          size: Size.infinite,
          painter: TreePainter(surah: widget.surah, mastery: m, slots: widget.slots, states: widget.states, blooming: widget.blooming, bloom: _bloom, time: _t, colors: GroveColors.lerp(widget.night), selected: widget.selected, simple: widget.simple),
        ),
      ),
    ),
  );
}

class TreePainter extends CustomPainter {
  TreePainter({required this.surah, required this.mastery, required this.slots, required this.states, required this.colors, this.blooming = const {}, this.bloom, this.time, this.selected, this.simple = false})
    : super(repaint: Listenable.merge([bloom, time]));
  final int surah;
  final double mastery;
  final List<OliveSlot> slots;
  final List<SlotState> states;
  final GroveColors colors;
  final Set<int> blooming;
  final Animation<double>? bloom;
  final ValueNotifier<double>? time;
  final int? selected;
  final bool simple;

  @override
  void paint(Canvas canvas, Size size) {
    final k = math.min(size.width / treeW, size.height / treeH);
    canvas
      ..save()
      ..translate((size.width - treeW * k) / 2, size.height - treeH * k)
      ..scale(k);
    final lean = trunkLean(surah);
    final sway = math.sin((time?.value ?? 0) * .8 + treePhase(surah)) * 1.6;
    canvas.drawOval(Rect.fromCenter(center: const Offset(120, 262), width: 120, height: 12), Paint()..color = colors.leafDark.withValues(alpha: .18));
    _trunk(canvas, lean);
    canvas.translate(sway, 0);
    _leaves(canvas);
    _olives(canvas);
    canvas.restore();
  }

  void _trunk(Canvas canvas, double lean) {
    final p = Paint()..color = colors.bark;
    final cx = 120 + lean;
    canvas.drawPath(
      Path()
        ..moveTo(100, 262)
        ..cubicTo(112, 238, 103, 214, cx - 13, 176)
        ..cubicTo(cx - 20, 158, cx - 38, 142, 82, 124)
        ..lineTo(90, 118)
        ..cubicTo(104, 134, cx - 8, 142, cx - 1, 152)
        ..cubicTo(cx + 4, 138, cx + 16, 126, 152, 112)
        ..lineTo(159, 119)
        ..cubicTo(cx + 30, 140, cx + 16, 158, cx + 11, 178)
        ..cubicTo(130, 212, 130, 240, 144, 262)
        ..quadraticBezierTo(122, 256, 100, 262)
        ..close(),
      p,
    );
    if (simple) return;
    final line = Paint()
      ..color = colors.leafDark.withValues(alpha: .28)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(Path()..moveTo(116, 250)..cubicTo(118, 226, 110, 206, cx - 3, 172), line);
    canvas.drawPath(Path()..moveTo(127, 246)..cubicTo(122, 224, 122, 206, cx + 4, 186), line);
  }

  void _leaves(Canvas canvas) {
    final all = foliage(surah, mastery);
    // back to front: dark mass, then lighter clumps, then single leaves
    for (final l in all) {
      canvas.drawOval(Rect.fromCenter(center: Offset(l.cx, l.cy + 5), width: l.r * 2.7, height: l.r * 2.0), Paint()..color = colors.leafDark);
    }
    for (final l in all) {
      final base = Color.lerp(colors.leaf, l.index.isEven ? colors.leafDark : colors.leafLight, .22)!;
      canvas.drawOval(Rect.fromCenter(center: Offset(l.cx, l.cy), width: l.r * 2.3, height: l.r * 1.65), Paint()..color = base);
    }
    if (simple) return;
    for (final l in all) {
      final c = Offset(l.cx, l.cy);
      for (var i = 0; i < 11; i++) {
        final a = i / 11 * math.pi * 2 + l.index * .7;
        _leaf(canvas, c + Offset(math.cos(a) * l.r * 1.2, math.sin(a) * l.r * .88), a + (i.isEven ? .9 : -.9), 13, i % 3 == 0 ? colors.leafLight : colors.leaf);
      }
      for (var i = 0; i < 9; i++) {
        final a = i * 2.4 + l.index, r = l.r * (.2 + (i % 3) * .28);
        _leaf(canvas, c + Offset(math.cos(a) * r, math.sin(a) * r * .72), a * 1.7, 12, (i.isEven ? colors.leafLight : colors.leafDark).withValues(alpha: .55));
      }
    }
  }

  /// A slim, pointed olive leaf.
  void _leaf(Canvas canvas, Offset o, double angle, double len, Color color) {
    final d = Offset(math.cos(angle), math.sin(angle)) * (len / 2), n = Offset(-d.dy, d.dx) * .42;
    canvas.drawPath(
      Path()
        ..moveTo(o.dx - d.dx, o.dy - d.dy)
        ..quadraticBezierTo(o.dx + n.dx, o.dy + n.dy, o.dx + d.dx, o.dy + d.dy)
        ..quadraticBezierTo(o.dx - n.dx, o.dy - n.dy, o.dx - d.dx, o.dy - d.dy)
        ..close(),
      Paint()..color = color,
    );
  }

  void _olives(Canvas canvas) {
    final n = slots.length;
    final r = oliveRadius(n);
    final leaves = foliage(surah, mastery);
    for (var i = 0; i < n; i++) {
      final (x, y) = olivePosition(surah, i, n);
      final s = states[i];
      final o = Offset(x, y);
      if (s.learned == 0 && s.understood > 0) {
        // a flower opens on its own sprig where the canopy has not grown yet
        final held = leaves.any((l) => math.pow((x - l.cx) / (l.r * 1.05), 2) + math.pow((y - l.cy) / (l.r * .75), 2) < 1);
        if (!held) {
          final d = (Offset(canopyCx, canopyCy + 14) - o), to = o + d * .55;
          canvas.drawLine(o, to, Paint()..color = colors.bark..strokeWidth = 1.8..strokeCap = StrokeCap.round);
          for (var k = 0; k < 5; k++) {
            _leaf(canvas, Offset.lerp(o, to, .12 + k * .16)!, d.direction + (k.isEven ? .8 : -.8), 13, k.isEven ? colors.leaf : colors.leafLight);
          }
        }
        drawBlossom(canvas, o, r * .62, colors);
        continue;
      }
      if (s.learned == 0) {
        // a bud needs a leaf to sit on: the canopy grows out to meet the rest
        final held = leaves.any((l) => math.pow((x - l.cx) / (l.r * 1.05), 2) + math.pow((y - l.cy) / (l.r * .75), 2) < 1);
        if (!simple && held) canvas.drawCircle(o, r * .32, Paint()..color = colors.leafDark.withValues(alpha: .55));
        continue;
      }
      var scale = 1.0, glint = 0.0;
      if (blooming.contains(i) && bloom != null) {
        final t = bloom!.value;
        scale = Curves.elasticOut.transform((t * 1.25).clamp(0, 1));
        glint = t < .55 ? 0 : math.sin((t - .55) / .45 * math.pi);
      }
      drawOlive(canvas, o, r * scale, s.mastered / s.total, colors, tilt: treePhase(surah + i) - 3, glint: glint);
      if (selected == i) {
        canvas.drawOval(Rect.fromCenter(center: o, width: r * 2.9, height: r * 3.2), Paint()..style = PaintingStyle.stroke..strokeWidth = 2..color = colors.gold);
      }
    }
  }

  @override
  bool shouldRepaint(TreePainter o) => o.mastery != mastery || o.states != states || o.colors != colors || o.selected != selected || o.blooming != blooming;
}

/// The small white flower of an olive tree: understood, and not memorized yet.
void drawBlossom(Canvas canvas, Offset o, double r, GroveColors c) {
  final p = Paint()..color = const Color(0xFFFFF9E8), shade = Paint()..color = c.leafDark.withValues(alpha: .35);
  for (var i = 0; i < 4; i++) {
    final a = math.pi / 4 + i * math.pi / 2, d = Offset(math.cos(a), math.sin(a)) * r * .62;
    canvas.drawCircle(o + d + Offset(0, r * .12), r * .56, shade);
    canvas.drawCircle(o + d, r * .54, p);
  }
  canvas.drawCircle(o, r * .36, Paint()..color = c.gold);
}

/// An olive: green when learned, filling with gold as it is mastered.
void drawOlive(Canvas canvas, Offset o, double r, double mastered, GroveColors c, {double tilt = 0, double glint = 0}) {
  if (r <= 0) return;
  canvas
    ..save()
    ..translate(o.dx, o.dy)
    ..rotate(tilt * .12);
  final rect = Rect.fromCenter(center: Offset.zero, width: r * 1.28, height: r * 1.92);
  canvas.drawOval(rect, Paint()..color = c.olive);
  if (mastered > 0) {
    canvas
      ..save()
      ..clipPath(Path()..addOval(rect));
    canvas.drawRect(Rect.fromLTRB(rect.left, rect.bottom - rect.height * mastered, rect.right, rect.bottom), Paint()..color = c.gold);
    canvas.restore();
  }
  canvas.drawOval(Rect.fromCenter(center: Offset(-r * .2, -r * .4), width: r * .26, height: r * .55), Paint()..color = Colors.white.withValues(alpha: .42));
  canvas.drawLine(Offset(0, -r * 1.02), Offset(r * .18, -r * 1.42), Paint()..color = c.bark..strokeWidth = math.max(1, r * .14)..strokeCap = StrokeCap.round);
  if (glint > 0) {
    final g = Paint()..color = const Color(0xFFFFF4CF).withValues(alpha: glint)..strokeWidth = r * .16..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final a = math.pi / 4 + i * math.pi / 2;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(d * r * (1.3 + glint * .2), d * r * (1.5 + glint * .6), g);
    }
  }
  canvas.restore();
}
