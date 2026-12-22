import 'dart:math';

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../data/clock.dart';
import '../../data/daily.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../domain/dates.dart';
import '../../services/feedback.dart';
import '../home/home_screen.dart' show clockText;

/// The whole screen counts. A ring of beads fills; at the target it closes
/// and lets out one ripple. Made to be used without looking.
class TasbihScreen extends ConsumerStatefulWidget {
  const TasbihScreen({super.key});
  @override
  ConsumerState<TasbihScreen> createState() => _TasbihState();
}

class _TasbihState extends ConsumerState<TasbihScreen> with TickerProviderStateMixin {
  late final _ripple = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100));
  late final _push = AnimationController(vsync: this, duration: const Duration(milliseconds: 170), value: 1);
  late final TasbihStore _store = ref.read(tasbihProvider.notifier);
  late final _life = AppLifecycleListener(onInactive: _store.flush);

  @override
  void initState() {
    super.initState();
    _life;
  }

  @override
  void dispose() {
    _life.dispose();
    _ripple.dispose();
    _push.dispose();
    super.dispose();
  }

  void _tap() {
    _store.tap();
    final t = ref.read(tasbihProvider);
    if (!context.reduceMotion) _push.forward(from: 0);
    if (t.atTarget) {
      Feel.play(Sfx.stage);
      Feel.heavy();
      for (final ms in [130, 260]) {
        Future<void>.delayed(Duration(milliseconds: ms), Feel.heavy);
      }
      if (!context.reduceMotion) _ripple.forward(from: 0);
      SemanticsService.sendAnnouncement(View.of(context), context.l.tsReached, Directionality.of(context));
    } else if (t.inRound % 11 == 0) {
      Feel.medium();
    } else {
      Feel.light();
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.c;
    final t = ref.watch(tasbihProvider);
    final lib = ref.watch(duasProvider).value;
    final bead = lib?.beads.where((b) => b.id == t.dhikr).firstOrNull;
    final own = t.own.where((o) => o.key == t.dhikr).firstOrNull;
    final roomy = MediaQuery.sizeOf(context).height > 700;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: Semantics(
              button: true, label: l.tsTap, value: context.d(t.target > 0 ? '${t.inRound} ${l.tsOf(t.target)}' : '${t.count}'), onTap: _tap,
              child: GestureDetector(behavior: HitTestBehavior.opaque, excludeFromSemantics: true, onTapDown: (_) => _tap(), child: const SizedBox.expand()),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                BayanAppBar(title: l.tasbih, actions: [IconTap(Icons.history_rounded, label: l.tsHistory, onTap: () => _history(context))]),
                Pressable(
                  onTap: () => _choose(context),
                  label: '${bead == null ? own?.label ?? '' : context.isArabic ? bead.ar : '${bead.translit}. ${bead.en}'}. ${l.tsChoose}',
                  child: ConstrainedBox(
                    constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * .3),
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(24, 0, 24, 6),
                      child: AnimatedSwitcher(
                        duration: context.motion(Motion.base),
                        child: Column(
                          key: ValueKey(t.dhikr),
                          children: [
                            if (bead != null) ...[
                              Text(bead.ar, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: duaStyle(context, roomy ? 30 : 25)),
                              if (!context.isArabic) Text('${bead.translit}\n${bead.en}', textAlign: TextAlign.center, style: context.t.bodyMedium),
                              const SizedBox(height: 2),
                              Text(hadithRef(bead.book, bead.number, context.isArabic), style: context.t.bodySmall),
                            ] else if (own != null) ...[
                              Text(own.label, textAlign: TextAlign.center, style: context.t.titleLarge),
                              Text(l.tsOwnNote, style: context.t.bodySmall),
                            ],
                            Row(mainAxisSize: MainAxisSize.min, children: [Text(l.tsChoose, style: context.t.labelLarge!.copyWith(color: c.progress, fontWeight: FontWeight.w700)), Icon(Icons.expand_more_rounded, size: 20, color: c.progress)]),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                Expanded(
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: Center(
                        child: AspectRatio(
                          aspectRatio: 1,
                          child: Padding(
                            padding: const EdgeInsets.all(22),
                            child: AnimatedBuilder(
                              animation: Listenable.merge([_ripple, _push]),
                              builder: (context, child) => CustomPaint(painter: _BeadsPainter(t, _push.value, _ripple.value, c), child: child),
                              child: Center(
                                child: FractionallySizedBox(
                                  widthFactor: .62, heightFactor: .62,
                                  child: FittedBox(
                                    child: Column(
                                      children: [
                                        Text('${t.inRound}', style: context.t.displayLarge!.copyWith(fontSize: 96, height: 1.05, fontWeight: FontWeight.w700, fontFeatures: const [FontFeature.tabularFigures()])),
                                        Text(context.d(t.atTarget ? l.tsReached : (t.target > 0 ? l.tsOf(t.target) : l.tsNoTarget)), style: context.t.titleMedium!.copyWith(color: t.atTarget ? c.progress : c.inkSoft)),
                                        Text(context.d(t.rounds > 0 && t.target > 0 ? l.tsRounds(t.rounds) : ' '), style: context.t.bodyMedium),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: context.motion(Motion.base),
                  child: SizedBox(height: roomy ? 48 : 26, child: IgnorePointer(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 30), child: Text(t.count == 0 ? l.tsTap : '', key: ValueKey(t.count == 0), textAlign: TextAlign.center, style: context.t.bodyMedium)))),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                  child: Row(
                    children: [
                      IconTap(Icons.undo_rounded, label: l.tsUndo, background: c.card, onTap: t.count == 0 ? null : () { _store.undo(); Feel.light(); }),
                      Expanded(child: Center(child: Pill(context.d(t.target == 0 ? l.tsNoTarget : '${l.tsTarget}: ${t.target}'), icon: Icons.adjust_rounded, onTap: () => _target(context)))),
                      _HoldReset(enabled: t.count > 0, onDone: () {
                        Feel.medium();
                        _store.finish();
                        toast(context, l.tsKept);
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _target(BuildContext context) => showBayanSheet(context, title: context.l.tsTarget, builder: (sheet) => Consumer(
    builder: (sheet, ref, _) {
      final t = ref.watch(tasbihProvider), l = sheet.l;
      const usual = [33, 34, 99, 100];
      void pick(int n) {
        _store.setTarget(n);
        Navigator.pop(sheet);
      }

      return Wrap(
        spacing: 10, runSpacing: 10,
        children: [
          for (final n in usual) Pill('$n', selected: t.target == n, onTap: () => pick(n)),
          Pill(l.tsNoTarget, selected: t.target == 0, onTap: () => pick(0)),
          Pill(t.target == 0 || usual.contains(t.target) ? l.tsCustom : '${t.target}', icon: Icons.edit_outlined, selected: t.target != 0 && !usual.contains(t.target), onTap: () async {
            final n = await _ask(sheet, l.tsCustomTitle, number: true);
            if (n != null && sheet.mounted) pick(int.parse(n));
          }),
        ],
      );
    },
  ));

  Future<void> _choose(BuildContext context) => showBayanSheet(context, title: context.l.tsChoose, builder: (sheet) => Consumer(
    builder: (sheet, ref, _) {
      final t = ref.watch(tasbihProvider), l = sheet.l;
      final beads = ref.watch(duasProvider).value?.beads ?? const <Bead>[];
      Widget? tick(String id) => t.dhikr == id ? Icon(Icons.check_circle_rounded, color: sheet.c.progress) : null;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          RowGroup(
            children: [
              for (final b in beads)
                Pressable(
                  scale: .99, selected: t.dhikr == b.id,
                  onTap: () {
                    _store.choose(b.id, b.target);
                    Navigator.pop(sheet);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(b.ar, textDirection: TextDirection.rtl, style: duaStyle(sheet, 21, height: 1.7)),
                              if (!sheet.isArabic) Text(b.en, style: sheet.t.bodyMedium),
                              Text('${hadithRef(b.book, b.number, sheet.isArabic)}  ·  ${b.target}', style: sheet.t.bodySmall),
                            ],
                          ),
                        ),
                        ?tick(b.id),
                      ],
                    ),
                  ),
                ),
              for (final o in t.own)
                RowItem(
                  title: o.label, subtitle: l.tsOwnNote,
                  trailing: Row(mainAxisSize: MainAxisSize.min, children: [?tick(o.key), IconTap(Icons.delete_outline_rounded, label: '${l.delete}, ${o.label}', color: sheet.c.inkSoft, onTap: () => _store.removeOwn(o))]),
                  onTap: () {
                    _store.choose(o.key, t.target);
                    Navigator.pop(sheet);
                  },
                ),
            ],
          ),
          const SizedBox(height: 12),
          BayanButton(l.tsAddOwn, kind: ButtonKind.soft, icon: Icons.add_rounded, onTap: () async {
            final s = await _ask(sheet, l.tsAddOwn, hint: l.tsOwnHint);
            if (s == null) return;
            await _store.addOwn(s);
            if (sheet.mounted) Navigator.pop(sheet);
          }),
        ],
      );
    },
  ));

  Future<void> _history(BuildContext context) => showBayanSheet(context, title: context.l.tsHistory, builder: (sheet) => Consumer(
    builder: (sheet, ref, _) {
      final t = ref.watch(tasbihProvider), l = sheet.l;
      final beads = {for (final b in ref.watch(duasProvider).value?.beads ?? const <Bead>[]) b.id: b.ar};
      final own = {for (final o in t.own) o.key: o.label};
      if (t.history.isEmpty) return EmptyState(art: Icon(Icons.blur_circular_rounded, size: 52, color: sheet.c.progress), title: l.tsHistoryEmpty, body: l.tsHistoryEmptyBody);
      final today = ref.watch(todayProvider);
      final now = t.count + t.history.where((e) => toDay(e.at) == today).fold<int>(0, (a, e) => a + e.count);
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(sheet.d(l.tsTotal(now)), style: sheet.t.titleLarge),
          const SizedBox(height: 12),
          RowGroup(
            children: [
              for (final e in t.history.take(60))
                RowItem(
                  title: beads[e.dhikr] ?? own[e.dhikr] ?? l.tasbih,
                  subtitle: sheet.d('${DateFormat('d MMM', sheet.isArabic ? 'ar' : 'en').format(e.at)}  ${clockText(sheet, e.at)}'),
                  trailing: Text('${e.count}', style: sheet.t.titleLarge),
                ),
            ],
          ),
        ],
      );
    },
  ));

  Future<String?> _ask(BuildContext context, String title, {String? hint, bool number = false}) => showBayanSheet<String>(context, title: title, builder: (_) => _Ask(hint: hint, number: number));
}

/// Arabic duaa text. Not the Quran face, so the two are never confused.
TextStyle duaStyle(BuildContext context, double size, {double height = 1.9}) =>
    TextStyle(fontFamily: 'IBM Plex Sans Arabic', fontSize: size, height: height, fontWeight: FontWeight.w500, color: context.c.ink);

class _Ask extends StatefulWidget {
  const _Ask({this.hint, required this.number});
  final String? hint;
  final bool number;
  @override
  State<_Ask> createState() => _AskState();
}

class _AskState extends State<_Ask> {
  final _text = TextEditingController();
  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  void _go() {
    final s = _text.text.trim();
    if (s.isEmpty || (widget.number && (int.tryParse(s) ?? 0) < 1)) return;
    Navigator.pop(context, widget.number ? '${int.parse(s)}' : s);
  }

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      TextField(
        controller: _text, autofocus: true, onSubmitted: (_) => _go(), decoration: InputDecoration(hintText: widget.hint),
        keyboardType: widget.number ? TextInputType.number : TextInputType.text,
        inputFormatters: [if (widget.number) ...[FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(5)] else LengthLimitingTextInputFormatter(160)],
      ),
      const SizedBox(height: 14),
      BayanButton(context.l.save, onTap: _go),
    ],
  );
}

/// Starts again only after being held, so a stray touch cannot lose a count.
class _HoldReset extends StatefulWidget {
  const _HoldReset({required this.enabled, required this.onDone});
  final bool enabled;
  final VoidCallback onDone;
  @override
  State<_HoldReset> createState() => _HoldResetState();
}

class _HoldResetState extends State<_HoldReset> with SingleTickerProviderStateMixin {
  late final AnimationController _a = AnimationController(vsync: this, duration: const Duration(milliseconds: 750))
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) {
        widget.onDone();
        _a.animateBack(0, duration: Motion.base);
      }
    });
  @override
  void dispose() {
    _a.dispose();
    super.dispose();
  }

  void _up() {
    if (_a.value > 0 && _a.value < .25 && _a.status == AnimationStatus.forward) toast(context, context.l.tsResetHold);
    if (_a.status == AnimationStatus.forward) _a.animateBack(0, duration: Motion.quick);
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true, enabled: widget.enabled, label: context.l.tsReset, onTap: widget.enabled ? widget.onDone : null,
    child: GestureDetector(
      behavior: HitTestBehavior.opaque, excludeFromSemantics: true,
      onTapDown: widget.enabled ? (_) => _a.forward(from: 0) : (_) {},
      onTapUp: (_) => _up(), onTapCancel: _up,
      child: SizedBox.square(
        dimension: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(width: 44, height: 44, decoration: BoxDecoration(color: context.c.card, shape: BoxShape.circle)),
            AnimatedBuilder(animation: _a, builder: (context, _) => SizedBox.square(dimension: 44, child: CircularProgressIndicator(value: _a.value, strokeWidth: 3, color: context.c.progress, backgroundColor: Colors.transparent))),
            Icon(Icons.restart_alt_rounded, color: widget.enabled ? context.c.ink : context.c.line),
          ],
        ),
      ),
    ),
  );
}

class _BeadsPainter extends CustomPainter {
  _BeadsPainter(this.t, this.push, this.ripple, this.c);
  final Tasbih t;
  final double push, ripple;
  final BayanColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final o = size.center(Offset.zero), r = size.width / 2 - 8;
    final n = t.target == 0 ? 33 : min(t.target, 33);
    final v = t.target == 0 ? (t.count == 0 ? 0.0 : ((t.count - 1) % 33 + 1).toDouble()) : t.inRound * n / t.target;
    final before = max(0.0, v - n / (t.target == 0 ? 33 : t.target));
    final lit = t.count == 0 ? 0.0 : before + (v - before) * Curves.easeOutCubic.transform(push);
    final radius = min(r * .075, r * pi / n * .72);
    // the cord
    canvas.drawCircle(o, r, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.5..color = c.line);
    for (var i = 0; i < n; i++) {
      final a = -pi / 2 + i / n * 2 * pi;
      final k = (lit - i).clamp(0.0, 1.0);
      final p = o + Offset(cos(a), sin(a)) * r;
      canvas.drawCircle(p, radius, Paint()..color = c.page);
      canvas.drawCircle(p, radius, Paint()..color = c.card);
      canvas.drawCircle(p, radius, Paint()..style = PaintingStyle.stroke..strokeWidth = 1.2..color = c.line);
      if (k > 0) {
        final fresh = i == (v.ceil() - 1) && push < 1 ? 1 + .35 * sin(push * pi) : 1.0;
        canvas.drawCircle(p, radius * (.4 + .6 * k) * fresh, Paint()..color = c.progress.withValues(alpha: .25 + .75 * k));
      }
    }
    if (ripple > 0 && ripple < 1) {
      final e = Curves.easeOutCubic.transform(ripple);
      canvas.drawCircle(o, r * (1 + .5 * e), Paint()..style = PaintingStyle.stroke..strokeWidth = 6 * (1 - e) + .5..color = c.gold.withValues(alpha: (1 - ripple) * .8));
    }
  }

  @override
  bool shouldRepaint(_BeadsPainter old) => true;
}
