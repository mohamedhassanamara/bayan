import 'dart:math' as math;

import 'package:flutter/scheduler.dart';
import 'package:material_ui/material_ui.dart';

import '../domain/prayer/times.dart';
import '../domain/quran/rng.dart';
import 'tokens.dart';

class SkyColors {
  const SkyColors(this.top, this.mid, this.low, this.far, this.near);
  final Color top, mid, low, far, near;

  static const _keys = [
    SkyColors(Color(0xFF0B1828), Color(0xFF12293A), Color(0xFF1E3C45), Color(0xFF14302A), Color(0xFF0C1E17)), // deep night
    SkyColors(Color(0xFF233457), Color(0xFF55618A), Color(0xFFDBA88F), Color(0xFF2B4A44), Color(0xFF173029)), // Fajr
    SkyColors(Color(0xFF86B1C2), Color(0xFFF1CFA8), Color(0xFFFAE2B8), Color(0xFF7DA283), Color(0xFF386549)), // sunrise
    SkyColors(Color(0xFF93CCD9), Color(0xFFC4E5E1), Color(0xFFEEF5E4), Color(0xFF8DBB95), Color(0xFF3F7F59)), // Dhuhr
    SkyColors(Color(0xFF9CC6C4), Color(0xFFF2DDA9), Color(0xFFF6CC80), Color(0xFF93A96B), Color(0xFF466F47)), // Asr
    SkyColors(Color(0xFF4A4776), Color(0xFFD67A60), Color(0xFFF5B76D), Color(0xFF5A5B4E), Color(0xFF263D30)), // Maghrib
    SkyColors(Color(0xFF111F38), Color(0xFF1D3650), Color(0xFF33525F), Color(0xFF18332D), Color(0xFF0E221A)), // Isha
    SkyColors(Color(0xFF0B1828), Color(0xFF12293A), Color(0xFF1E3C45), Color(0xFF14302A), Color(0xFF0C1E17)),
  ];

  static SkyColors at(double phase) {
    final p = phase.clamp(0.0, 7.0);
    final i = math.min(p.floor(), 6);
    final t = p - i;
    final a = _keys[i], b = _keys[i + 1];
    Color l(Color x, Color y) => Color.lerp(x, y, t)!;
    return SkyColors(l(a.top, b.top), l(a.mid, b.mid), l(a.low, b.low), l(a.far, b.far), l(a.near, b.near));
  }

  /// The near hill, deep enough to carry cream text.
  Color get ground => Color.lerp(near, const Color(0xFF102519), .5)!;

  /// Text on the upper sky: cream by night, deep green by day.
  Color get ink => top.computeLuminance() > .22 ? const Color(0xFF12291E) : const Color(0xFFFDF8EA);
}

/// The living sky. Moves smoothly to a new moment when [moment] changes.
class SkyView extends StatefulWidget {
  const SkyView({super.key, required this.moment, this.child, this.hills = true, this.moonAge = 14, this.horizon = .8, this.textSide = false});
  final SkyMoment moment;

  /// Keeps the sun and moon away from the reading side.
  final bool textSide;
  final Widget? child;
  final bool hills;

  /// Hijri day of the month, 1 to 30: the moon's shape.
  final int moonAge;
  final double horizon;
  @override
  State<SkyView> createState() => _SkyViewState();
}

class _SkyViewState extends State<SkyView> with SingleTickerProviderStateMixin {
  final _time = ValueNotifier<double>(0);
  late final Ticker _ticker = createTicker((d) {
    // about 20 frames a second is plenty for drift and twinkle
    final t = d.inMilliseconds / 1000;
    if (t - _time.value >= .05) _time.value = t;
  });

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final run = !context.reduceMotion;
    if (run && !_ticker.isActive) _ticker.start();
    if (!run && _ticker.isActive) _ticker.stop();
  }

  @override
  void dispose() {
    _ticker.dispose();
    _time.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(end: widget.moment.phase),
    duration: context.motion(const Duration(milliseconds: 900)),
    curve: Curves.easeInOutCubic,
    builder: (_, phase, child) => ClipRect(
      child: CustomPaint(
        isComplex: true,
        painter: _SkyPainter(SkyMoment(phase, widget.moment.sun, widget.moment.moon), _time, widget.hills, widget.moonAge, widget.horizon, widget.textSide ? Directionality.of(context) : null),
        child: child,
      ),
    ),
    child: RepaintBoundary(child: widget.child),
  );
}

class _SkyPainter extends CustomPainter {
  _SkyPainter(this.m, this.time, this.hills, this.moonAge, this.horizon, this.side) : super(repaint: time);
  final SkyMoment m;
  final ValueNotifier<double> time;
  final bool hills;
  final int moonAge;
  final double horizon;
  final TextDirection? side;

  static final _stars = () {
    final r = mulberry32(114);
    return [for (var i = 0; i < 90; i++) (r(), r() * .72, .5 + r() * 1.2, r() * 6.28)];
  }();

  @override
  void paint(Canvas canvas, Size size) {
    final c = SkyColors.at(m.phase);
    final w = size.width, h = size.height;
    final hz = h * horizon;
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [c.top, c.mid, c.low], stops: const [0, .62, 1]).createShader(Rect.fromLTWH(0, 0, w, hz)),
    );
    final night = m.night;
    if (night > .02) {
      final p = Paint();
      for (final (x, y, r, ph) in _stars) {
        final tw = .65 + .35 * math.sin(time.value * .9 + ph);
        p.color = const Color(0xFFFFF6DC).withValues(alpha: (night * tw * (1 - y)).clamp(0, 1));
        canvas.drawCircle(Offset(x * w, y * hz), r, p);
      }
    }
    if (m.sun case final s?) {
      final o = _arc(s, w, hz);
      final low = (s - .5).abs() * 2;
      final sun = Color.lerp(const Color(0xFFFFF7DA), const Color(0xFFFFD27A), low)!;
      canvas.drawCircle(o, 54, Paint()..color = sun.withValues(alpha: .16));
      canvas.drawCircle(o, 36, Paint()..color = sun.withValues(alpha: .28));
      canvas.drawCircle(o, 21, Paint()..color = sun);
    }
    if (m.moon case final s?) {
      if (night > .1) _moon(canvas, _arc(s, w, hz), night, c.top);
    }
    _clouds(canvas, w, hz, night, c);
    if (hills) _hills(canvas, size, hz, c);
  }

  /// The text side stays clear: the arc crosses the far half of the sky.
  Offset _arc(double s, double w, double hz) {
    final x = side == null ? .08 + .84 * s : .66 + .26 * s;
    return Offset(w * (side == TextDirection.rtl ? 1 - x : x), hz * (.98 - .66 * math.sin(math.pi * s)));
  }

  void _moon(Canvas canvas, Offset o, double a, Color sky) {
    const r = 17.0;
    final light = const Color(0xFFFDF3D3).withValues(alpha: a);
    canvas.drawCircle(o, 40, Paint()..color = light.withValues(alpha: .07 * a));
    // lit part: between the outer limb and the terminator ellipse
    final age = moonAge.clamp(1, 30) / 29.53;
    final k = math.cos(2 * math.pi * age);
    final waxing = age < .5;
    final path = Path()..moveTo(o.dx, o.dy - r);
    path.arcToPoint(Offset(o.dx, o.dy + r), radius: const Radius.circular(r), clockwise: waxing);
    path.arcToPoint(Offset(o.dx, o.dy - r), radius: Radius.elliptical(math.max(k.abs() * r, .01), r), clockwise: waxing ? k <= 0 : k > 0);
    canvas.drawPath(path, Paint()..color = light);
  }

  void _clouds(Canvas canvas, double w, double hz, double night, SkyColors c) {
    final p = Paint()..color = Colors.white.withValues(alpha: .34 * (1 - night));
    if (night > .95) return;
    for (final (x, y, s, v) in const [(.12, .3, 1.0, 3.0), (.62, .2, .75, 4.5), (.86, .46, .6, 2.2)]) {
      final cx = ((x * w + time.value * v) % (w + 160)) - 60;
      final cy = y * hz;
      final path = Path()
        ..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx, cy), width: 92 * s, height: 16 * s), Radius.circular(8 * s)))
        ..addRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: Offset(cx + 16 * s, cy - 10 * s), width: 50 * s, height: 16 * s), Radius.circular(8 * s)));
      canvas.drawPath(path, p);
    }
  }

  void _hills(Canvas canvas, Size size, double hz, SkyColors c) {
    final w = size.width, h = size.height;
    final far = Path()
      ..moveTo(0, hz + 6)
      ..cubicTo(w * .22, hz - h * .1, w * .42, hz + 2, w * .6, hz - h * .035)
      ..cubicTo(w * .78, hz - h * .085, w * .9, hz - h * .02, w, hz - h * .05)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(far, Paint()..color = c.far);
    for (final (x, y, s) in [(.17, hz - h * .032, .5), (.27, hz - h * .026, .4), (.8, hz - h * .05, .5), (.88, hz - h * .034, .38)]) {
      _miniTree(canvas, Offset(x * w, y), s, Color.lerp(c.far, c.near, .55)!);
    }
    final near = Path()
      ..moveTo(0, hz + h * .06)
      ..cubicTo(w * .28, hz + h * .02, w * .5, hz + h * .1, w * .72, hz + h * .055)
      ..cubicTo(w * .86, hz + h * .028, w * .95, hz + h * .03, w, hz + h * .05)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(near, Paint()..color = c.ground);
  }

  void _miniTree(Canvas canvas, Offset base, double s, Color color) {
    final p = Paint()..color = color;
    canvas.drawPath(
      Path()
        ..moveTo(base.dx - 3 * s, base.dy + 6)
        ..quadraticBezierTo(base.dx - 1 * s, base.dy - 14 * s, base.dx - 5 * s, base.dy - 26 * s)
        ..lineTo(base.dx + 5 * s, base.dy - 26 * s)
        ..quadraticBezierTo(base.dx + 2 * s, base.dy - 12 * s, base.dx + 4 * s, base.dy + 6)
        ..close(),
      p,
    );
    for (final (dx, dy, rx, ry) in const [(0.0, -40.0, 26.0, 17.0), (-17.0, -31.0, 17.0, 12.0), (18.0, -32.0, 16.0, 12.0)]) {
      canvas.drawOval(Rect.fromCenter(center: base + Offset(dx * s, dy * s), width: rx * 2 * s, height: ry * 2 * s), p);
    }
  }

  @override
  bool shouldRepaint(_SkyPainter o) => o.m.phase != m.phase || o.m.sun != m.sun || o.m.moon != m.moon || o.moonAge != moonAge || o.hills != hills || o.horizon != horizon || o.side != side;
}
