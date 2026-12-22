import 'dart:math';

import 'package:flutter/physics.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../data/clock.dart';
import '../../data/settings.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../domain/prayer/declination.dart';
import '../../domain/prayer/times.dart';
import '../../services/compass.dart';
import '../../services/feedback.dart';
import 'place.dart' show placeName;

double kaabaDistanceKm(double lat, double lon) {
  const kLat = 21.4225241 * pi / 180, kLon = 39.8261818 * pi / 180;
  final a = lat * pi / 180, b = lon * pi / 180;
  final h = pow(sin((kLat - a) / 2), 2) + cos(a) * cos(kLat) * pow(sin((kLon - b) / 2), 2);
  return 2 * 6371 * asin(sqrt(h));
}

class QiblaScreen extends ConsumerStatefulWidget {
  const QiblaScreen({super.key});
  @override
  ConsumerState<QiblaScreen> createState() => _QiblaState();
}

class _QiblaState extends ConsumerState<QiblaScreen> with SingleTickerProviderStateMixin {
  late final _spring = AnimationController.unbounded(vsync: this);
  var _seen = false, _facing = false;

  @override
  void dispose() {
    _spring.dispose();
    super.dispose();
  }

  /// Turns the short way round, from wherever the dial is now.
  void _turn(double heading) {
    final from = _spring.value;
    final delta = (heading - from + 540) % 360 - 180;
    if (!_seen || context.reduceMotion) {
      _spring.value = from + delta;
      _seen = true;
    } else {
      _spring.animateWith(SpringSimulation(const SpringDescription(mass: 1, stiffness: 140, damping: 22), from, from + delta, _spring.velocity));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.c;
    final lat = ref.pref(Prefs.latitude), lon = ref.pref(Prefs.longitude);
    if (lat == null || lon == null) {
      return Scaffold(
        appBar: BayanAppBar(title: l.qbTitle),
        body: Center(child: EmptyState(art: Icon(Icons.explore_outlined, size: 56, color: c.progress), title: l.qbNeedPlace, body: l.qbNeedPlaceBody, action: l.placeTitle, onAction: () => context.push('/prayer/place'))),
      );
    }
    final bearing = qiblaBearing(lat, lon);
    final east = magneticDeclination(lat, lon, ref.read(nowProvider)());
    ref.listen(compassProvider, (_, v) {
      final r = v.value;
      if (r == null) return;
      final heading = (r.magnetic + east) % 360;
      _turn(heading);
      final off = ((bearing - heading + 540) % 360 - 180).abs();
      // a little slack so it does not flicker at the edge
      final now = r.reliable && off < (_facing ? 6 : 4);
      if (now != _facing) {
        if (now) Feel.heavy();
        setState(() => _facing = now);
      }
    }, onError: (_, _) {});
    final v = ref.watch(compassProvider);
    final reading = v.value, none = v.hasValue && reading == null;
    final weak = reading != null && !reading.reliable;
    final heading = reading == null ? 0.0 : (reading.magnetic + east) % 360;
    final off = (bearing - heading + 540) % 360 - 180;
    final km = context.d(NumberFormat.decimalPattern('en').format(kaabaDistanceKm(lat, lon).round()));
    final line = none
        ? l.qbDegrees(bearing.round())
        : weak
        ? l.qbDegrees(bearing.round())
        : _facing
        ? l.qbFacing
        : (off > 0 ? l.qbTurnRight : l.qbTurnLeft);
    return Scaffold(
      appBar: BayanAppBar(title: l.qbTitle),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Column(
                      children: [
                        Text(placeName(ref, context.isArabic), style: context.t.bodyMedium),
                        const SizedBox(height: 4),
                        Semantics(
                          liveRegion: true,
                          child: AnimatedSwitcher(duration: context.motion(Motion.quick), child: Text(context.d(line), key: ValueKey(line), textAlign: TextAlign.center, style: context.t.displayMedium!.copyWith(color: _facing ? c.progress : c.ink))),
                        ),
                        const SizedBox(height: 4),
                        Text(l.qbDistance(km), style: context.t.bodyMedium),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      child: SizedBox.square(
                        dimension: min(box.maxWidth - 40, max(220, box.maxHeight * .52)),
                        child: TweenAnimationBuilder(
                          tween: Tween(end: _facing ? 1.0 : 0.0), duration: context.motion(Motion.slow), curve: Motion.curve,
                          builder: (context, on, _) => AnimatedBuilder(
                            animation: _spring,
                            builder: (context, _) => CustomPaint(painter: _DialPainter(none ? 0 : _spring.value, bearing, on, weak ? .35 : 1, c, l.north, context.t.titleMedium!, drawing: none)),
                          ),
                        ),
                      ),
                    ),
                    AnimatedSwitcher(
                      duration: context.motion(Motion.base),
                      child: none
                          ? _Note(key: const ValueKey('none'), title: l.qbNone, body: l.qbNoneBody)
                          : weak
                          ? _Note(key: const ValueKey('weak'), title: l.qbWeak, body: l.qbWeakBody, eight: true)
                          : Padding(key: const ValueKey('ok'), padding: const EdgeInsets.all(12), child: Text(context.d('${l.qbDegrees(bearing.round())}  ·  ${l.qbFlat}'), textAlign: TextAlign.center, style: context.t.bodyMedium)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({super.key, required this.title, required this.body, this.eight = false});
  final String title, body;
  final bool eight;
  @override
  Widget build(BuildContext context) => Panel(
    child: Row(
      children: [
        if (eight) ...[const _Eight(), const SizedBox(width: 16)],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [Text(title, style: context.t.titleMedium), const SizedBox(height: 4), Text(body, style: context.t.bodyMedium)],
          ),
        ),
      ],
    ),
  );
}

/// A dot tracing a figure of eight, showing the movement to make.
class _Eight extends StatefulWidget {
  const _Eight();
  @override
  State<_Eight> createState() => _EightState();
}

class _EightState extends State<_Eight> with SingleTickerProviderStateMixin {
  late final _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 2600));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    context.reduceMotion ? _a.stop() : _a.repeat();
  }

  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => SizedBox(width: 40, height: 64, child: CustomPaint(painter: _EightPainter(_a, context.c)));
}

class _EightPainter extends CustomPainter {
  _EightPainter(this.a, this.c) : super(repaint: a);
  final Animation<double> a;
  final BayanColors c;
  @override
  void paint(Canvas canvas, Size s) {
    Offset at(double t) => Offset(s.width / 2 + sin(2 * t) * (s.width / 2 - 5), s.height / 2 - cos(t) * (s.height / 2 - 5));
    final p = Path()..moveTo(at(0).dx, at(0).dy);
    for (var i = 1; i <= 60; i++) {
      p.lineTo(at(i / 60 * 2 * pi).dx, at(i / 60 * 2 * pi).dy);
    }
    canvas
      ..drawPath(p, Paint()..style = PaintingStyle.stroke..strokeWidth = 2.5..color = c.line)
      ..drawCircle(at(a.value * 2 * pi), 5, Paint()..color = c.progress);
  }

  @override
  bool shouldRepaint(_EightPainter o) => o.c != c;
}

class _DialPainter extends CustomPainter {
  _DialPainter(this.heading, this.bearing, this.facing, this.strength, this.c, this.north, this.text, {required this.drawing});
  final double heading, bearing, facing, strength;
  final BayanColors c;
  final String north;
  final TextStyle text;
  final bool drawing;

  @override
  void paint(Canvas canvas, Size size) {
    final o = size.center(Offset.zero), r = size.width / 2;
    Offset at(double deg, double k) => o + Offset(sin(deg * pi / 180), -cos(deg * pi / 180)) * (r * k);
    canvas.drawCircle(o, r * .86, Paint()..color = Color.lerp(c.card, c.progressSoft, facing)!);
    for (var d = 0; d < 360; d += 6) {
      final major = d % 90 == 0;
      canvas.drawLine(at(d - heading, major ? .74 : .79), at(d - heading, .83), Paint()..color = major ? c.inkSoft : c.line..strokeWidth = major ? 2.5 : 1.5..strokeCap = StrokeCap.round);
    }
    final t = TextPainter(text: TextSpan(text: north, style: text.copyWith(fontSize: r * .11, height: 1, color: c.inkSoft)), textDirection: TextDirection.ltr)..layout();
    t.paint(canvas, at(-heading, .64) - Offset(t.width / 2, t.height / 2));
    // the way you face
    if (!drawing) {
      final p = Path()
        ..moveTo(o.dx, o.dy - r * .885)
        ..relativeLineTo(-r * .05, -r * .085)
        ..relativeLineTo(r * .1, 0)
        ..close();
      canvas.drawPath(p, Paint()..color = Color.lerp(c.ink, c.progress, facing)!);
    }
    // the needle towards the Kaaba
    final green = c.progress.withValues(alpha: strength);
    canvas.save();
    canvas.translate(o.dx, o.dy);
    canvas.rotate((bearing - heading) * pi / 180);
    final needle = Path()
      ..moveTo(0, -r * .5)
      ..lineTo(r * .085, r * .1)
      ..quadraticBezierTo(0, r * .03, -r * .085, r * .1)
      ..close();
    canvas.drawPath(needle, Paint()..color = green);
    canvas.restore();
    final k = at(bearing - heading, .64), w = r * (.17 + .02 * facing);
    canvas.drawCircle(k, w * .82, Paint()..color = Color.lerp(c.card, c.progressSoft, facing)!);
    final box = RRect.fromRectAndRadius(Rect.fromCenter(center: k, width: w, height: w), Radius.circular(w * .12));
    canvas
      ..drawRRect(box, Paint()..color = const Color(0xFF14201A).withValues(alpha: strength))
      ..drawRRect(box, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = c.inkSoft.withValues(alpha: strength * .6));
    canvas.drawRect(Rect.fromLTWH(k.dx - w / 2, k.dy - w * .24, w, w * .12), Paint()..color = c.gold.withValues(alpha: strength));
    if (facing > 0) canvas.drawCircle(o, r * .86, Paint()..style = PaintingStyle.stroke..strokeWidth = 4 * facing..color = c.progress);
  }

  @override
  bool shouldRepaint(_DialPainter old) => true;
}
