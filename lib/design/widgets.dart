import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/app_localizations.dart';
import '../services/feedback.dart';
import 'tokens.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l => AppLocalizations.of(this);

  /// Always 0-9, in Arabic too: date formatting may return Arabic-Indic digits.
  String d(Object v) => '$v'.replaceAllMapped(RegExp('[\u0660-\u0669]'), (m) => '${m[0]!.codeUnitAt(0) - 0x0660}');
}

/// Anything that can be pressed: dips slightly, springs back.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap, this.onLongPress, this.label, this.selected, this.sound = true, this.scale = .97, this.button = true, this.hint});
  final Widget child;
  final VoidCallback? onTap, onLongPress;
  final String? label, hint;
  final bool? selected;
  final bool sound, button;
  final double scale;
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, lowerBound: -.5, upperBound: 1.5, value: 0);
  void _to(double v) {
    if (context.reduceMotion) return;
    if (v == 1) {
      _c.animateTo(1, duration: Motion.press, curve: Curves.easeOut);
    } else {
      _c.animateWith(SpringSimulation(const SpringDescription(mass: 1, stiffness: 500, damping: 22), _c.value, 0, 0));
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final on = widget.onTap != null || widget.onLongPress != null;
    return Semantics(
      button: widget.button && on,
      enabled: on,
      selected: widget.selected,
      label: widget.label,
      hint: widget.hint,
      excludeSemantics: widget.label != null,
      onTap: widget.label != null ? widget.onTap : null,
      child: FocusableActionDetector(
        enabled: on,
        actions: {ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => widget.onTap?.call())},
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTapDown: on ? (_) => _to(1) : null,
          onTapCancel: on ? () => _to(0) : null,
          onTapUp: on ? (_) => _to(0) : null,
          onTap: widget.onTap == null
              ? null
              : () {
                  if (widget.sound) Feel.tap(context);
                  widget.onTap!();
                },
          onLongPress: widget.onLongPress == null
              ? null
              : () {
                  Feel.pick(context);
                  widget.onLongPress!();
                },
          child: AnimatedBuilder(animation: _c, builder: (_, child) => Transform.scale(scale: 1 - (1 - widget.scale) * _c.value, child: child), child: widget.child),
        ),
      ),
    );
  }
}

enum ButtonKind { filled, soft, text }

class BayanButton extends StatelessWidget {
  const BayanButton(this.label, {super.key, required this.onTap, this.kind = ButtonKind.filled, this.icon, this.expand = true, this.color, this.busy = false, this.dense = false});
  final String label;
  final VoidCallback? onTap;
  final ButtonKind kind;
  final IconData? icon;
  final bool expand, busy, dense;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final off = onTap == null;
    final bg = switch (kind) { ButtonKind.filled => color ?? c.primary, ButtonKind.soft => c.card, ButtonKind.text => Colors.transparent };
    final fg = switch (kind) { ButtonKind.filled => c.onPrimary, _ => color ?? c.ink };
    return Pressable(
      onTap: busy ? null : onTap,
      child: AnimatedContainer(
        duration: context.motion(Motion.quick),
        constraints: BoxConstraints(minHeight: dense ? 44 : 56, minWidth: expand ? double.infinity : 48),
        padding: EdgeInsets.symmetric(horizontal: dense ? 18 : 24, vertical: 8),
        decoration: BoxDecoration(color: off && kind == ButtonKind.filled ? c.line : bg, borderRadius: BorderRadius.circular(30)),
        child: Row(
          mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[Icon(icon, size: 20, color: off ? c.inkSoft : fg), const SizedBox(width: 10)],
            Flexible(
              child: AnimatedSwitcher(
                duration: context.motion(Motion.quick),
                child: Text(label, key: ValueKey(label), textAlign: TextAlign.center, style: (dense ? context.t.labelLarge! : context.t.titleMedium!).copyWith(color: off ? c.inkSoft : fg)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Grouped content on one surface.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(18), this.color});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: context.motion(Motion.base),
    width: double.infinity,
    decoration: BoxDecoration(color: color ?? context.c.card, borderRadius: BorderRadius.circular(Gap.card)),
    clipBehavior: Clip.antiAlias,
    padding: padding,
    child: child,
  );
}

/// Rows on one panel, separated by hairlines.
class RowGroup extends StatelessWidget {
  const RowGroup({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Panel(
    padding: EdgeInsets.zero,
    child: Column(
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) Container(height: 1, margin: const EdgeInsets.symmetric(horizontal: 18), color: context.c.line),
          children[i],
        ],
      ],
    ),
  );
}

class RowItem extends StatelessWidget {
  const RowItem({super.key, required this.title, this.subtitle, this.leading, this.trailing, this.onTap, this.chevron = false});
  final String title;
  final String? subtitle;
  final Widget? leading, trailing;
  final VoidCallback? onTap;
  final bool chevron;
  @override
  Widget build(BuildContext context) {
    final row = ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 60),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        child: Row(
          children: [
            if (leading != null) ...[leading!, const SizedBox(width: 14)],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(title, style: context.t.bodyLarge!.copyWith(fontWeight: FontWeight.w600)),
                  if (subtitle != null && subtitle!.isNotEmpty) Text(subtitle!, style: context.t.bodySmall),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: 12), trailing!],
            if (chevron) ...[const SizedBox(width: 8), Icon(Icons.chevron_right_rounded, color: context.c.inkSoft)],
          ],
        ),
      ),
    );
    return MergeSemantics(child: onTap == null ? row : Pressable(onTap: onTap, scale: .99, child: row));
  }
}

class SwitchRow extends StatelessWidget {
  const SwitchRow({super.key, required this.title, this.subtitle, required this.value, required this.onChanged, this.leading});
  final String title;
  final String? subtitle;
  final bool value;
  final ValueChanged<bool>? onChanged;
  final Widget? leading;
  @override
  Widget build(BuildContext context) => RowItem(
    title: title, subtitle: subtitle, leading: leading,
    onTap: onChanged == null ? null : () => onChanged!(!value),
    trailing: IgnorePointer(child: Switch(value: value, onChanged: onChanged == null ? null : (_) {})),
  );
}

class Pill extends StatelessWidget {
  const Pill(this.text, {super.key, this.icon, this.color, this.background, this.onTap, this.selected = false});
  final String text;
  final IconData? icon;
  final Color? color, background;
  final VoidCallback? onTap;
  final bool selected;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final fg = selected ? c.onPrimary : (color ?? c.ink);
    final body = AnimatedContainer(
      duration: context.motion(Motion.quick),
      constraints: BoxConstraints(minHeight: onTap == null ? 30 : 44),
      padding: EdgeInsets.symmetric(horizontal: onTap == null ? 11 : 16, vertical: 4),
      decoration: BoxDecoration(color: selected ? c.primary : (background ?? c.card), borderRadius: BorderRadius.circular(24)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[Icon(icon, size: 16, color: fg), const SizedBox(width: 6)],
          Flexible(child: Text(text, style: context.t.labelLarge!.copyWith(color: fg, fontWeight: FontWeight.w600))),
        ],
      ),
    );
    return onTap == null ? body : Pressable(onTap: onTap, selected: selected, child: body);
  }
}

/// Two to four choices with a sliding marker.
class Segmented<T> extends StatelessWidget {
  const Segmented({super.key, required this.values, required this.value, required this.onChanged});
  final Map<T, String> values;
  final T value;
  final ValueChanged<T> onChanged;
  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final keys = values.keys.toList();
    final i = keys.indexOf(value);
    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(26)),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              duration: context.motion(Motion.base),
              curve: Motion.curve,
              alignment: AlignmentDirectional(keys.length < 2 ? 0 : -1 + 2 * i / (keys.length - 1), 0),
              child: FractionallySizedBox(
                widthFactor: 1 / keys.length,
                heightFactor: 1,
                child: DecoratedBox(decoration: BoxDecoration(color: c.primary, borderRadius: BorderRadius.circular(22))),
              ),
            ),
          ),
          IntrinsicHeight(
            child: Row(
              children: [
                for (final k in keys)
                  Expanded(
                    child: Pressable(
                      selected: k == value,
                      onTap: () => onChanged(k),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 44),
                        alignment: Alignment.center,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        child: AnimatedDefaultTextStyle(
                          duration: context.motion(Motion.quick),
                          textAlign: TextAlign.center,
                          style: context.t.labelLarge!.copyWith(color: k == value ? c.onPrimary : c.inkSoft, fontWeight: FontWeight.w600),
                          child: FittedBox(fit: BoxFit.scaleDown, child: Text(values[k]!)),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ProgressBar extends StatelessWidget {
  const ProgressBar(this.value, {super.key, this.height = 8, this.color, this.track});
  final double value, height;
  final Color? color, track;
  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: Container(
        height: height,
        color: track ?? context.c.line,
        alignment: AlignmentDirectional.centerStart,
        child: TweenAnimationBuilder<double>(
          tween: Tween(end: value.clamp(0, 1)),
          duration: context.motion(Motion.slow),
          curve: Motion.curve,
          builder: (_, v, _) => FractionallySizedBox(
            widthFactor: v, heightFactor: 1,
            child: DecoratedBox(decoration: BoxDecoration(color: color ?? context.c.progress, borderRadius: BorderRadius.circular(height))),
          ),
        ),
      ),
    ),
  );
}

class Ring extends StatelessWidget {
  const Ring(this.value, {super.key, this.size = 56, this.stroke = 6, this.child, this.color, this.track});
  final double value, size, stroke;
  final Widget? child;
  final Color? color, track;
  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: TweenAnimationBuilder<double>(
      tween: Tween(end: value.clamp(0, 1)),
      duration: context.motion(Motion.slow),
      curve: Motion.curve,
      builder: (_, v, child) => CustomPaint(painter: _RingPainter(v, stroke, color ?? context.c.progress, track ?? context.c.line), child: Center(child: child)),
      child: child,
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v, this.stroke, this.color, this.track);
  final double v, stroke;
  final Color color, track;
  @override
  void paint(Canvas canvas, Size size) {
    final r = (Offset.zero & size).deflate(stroke / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, math.pi * 2, false, p..color = track);
    if (v > 0) canvas.drawArc(r, -math.pi / 2, math.pi * 2 * v, false, p..color = color);
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.v != v || o.color != color || o.track != track;
}

/// A number that counts to its new value.
class CountUp extends StatelessWidget {
  const CountUp(this.value, {super.key, this.style, this.from, this.prefix = ''});
  final int value;
  final int? from;
  final TextStyle? style;
  final String prefix;
  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: (from ?? value).toDouble(), end: value.toDouble()),
    duration: context.motion(const Duration(milliseconds: 700)),
    curve: Motion.curve,
    builder: (_, v, _) => Text(
      context.d('$prefix${v.round()}'),
      textDirection: TextDirection.ltr,
      semanticsLabel: context.d('$prefix$value'),
      style: (style ?? context.t.titleLarge!).copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
    ),
  );
}

/// First-view entrance: rises a little, staggered by [index].
class Appear extends StatefulWidget {
  const Appear({super.key, required this.child, this.index = 0});
  final Widget child;
  final int index;
  @override
  State<Appear> createState() => _AppearState();
}

class _AppearState extends State<Appear> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isDismissed) {
      Future.delayed(Duration(milliseconds: 40 * math.min(widget.index, 6)), () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final a = CurvedAnimation(parent: _c, curve: Motion.curve);
    return FadeTransition(
      opacity: a,
      child: context.reduceMotion ? widget.child : SlideTransition(position: Tween(begin: const Offset(0, .06), end: Offset.zero).animate(a), child: widget.child),
    );
  }
}

/// Shakes its child softly when [trigger] changes.
class Shake extends StatefulWidget {
  const Shake({super.key, required this.trigger, required this.child});
  final int trigger;
  final Widget child;
  @override
  State<Shake> createState() => _ShakeState();
}

class _ShakeState extends State<Shake> with SingleTickerProviderStateMixin {
  late final _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 360));
  @override
  void didUpdateWidget(Shake o) {
    super.didUpdateWidget(o);
    if (o.trigger != widget.trigger && !context.reduceMotion) _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, child) => Transform.translate(offset: Offset(math.sin(_c.value * math.pi * 5) * 6 * (1 - _c.value), 0), child: child),
    child: widget.child,
  );
}

Future<T?> showBayanSheet<T>(BuildContext context, {required WidgetBuilder builder, String? title}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useRootNavigator: true,
  backgroundColor: context.c.page,
  barrierColor: const Color(0x73101E17),
  shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(Gap.sheet))),
  clipBehavior: Clip.antiAlias,
  constraints: BoxConstraints(maxWidth: 640, maxHeight: MediaQuery.sizeOf(context).height * .9),
  builder: (context) => SafeArea(
    top: false,
    child: Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(child: Container(width: 40, height: 5, margin: const EdgeInsets.only(top: 10, bottom: 8), decoration: BoxDecoration(color: context.c.line, borderRadius: BorderRadius.circular(3)))),
          if (title != null) Padding(padding: const EdgeInsets.fromLTRB(20, 6, 20, 10), child: Semantics(header: true, child: Text(title, style: context.t.titleLarge))),
          Flexible(child: SingleChildScrollView(padding: const EdgeInsets.fromLTRB(20, 4, 20, 20), child: Builder(builder: builder))),
        ],
      ),
    ),
  ),
);

Future<bool> confirmSheet(BuildContext context, {required String title, required String body, required String action, bool danger = false}) async =>
    await showBayanSheet<bool>(
      context,
      title: title,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(body, style: context.t.bodyLarge),
          const SizedBox(height: 22),
          BayanButton(action, color: danger ? context.c.clay : null, onTap: () => Navigator.pop(context, true)),
          const SizedBox(height: 8),
          BayanButton(context.l.cancel, kind: ButtonKind.text, onTap: () => Navigator.pop(context, false)),
        ],
      ),
    ) ??
    false;

void toast(BuildContext context, String text, {String? action, VoidCallback? onAction}) {
  final c = context.c;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      elevation: 0,
      persist: false,
      backgroundColor: c.ink,
      duration: const Duration(seconds: 3),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      content: Text(text, style: context.t.labelLarge!.copyWith(color: c.page)),
      action: action == null ? null : SnackBarAction(label: action, textColor: c.goldSoft, onPressed: onAction ?? () {}),
    ));
}

class BayanAppBar extends StatelessWidget implements PreferredSizeWidget {
  const BayanAppBar({super.key, this.title, this.actions = const [], this.onBack, this.close = false});
  final String? title;
  final List<Widget> actions;
  final VoidCallback? onBack;
  final bool close;
  @override
  Size get preferredSize => const Size.fromHeight(60);
  @override
  Widget build(BuildContext context) {
    final can = onBack != null || Navigator.canPop(context);
    return SafeArea(
      bottom: false,
      child: SizedBox(
        height: 60,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          child: Row(
            children: [
              if (can)
                IconTap(close ? Icons.close_rounded : Icons.arrow_back_rounded, label: close ? context.l.close : context.l.back, onTap: onBack ?? () => Navigator.maybePop(context))
              else
                const SizedBox(width: 12),
              const SizedBox(width: 4),
              Expanded(
                child: title == null
                    ? const SizedBox()
                    : Semantics(header: true, child: Text(title!, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.titleLarge!.copyWith(fontSize: 20))),
              ),
              ...actions,
            ],
          ),
        ),
      ),
    );
  }
}

/// A 48-point icon button with a spoken label.
class IconTap extends StatelessWidget {
  const IconTap(this.icon, {super.key, required this.label, required this.onTap, this.color, this.background, this.size = 24, this.selected});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final Color? color, background;
  final double size;
  final bool? selected;
  @override
  Widget build(BuildContext context) => Pressable(
    label: label, onTap: onTap, selected: selected, scale: .9,
    child: SizedBox.square(
      dimension: 48,
      child: Center(
        child: AnimatedContainer(
          duration: context.motion(Motion.quick),
          width: background == null ? 48 : 44, height: background == null ? 48 : 44,
          decoration: BoxDecoration(color: background, shape: BoxShape.circle),
          child: AnimatedSwitcher(
            duration: context.motion(Motion.quick),
            transitionBuilder: (w, a) => ScaleTransition(scale: a, child: FadeTransition(opacity: a, child: w)),
            child: Icon(icon, key: ValueKey(icon), size: size, color: onTap == null ? context.c.line : (color ?? context.c.ink)),
          ),
        ),
      ),
    ),
  );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.art, required this.title, required this.body, this.action, this.onAction});
  final Widget art;
  final String title, body;
  final String? action;
  final VoidCallback? onAction;
  @override
  Widget build(BuildContext context) => Center(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(32),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(height: 170, width: 200, child: art),
          const SizedBox(height: 20),
          Text(title, style: context.t.titleLarge, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(body, style: context.t.bodyLarge!.copyWith(color: context.c.inkSoft), textAlign: TextAlign.center),
          if (action != null) ...[const SizedBox(height: 22), BayanButton(action!, onTap: onAction, expand: false)],
        ],
      ),
    ),
  );
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(top: 26, bottom: 10),
    child: Row(children: [Expanded(child: Semantics(header: true, child: Text(text, style: context.t.titleMedium))), ?trailing]),
  );
}
