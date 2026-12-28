import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../../design/tokens.dart';
import '../../design/tree.dart';
import '../../design/widgets.dart';

enum NodeLook { mastered, done, active, partial, ready, later, review }

/// Horizontal place of node [k] on the winding branch, -1 to 1.
double pathX(int k) => math.sin(k * .85);

class PathNode {
  const PathNode({required this.look, required this.mark, required this.title, this.subtitle = '', required this.onTap, this.onLongPress, this.progress = 0, this.heroTag, this.semantics, this.understood = false});
  final NodeLook look;

  /// Its meaning check was passed: a small flower beside the olive.
  final bool understood;

  /// Number (or empty for an icon) inside the olive.
  final String mark;
  final String title, subtitle;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final double progress;
  final Object? heroTag;
  final String? semantics;
}

const nodeExtent = 124.0;

/// One stretch of the branch with its olive. Each row paints only its own
/// piece, so a path of any length stays light.
class PathRow extends StatelessWidget {
  const PathRow({super.key, required this.index, required this.node, required this.isFirst, required this.isLast, required this.grown, required this.grownNext});
  final int index;
  final PathNode node;
  final bool isFirst, isLast;

  /// The branch is alive up to here (a solid line) or still to grow (dotted).
  final bool grown, grownNext;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    return LayoutBuilder(
      builder: (context, box) {
        final w = box.maxWidth;
        final amp = math.min(w * .2, 96.0);
        final x = w / 2 + pathX(index) * amp * (context.isArabic ? -1 : 1);
        final flip = context.isArabic ? -1 : 1;
        double at(int k) => w / 2 + pathX(k) * amp * flip;
        final labelRight = x < w / 2;
        final strong = node.look == NodeLook.active || node.look == NodeLook.review;
        final faded = node.look == NodeLook.later;
        final label = Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: labelRight != context.isArabic ? CrossAxisAlignment.start : CrossAxisAlignment.end,
          children: [
            Text(
              node.title, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: labelRight ? TextAlign.left : TextAlign.right,
              style: (strong ? context.t.titleMedium! : context.t.bodyLarge!.copyWith(fontWeight: FontWeight.w600)).copyWith(color: faded ? c.inkSoft : c.ink),
            ),
            if (node.subtitle.isNotEmpty) Text(node.subtitle, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: labelRight ? TextAlign.left : TextAlign.right, style: context.t.bodySmall),
          ],
        );
        return SizedBox(
          height: nodeExtent,
          child: CustomPaint(
            painter: _BranchPainter(
              from: isFirst ? null : Offset((at(index - 1) + x) / 2, 0), node: Offset(x, nodeExtent / 2), to: isLast ? null : Offset((x + at(index + 1)) / 2, nodeExtent),
              grown: grown, grownNext: grownNext, color: c, dark: context.isDark, seed: index,
            ),
            child: Stack(
              children: [
                Positioned(left: x - 40, top: nodeExtent / 2 - 44, width: 80, height: 88, child: Center(child: _Tappable(node: node, child: Stack(clipBehavior: Clip.none, children: [OliveNode(look: node.look, mark: node.mark, progress: node.progress, heroTag: node.heroTag), if (node.understood) PositionedDirectional(end: -7, top: -5, child: CustomPaint(size: const Size.square(26), painter: _Flower(context.isDark)))])))),
                if (labelRight)
                  Positioned(left: x + 48, right: 12, top: 0, bottom: 0, child: ExcludeSemantics(child: GestureDetector(onTap: node.onTap, child: label)))
                else
                  Positioned(left: 12, right: w - x + 48, top: 0, bottom: 0, child: ExcludeSemantics(child: GestureDetector(onTap: node.onTap, child: label))),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _Tappable extends StatelessWidget {
  const _Tappable({required this.node, required this.child});
  final PathNode node;
  final Widget child;
  @override
  Widget build(BuildContext context) => Pressable(label: node.semantics ?? '${node.title}. ${node.subtitle}', onTap: node.onTap, onLongPress: node.onLongPress, scale: .92, child: child);
}

class _Flower extends CustomPainter {
  _Flower(this.dark);
  final bool dark;
  @override
  void paint(Canvas canvas, Size s) => drawBlossom(canvas, s.center(Offset.zero), s.width * .42, GroveColors.lerp(dark ? .6 : 0));
  @override
  bool shouldRepaint(_Flower o) => o.dark != dark;
}

class OliveNode extends StatefulWidget {
  const OliveNode({super.key, required this.look, required this.mark, this.progress = 0, this.heroTag, this.size = 66});
  final NodeLook look;
  final String mark;
  final double progress, size;
  final Object? heroTag;
  @override
  State<OliveNode> createState() => _OliveNodeState();
}

class _OliveNodeState extends State<OliveNode> with SingleTickerProviderStateMixin {
  final _t = ValueNotifier<double>(0);
  Ticker? _k;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(OliveNode o) {
    super.didUpdateWidget(o);
    _sync();
  }

  void _sync() {
    final run = widget.look == NodeLook.active && !context.reduceMotion;
    if (run) {
      _k ??= createTicker((d) => _t.value = d.inMilliseconds / 1000);
      if (!_k!.isActive) _k!.start();
    } else {
      _k?.stop();
    }
  }

  @override
  void dispose() {
    _k?.dispose();
    _t.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final g = GroveColors.lerp(context.isDark ? .6 : 0);
    final (fill, fg) = switch (widget.look) {
      NodeLook.mastered => (c.gold, const Color(0xFF3A2503)),
      NodeLook.done => (c.progress, c.isLight ? Colors.white : c.onPrimary),
      NodeLook.active => (c.primary, c.onPrimary),
      NodeLook.partial => (c.progressSoft, c.progress),
      NodeLook.ready => (c.raised, c.ink),
      NodeLook.later => (c.card, c.inkSoft),
      NodeLook.review => (c.goldSoft, c.goldInk),
    };
    final olive = SizedBox(
      width: widget.size, height: widget.size * 1.16,
      child: TweenAnimationBuilder<Color?>(
        tween: ColorTween(end: fill),
        duration: context.motion(Motion.slow),
        builder: (_, color, child) => CustomPaint(
          painter: _OlivePainter(color!, switch (widget.look) { NodeLook.ready => c.progress, NodeLook.later => c.line, _ => null }, widget.look == NodeLook.active ? _t : null, c.primary, widget.progress, c.progress, g.bark),
          child: child,
        ),
        child: Center(
          child: widget.look == NodeLook.review
              ? Icon(Icons.replay_rounded, color: fg, size: 28)
              : Padding(padding: EdgeInsets.all(widget.size * .16), child: FittedBox(fit: BoxFit.scaleDown, child: Text(widget.mark, maxLines: 1, textScaler: TextScaler.noScaling, style: context.t.titleMedium!.copyWith(color: fg, fontSize: widget.size < 50 ? 16 : 19)))),
        ),
      ),
    );
    return widget.heroTag == null ? olive : Hero(tag: widget.heroTag!, child: Material(type: MaterialType.transparency, child: olive));
  }
}

extension on BayanColors {
  bool get isLight => page.computeLuminance() > .5;
}

class _OlivePainter extends CustomPainter {
  _OlivePainter(this.fill, this.outline, this.time, this.pulse, this.progress, this.ring, this.stem) : super(repaint: time);
  final Color fill, pulse, ring, stem;
  final Color? outline;
  final ValueNotifier<double>? time;
  final double progress;
  @override
  void paint(Canvas canvas, Size size) {
    final o = size.center(Offset.zero);
    final r = Rect.fromCenter(center: o, width: size.width * .92, height: size.height * .96);
    if (time != null) {
      final t = (time!.value % 2.4) / 2.4;
      canvas.drawOval(r.inflate(4 + 9 * Curves.easeOut.transform(t)), Paint()..color = pulse.withValues(alpha: .22 * (1 - t)));
      canvas.drawOval(r.inflate(4), Paint()..color = pulse.withValues(alpha: .14));
    }
    canvas.drawOval(r, Paint()..color = fill);
    if (outline != null) canvas.drawOval(r.deflate(1.25), Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = outline!);
    if (progress > 0 && progress < 1) {
      canvas.drawArc(r.inflate(5), -math.pi / 2, 2 * math.pi * progress, false, Paint()..style = PaintingStyle.stroke..strokeWidth = 4..strokeCap = StrokeCap.round..color = ring);
    }
    canvas.drawOval(Rect.fromCenter(center: o + Offset(-size.width * .22, -size.height * .25), width: size.width * .13, height: size.height * .17), Paint()..color = Colors.white.withValues(alpha: .28));
  }

  @override
  bool shouldRepaint(_OlivePainter o) => o.fill != fill || o.outline != outline || o.progress != progress || o.time != time;
}

class _BranchPainter extends CustomPainter {
  _BranchPainter({required this.from, required this.node, required this.to, required this.grown, required this.grownNext, required this.color, required this.dark, required this.seed});
  final Offset? from, to;
  final Offset node;
  final bool grown, grownNext, dark;
  final BayanColors color;
  final int seed;

  @override
  void paint(Canvas canvas, Size size) {
    if (from != null) _piece(canvas, from!, node, grown, true);
    if (to != null) _piece(canvas, node, to!, grownNext, false);
  }

  void _piece(Canvas canvas, Offset a, Offset b, bool alive, bool upper) {
    final path = Path()..moveTo(a.dx, a.dy);
    final h = (b.dy - a.dy) * .5;
    upper ? path.cubicTo(a.dx + (b.dx - a.dx) * .5, a.dy + h * .5, b.dx, b.dy - h, b.dx, b.dy) : path.cubicTo(a.dx, a.dy + h, b.dx - (b.dx - a.dx) * .5, b.dy - h * .5, b.dx, b.dy);
    final g = GroveColors.lerp(dark ? .6 : 0);
    final m = path.computeMetrics().first;
    if (!alive) {
      final p = Paint()..color = color.line;
      for (var d = 5.0; d < m.length; d += 13) {
        canvas.drawCircle(m.getTangentForOffset(d)!.position, 2.6, p);
      }
      return;
    }
    canvas.drawPath(path, Paint()..style = PaintingStyle.stroke..strokeWidth = 6..strokeCap = StrokeCap.round..color = g.bark);
    for (var i = 0; i < 3; i++) {
      final t = m.getTangentForOffset(m.length * (.2 + i * .28))!;
      final side = (i + seed + (upper ? 0 : 1)).isEven ? 1 : -1;
      final dir = t.angle * -1 + side * .85;
      final len = 21.0 + (seed + i) % 3 * 3;
      final d = Offset(math.cos(dir), math.sin(dir)), n = Offset(-d.dy, d.dx) * 5.2;
      final p0 = t.position, p1 = p0 + d * len, mid = p0 + d * (len * .5);
      canvas.drawPath(
        Path()
          ..moveTo(p0.dx, p0.dy)
          ..quadraticBezierTo(mid.dx + n.dx, mid.dy + n.dy, p1.dx, p1.dy)
          ..quadraticBezierTo(mid.dx - n.dx, mid.dy - n.dy, p0.dx, p0.dy)
          ..close(),
        Paint()..color = i.isEven ? g.leaf : g.leafLight,
      );
    }
  }

  @override
  bool shouldRepaint(_BranchPainter o) => o.grown != grown || o.grownNext != grownNext || o.node != node || o.color != color;
}
