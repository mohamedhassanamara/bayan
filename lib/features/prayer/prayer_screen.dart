import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../data/daily.dart';
import '../../data/prayer.dart';
import '../../data/settings.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../domain/dates.dart';
import '../../domain/prayer/times.dart';
import '../../services/feedback.dart';
import '../home/home_screen.dart' show clockText, hijriMonth, prayerName, untilText;
import 'methods.dart';
import 'place.dart' show placeName;

/// The day as one arc. Marking a prayer sends its light along the arc.
class PrayerScreen extends ConsumerStatefulWidget {
  const PrayerScreen({super.key});
  @override
  ConsumerState<PrayerScreen> createState() => _PrayerState();
}

class _PrayerState extends ConsumerState<PrayerScreen> {
  var _shift = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.c;
    final p = ref.watch(prayerProvider);
    final here = p.local(p.now.toUtc());
    final date = DateTime(here.year, here.month, here.day + _shift);
    final day = ref.watch(prayerDayProvider(date));
    final key = toDay(date);
    final prayed = ref.watch(prayedProvider)[key] ?? const <PrayerId>{};
    final h = hijriOf(date, ref.pref(Prefs.hijriShift));
    final code = context.isArabic ? 'ar' : 'en';
    if (day == null) {
      return Scaffold(
        appBar: BayanAppBar(title: l.prayerTimes),
        body: Center(child: EmptyState(art: Icon(Icons.place_outlined, size: 56, color: c.progress), title: l.setCityTitle, body: l.placeWhy, action: l.placeTitle, onAction: () => context.push('/prayer/place'))),
      );
    }
    final utc = p.now.toUtc();
    void mark(PrayerId id) {
      if (!prayed.contains(id) && utc.isBefore(day.of(id))) {
        toast(context, l.prNotYet(prayerName(l, id)));
        return;
      }
      prayed.contains(id) ? Feel.light() : Feel.correct();
      ref.read(prayedProvider.notifier).toggle(key, id);
    }

    final today = _shift == 0;
    final waiting = today && p.current != null && !prayed.contains(p.current) ? p.current : null;
    return Scaffold(
      appBar: BayanAppBar(
        title: placeName(ref, context.isArabic),
        actions: [
          IconTap(Icons.calendar_month_outlined, label: l.prMonthTitle, onTap: () => context.push('/prayer/month')),
          IconTap(Icons.tune_rounded, label: l.prAdjust, onTap: () => context.push('/prayer/settings')),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
        children: [
          Row(
            children: [
              IconTap(Icons.chevron_left_rounded, label: l.prPrevDay, onTap: () => setState(() => _shift--)),
              Expanded(
                child: Pressable(
                  onTap: today ? null : () => setState(() => _shift = 0),
                  child: Column(
                    children: [
                      Text(context.d(DateFormat('EEEE d MMMM', code).format(date)), textAlign: TextAlign.center, style: context.t.titleMedium),
                      Text(context.d('${h.hDay} ${hijriMonth(context, h.hMonth)} ${h.hYear}'), textAlign: TextAlign.center, style: context.t.bodySmall),
                    ],
                  ),
                ),
              ),
              IconTap(Icons.chevron_right_rounded, label: l.prNextDay, onTap: () => setState(() => _shift++)),
            ],
          ),
          const SizedBox(height: 4),
          DayArc(
            day: day, now: today ? utc : null, prayed: prayed, onTap: mark,
            child: AnimatedSwitcher(
              duration: context.motion(Motion.base),
              child: Column(
                key: ValueKey((today, today ? p.next.id : prayed.length)),
                mainAxisSize: MainAxisSize.min,
                children: today
                    ? [
                        Text(prayerName(l, p.next.id), style: context.t.titleMedium!.copyWith(color: c.inkSoft)),
                        FittedBox(child: Text(clockText(context, p.local(p.next.at)), style: context.t.displayMedium!.copyWith(fontSize: 40, height: 1.15, fontFeatures: const [FontFeature.tabularFigures()]))),
                        Text(untilText(context, p.until), style: context.t.titleMedium!.copyWith(color: c.progress)),
                      ]
                    : [Text(context.d(prayed.length == 5 ? '5' : '${prayed.length}'), style: context.t.displayMedium!.copyWith(fontSize: 40, height: 1.15)), Text(context.d(l.prCount(prayed.length)), textAlign: TextAlign.center, style: context.t.bodySmall)],
              ),
            ),
          ),
          AnimatedSize(
            duration: context.motion(Motion.base), curve: Motion.curve, alignment: Alignment.topCenter,
            child: waiting == null
                ? SizedBox(width: double.infinity, height: today && prayed.length == 5 ? null : 8, child: today && prayed.length == 5 ? Padding(padding: const EdgeInsets.only(bottom: 14), child: Text(l.prAllFive, textAlign: TextAlign.center, style: context.t.titleMedium!.copyWith(color: c.progress))) : null)
                : Padding(padding: const EdgeInsets.only(bottom: 16), child: BayanButton(l.prMark(prayerName(l, waiting)), icon: Icons.check_rounded, onTap: () => mark(waiting))),
          ),
          RowGroup(
            children: [
              for (final id in PrayerId.values) ...[
                _PrayerRow(name: prayerName(l, id), time: clockText(context, p.local(day.of(id))), done: prayed.contains(id), now: today && p.current == id, future: utc.isBefore(day.of(id)), onTap: () => mark(id)),
                if (id == PrayerId.fajr) _QuietRow(l.sunrise, clockText(context, p.local(day.sunrise)), Icons.wb_twilight_rounded),
              ],
              _QuietRow(l.prLastThird, clockText(context, p.local(day.lastThird)), Icons.nightlight_outlined),
            ],
          ),
          const SizedBox(height: 14),
          Text(l.prMethodNote(methodName(ref.pref(Prefs.method), context.isArabic)), style: context.t.bodySmall),
          const SizedBox(height: 14),
          RowGroup(
            children: [
              RowItem(leading: Icon(Icons.notifications_none_rounded, color: c.progress), title: l.reminders, chevron: true, onTap: () => context.push('/reminders')),
              RowItem(leading: Icon(Icons.explore_outlined, color: c.progress), title: l.qibla, chevron: true, onTap: () => context.push('/qibla')),
            ],
          ),
        ],
      ),
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({required this.name, required this.time, required this.done, required this.now, required this.future, required this.onTap});
  final String name, time;
  final bool done, now, future;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c, l = context.l;
    return Pressable(
      onTap: onTap, sound: false, scale: .99,
      label: '$name, $time, ${done ? l.prUnmark(name) : future ? l.prNotYet(name) : l.prMark(name)}',
      child: AnimatedContainer(
        duration: context.motion(Motion.base),
        color: now ? c.progressSoft : c.progressSoft.withValues(alpha: 0),
        constraints: const BoxConstraints(minHeight: 58), padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
        child: Row(
          children: [
            AnimatedContainer(
              duration: context.motion(Motion.base), curve: Motion.curve, width: 28, height: 28,
              decoration: BoxDecoration(shape: BoxShape.circle, color: done ? c.progress : c.progress.withValues(alpha: 0), border: Border.all(color: done ? c.progress : (future ? c.line : c.inkSoft), width: 2)),
              child: AnimatedScale(scale: done ? 1 : 0, duration: context.motion(Motion.base), curve: Curves.easeOutBack, child: Icon(Icons.check_rounded, size: 18, color: c.page)),
            ),
            const SizedBox(width: 14),
            Expanded(child: Text(name, style: context.t.titleMedium)),
            if (now) Padding(padding: const EdgeInsetsDirectional.only(end: 10), child: Text(l.prNow, style: context.t.labelLarge!.copyWith(color: c.progress, fontWeight: FontWeight.w700))),
            Text(time, style: context.t.titleMedium!.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
          ],
        ),
      ),
    );
  }
}

class _QuietRow extends StatelessWidget {
  const _QuietRow(this.name, this.time, this.icon);
  final String name, time;
  final IconData icon;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
    child: MergeSemantics(
      child: Row(
        children: [
          SizedBox(width: 28, child: Icon(icon, size: 20, color: context.c.inkSoft)),
          const SizedBox(width: 14),
          Expanded(child: Text(name, style: context.t.bodyMedium!.copyWith(color: context.c.inkSoft))),
          Text(time, style: context.t.bodyMedium!.copyWith(color: context.c.inkSoft, fontFeatures: const [FontFeature.tabularFigures()])),
        ],
      ),
    ),
  );
}

/// Five lamps on an arc placed by their real times.
class DayArc extends StatefulWidget {
  const DayArc({super.key, required this.day, required this.now, required this.prayed, required this.onTap, required this.child});
  final PrayerDay day;
  final DateTime? now;
  final Set<PrayerId> prayed;
  final ValueChanged<PrayerId> onTap;
  final Widget child;
  @override
  State<DayArc> createState() => _DayArcState();
}

class _DayArcState extends State<DayArc> with TickerProviderStateMixin {
  late final _lit = {for (final p in PrayerId.values) p: AnimationController(vsync: this, duration: const Duration(milliseconds: 760), value: widget.prayed.contains(p) ? 1 : 0)};
  late final _all = Listenable.merge(_lit.values.toList());

  @override
  void didUpdateWidget(DayArc old) {
    super.didUpdateWidget(old);
    for (final p in PrayerId.values) {
      final on = widget.prayed.contains(p);
      if (on == old.prayed.contains(p) && old.day == widget.day) continue;
      if (context.reduceMotion) {
        _lit[p]!.value = on ? 1 : 0;
      } else {
        on ? _lit[p]!.forward() : _lit[p]!.animateBack(0, duration: Motion.base);
      }
    }
  }

  @override
  void dispose() {
    for (final a in _lit.values) {
      a.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final w = box.maxWidth, h = max(196.0, w * .56) + (MediaQuery.textScalerOf(context).scale(16) - 16) * 3;
      final day = widget.day, rtl = Directionality.of(context) == TextDirection.rtl;
      double at(DateTime t) => (t.difference(day.fajr).inSeconds / day.isha.difference(day.fajr).inSeconds).clamp(0, 1).toDouble();
      final stops = {for (final p in PrayerId.values) p: at(day.of(p))};
      final arc = _Arc(Size(w, h), rtl);
      return SizedBox(
        height: h,
        child: Stack(
          children: [
            Positioned.fill(
              child: AnimatedBuilder(
                animation: _all,
                builder: (context, _) => CustomPaint(
                  painter: _ArcPainter(arc, stops, {for (final e in _lit.entries) e.key: e.value.value}, widget.now == null || widget.now!.isBefore(day.fajr) || widget.now!.isAfter(day.isha) ? null : at(widget.now!), at(day.sunrise), context.c),
                ),
              ),
            ),
            Positioned(left: w * .2, right: w * .2, bottom: 14, child: widget.child),
            for (final p in PrayerId.values)
              Positioned.fromRect(
                rect: Rect.fromCircle(center: arc.at(stops[p]!), radius: 24),
                child: ExcludeSemantics(child: GestureDetector(behavior: HitTestBehavior.opaque, onTap: () => widget.onTap(p))),
              ),
          ],
        ),
      );
    },
  );
}

class _Arc {
  _Arc(this.size, this.rtl);
  final Size size;
  final bool rtl;

  /// Half an ellipse, ends slightly raised so the lamps stay inside.
  Offset at(double t) {
    final a = pi * (1 - (rtl ? 1 - t : t));
    return Offset(size.width / 2 + cos(a) * (size.width / 2 - 20), size.height - 30 - sin(a) * (size.height - 58));
  }

  Path between(double a, double b) {
    final p = Path()..moveTo(at(a).dx, at(a).dy);
    for (var i = 1; i <= 24; i++) {
      final o = at(a + (b - a) * i / 24);
      p.lineTo(o.dx, o.dy);
    }
    return p;
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter(this.arc, this.stops, this.lit, this.now, this.sunrise, this.c);
  final _Arc arc;
  final Map<PrayerId, double> stops, lit;
  final double? now;
  final double sunrise;
  final BayanColors c;

  @override
  void paint(Canvas canvas, Size size) {
    Paint line(Color x, double w) => Paint()..color = x..style = PaintingStyle.stroke..strokeWidth = w..strokeCap = StrokeCap.round;
    canvas.drawPath(arc.between(0, 1), line(c.line, 3));
    final s = arc.at(sunrise);
    canvas.drawCircle(s, 4, Paint()..color = c.page);
    canvas.drawCircle(s, 2.6, Paint()..color = c.inkSoft);
    // the light runs from the previous lamp to this one, then fills it
    var from = 0.0;
    for (final p in PrayerId.values) {
      final v = lit[p]!, to = stops[p]!, run = Curves.easeInOutCubic.transform((v / .7).clamp(0, 1));
      if (v > 0 && to > from) canvas.drawPath(arc.between(from, from + (to - from) * run), line(c.progress, 4));
      if (v > 0 && v < .7 && to > from) {
        final head = arc.at(from + (to - from) * run);
        canvas.drawCircle(head, 9, Paint()..color = c.progress.withValues(alpha: .25));
        canvas.drawCircle(head, 5, Paint()..color = c.progress);
      }
      from = to;
    }
    if (now case final n?) {
      final o = arc.at(n);
      canvas.drawCircle(o, 16, Paint()..color = c.page);
      canvas.drawCircle(o, 11, Paint()..color = c.gold.withValues(alpha: .28));
      canvas.drawCircle(o, 6.5, Paint()..color = c.gold);
    }
    for (final p in PrayerId.values) {
      final o = arc.at(stops[p]!), v = ((lit[p]! - .6) / .4).clamp(0.0, 1.0), k = Curves.easeOutBack.transform(v);
      canvas.drawCircle(o, 12, Paint()..color = c.page);
      canvas.drawCircle(o, 8.5, line(v > .5 ? c.progress : c.inkSoft, 2.2));
      if (v > 0) canvas.drawCircle(o, 9.6 * k, Paint()..color = c.progress);
      if (v > 0 && v < 1) canvas.drawCircle(o, 10 + 14 * v, line(c.progress.withValues(alpha: (1 - v) * .6), 2));
    }
  }

  @override
  bool shouldRepaint(_ArcPainter o) => true;
}

/// ---- Month

class MonthScreen extends ConsumerStatefulWidget {
  const MonthScreen({super.key});
  @override
  ConsumerState<MonthScreen> createState() => _MonthState();
}

class _MonthState extends ConsumerState<MonthScreen> {
  var _shift = 0;
  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.c, code = context.isArabic ? 'ar' : 'en';
    final p = ref.watch(prayerProvider);
    final here = p.local(p.now.toUtc());
    final first = DateTime(here.year, here.month + _shift);
    final days = DateTime(first.year, first.month + 1, 0).day;
    final shift = ref.pref(Prefs.hijriShift);
    final a = hijriOf(first, shift), b = hijriOf(DateTime(first.year, first.month, days), shift);
    final h24 = MediaQuery.alwaysUse24HourFormatOf(context);
    String time(DateTime t) => context.d(DateFormat(h24 ? 'HH:mm' : 'h:mm', 'en').format(p.local(t)));
    final style = context.t.bodySmall!.copyWith(color: c.ink, fontFeatures: const [FontFeature.tabularFigures()]);
    Widget row(List<String> cells, {bool head = false, bool now = false, bool friday = false}) => Container(
      constraints: BoxConstraints(minHeight: head ? 38 : 36), padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(color: now ? c.progressSoft : (friday ? c.card : null), borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          for (var i = 0; i < cells.length; i++)
            Expanded(
              flex: i == 0 ? 8 : 10,
              child: FittedBox(fit: BoxFit.scaleDown, child: Text(cells[i], textAlign: TextAlign.center, maxLines: 1, softWrap: false, overflow: TextOverflow.fade, style: head ? context.t.bodySmall!.copyWith(fontWeight: FontWeight.w700, fontSize: 12) : (i == 0 || now ? style.copyWith(fontWeight: FontWeight.w700) : style))),
            ),
        ],
      ),
    );
    return Scaffold(
      appBar: BayanAppBar(title: l.prMonthTitle),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                IconTap(Icons.chevron_left_rounded, label: l.prPrevMonth, onTap: () => setState(() => _shift--)),
                Expanded(
                  child: Column(
                    children: [
                      Text(context.d(DateFormat('MMMM yyyy', code).format(first)), textAlign: TextAlign.center, style: context.t.titleLarge),
                      Text(context.d(a.hMonth == b.hMonth ? '${hijriMonth(context, a.hMonth)} ${a.hYear}' : '${hijriMonth(context, a.hMonth)} – ${hijriMonth(context, b.hMonth)} ${b.hYear}'), textAlign: TextAlign.center, style: context.t.bodySmall),
                    ],
                  ),
                ),
                IconTap(Icons.chevron_right_rounded, label: l.prNextMonth, onTap: () => setState(() => _shift++)),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Expanded(
            child: LayoutBuilder(
              builder: (context, box) => SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: SizedBox(
                  width: max(box.maxWidth, MediaQuery.textScalerOf(context).scale(7 * 44)),
                  child: Column(
                    children: [
                      Padding(padding: const EdgeInsets.symmetric(horizontal: 10), child: row([l.prDay, l.fajr, l.sunrise, l.dhuhr, l.asr, l.maghrib, l.isha], head: true)),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.fromLTRB(10, 0, 10, 24), itemCount: days,
                          itemBuilder: (context, i) {
                            final d = DateTime(first.year, first.month, i + 1);
                            final t = ref.watch(prayerDayProvider(d));
                            if (t == null) return const SizedBox();
                            return row(['${i + 1}', time(t.fajr), time(t.sunrise), time(t.dhuhr), time(t.asr), time(t.maghrib), time(t.isha)], now: _shift == 0 && i + 1 == here.day, friday: d.weekday == DateTime.friday);
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
