import 'dart:math' as math;

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import '../services/feedback.dart';
import 'tokens.dart';
import 'widgets.dart' show L10nContext;
import 'verse.dart';

/// Something on the answer lines: a fixed word, or a place for a tile.
sealed class BoardItem {
  const BoardItem();
}

class FixedWord extends BoardItem {
  const FixedWord(this.text);
  final String text;
}

class Slot extends BoardItem {
  const Slot(this.id, {this.tile, this.active = false});
  final int id;
  final int? tile;
  final bool active;
}

/// Word tiles that lift, fly and settle with springs. The caller owns the
/// state; the board only draws where everything is and reports taps and drops.
class TileBoard extends StatefulWidget {
  const TileBoard({super.key, required this.items, required this.tiles, required this.bank, required this.onTile, this.onSlot, this.wrong, this.wrongCount = 0, this.hinted, this.size = 28, this.locked = false, this.answerMinLines = 1, this.good = false});
  final List<BoardItem> items;

  /// Tile id to text.
  final Map<int, String> tiles;

  /// Bank order. Tiles that were placed keep their gap so nothing jumps.
  final List<int> bank;

  /// Tapped, or dropped on the answer lines.
  final ValueChanged<int> onTile;
  final ValueChanged<int>? onSlot;
  final int? wrong;
  final int wrongCount;
  final int? hinted;
  final double size;
  final bool locked, good;
  final int answerMinLines;
  @override
  State<TileBoard> createState() => _TileBoardState();
}

class _TileBoardState extends State<TileBoard> {
  static const _padX = 13.0, _gap = 9.0;

  Size _measure(BuildContext context, String text, TextScaler scaler) {
    final p = TextPainter(text: TextSpan(text: text, style: verseStyle(context, widget.size, height: 1.9)), textDirection: TextDirection.rtl, textScaler: scaler)..layout();
    final s = p.size;
    p.dispose();
    return s;
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final c = context.c;
      final w = box.maxWidth;
      final scaler = MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3);
      final sizes = {for (final e in widget.tiles.entries) e.key: _measure(context, e.value, scaler)};
      final lineH = _measure(context, 'ب', scaler).height + 22;
      Size tileSize(int id) => Size(math.min(sizes[id]!.width + _padX * 2, w), lineH);

      // answer lines, right to left
      final slotRects = <int, Rect>{}, fixed = <(String, Rect)>[];
      final placedAt = <int, Offset>{};
      var x = w, y = 0.0;
      for (final it in widget.items) {
        final iw = switch (it) {
          FixedWord(:final text) => _measure(context, text, scaler).width + 10,
          Slot(:final tile) => tile == null ? 64.0 : tileSize(tile).width,
        };
        if (x - iw < -.5 && x < w) {
          x = w;
          y += lineH + _gap;
        }
        final r = Rect.fromLTWH(x - iw, y, iw, lineH);
        switch (it) {
          case FixedWord(:final text):
            fixed.add((text, r));
          case Slot(:final id, :final tile):
            slotRects[id] = r;
            if (tile != null) placedAt[tile] = r.topLeft;
        }
        x -= iw + 7;
      }
      final answerH = math.max(y + lineH, widget.answerMinLines * (lineH + _gap)) + 10;

      // bank, right to left, rows centred
      final bankAt = <int, Offset>{};
      final top = answerH + 26;
      var row = <int>[], rowW = 0.0, by = top;
      void flush() {
        var bx = w - (w - rowW) / 2;
        for (final id in row) {
          final tw = tileSize(id).width;
          bankAt[id] = Offset(bx - tw, by);
          bx -= tw + _gap;
        }
        row = [];
        rowW = 0;
        by += lineH + _gap;
      }

      for (final id in widget.bank) {
        final tw = tileSize(id).width;
        if (row.isNotEmpty && rowW + _gap + tw > w) flush();
        rowW += (row.isEmpty ? 0 : _gap) + tw;
        row.add(id);
      }
      if (row.isNotEmpty) flush();
      final height = widget.bank.isEmpty ? answerH : by;

      return AnimatedContainer(
        duration: context.motion(Motion.base),
        curve: Motion.curve,
        height: height,
        width: w,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            for (final (t, r) in fixed)
              Positioned.fromRect(rect: r, child: Transform.translate(offset: Offset(0, -widget.size * .26), child: Center(child: Text(t, textDirection: TextDirection.rtl, textScaler: scaler, softWrap: false, overflow: TextOverflow.visible, style: verseStyle(context, widget.size, height: 1.9))))),
            for (final it in widget.items)
              if (it case Slot(:final id, tile: null, :final active))
                AnimatedPositioned(
                  key: ValueKey('slot$id'),
                  duration: context.motion(Motion.quick), curve: Motion.curve,
                  left: slotRects[id]!.left, top: slotRects[id]!.top + 6, width: slotRects[id]!.width, height: lineH - 12,
                  child: Semantics(
                    button: widget.onSlot != null, selected: active, label: context.l.emptyPlace(id + 1),
                    child: GestureDetector(
                      onTap: widget.onSlot == null ? null : () => widget.onSlot!(id),
                      child: AnimatedContainer(
                        duration: context.motion(Motion.quick),
                        decoration: BoxDecoration(color: active ? c.progressSoft : c.card, borderRadius: BorderRadius.circular(Gap.tile), border: Border.all(color: active ? c.progress : c.line, width: active ? 2 : 1.5)),
                      ),
                    ),
                  ),
                ),
            for (final id in widget.bank)
              if (placedAt.containsKey(id))
                Positioned(
                  left: bankAt[id]!.dx, top: bankAt[id]!.dy + 5, width: tileSize(id).width, height: lineH - 10,
                  child: DecoratedBox(decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(Gap.tile))),
                ),
            for (final id in widget.tiles.keys)
              if (placedAt[id] != null || bankAt[id] != null)
                _FlyingTile(
                  key: ValueKey('tile$id'),
                  text: widget.tiles[id]!, target: placedAt[id] ?? bankAt[id]!, size: tileSize(id), scaler: scaler, fontSize: widget.size,
                  placed: placedAt.containsKey(id), good: widget.good, hinted: widget.hinted == id,
                  shake: widget.wrong == id ? widget.wrongCount : 0, locked: widget.locked,
                  onTap: () => widget.onTile(id),
                  onDrop: (at) {
                    if (!placedAt.containsKey(id) && at.dy < answerH + 8) {
                      widget.onTile(id);
                    } else if (placedAt.containsKey(id) && at.dy > answerH) {
                      widget.onTile(id);
                    }
                  },
                ),
          ],
        ),
      );
    },
  );
}

class _FlyingTile extends StatefulWidget {
  const _FlyingTile({super.key, required this.text, required this.target, required this.size, required this.scaler, required this.fontSize, required this.placed, required this.good, required this.hinted, required this.shake, required this.locked, required this.onTap, required this.onDrop});
  final String text;
  final Offset target;
  final Size size;
  final TextScaler scaler;
  final double fontSize;
  final bool placed, good, hinted, locked;
  final int shake;
  final VoidCallback onTap;
  final ValueChanged<Offset> onDrop;
  @override
  State<_FlyingTile> createState() => _FlyingTileState();
}

class _FlyingTileState extends State<_FlyingTile> with TickerProviderStateMixin {
  late final _x = AnimationController.unbounded(vsync: this, value: widget.target.dx);
  late final _y = AnimationController.unbounded(vsync: this, value: widget.target.dy);
  late final _lift = AnimationController(vsync: this, duration: Motion.quick);
  late final _shake = AnimationController(vsync: this, duration: const Duration(milliseconds: 380));
  bool _dragging = false;

  void _go(Offset to, [Offset v = Offset.zero]) {
    if (context.reduceMotion) {
      _x.value = to.dx;
      _y.value = to.dy;
      return;
    }
    _x.animateWith(SpringSimulation(Motion.tile, _x.value, to.dx, v.dx));
    _y.animateWith(SpringSimulation(Motion.tile, _y.value, to.dy, v.dy));
  }

  @override
  void didUpdateWidget(_FlyingTile o) {
    super.didUpdateWidget(o);
    if (o.target != widget.target && !_dragging) {
      _go(widget.target);
      if (o.placed != widget.placed && !context.reduceMotion) _lift.forward(from: .6).then((_) => mounted ? _lift.reverse() : null);
    }
    if (o.shake != widget.shake && widget.shake > 0 && !context.reduceMotion) _shake.forward(from: 0);
  }

  @override
  void dispose() {
    _x.dispose();
    _y.dispose();
    _lift.dispose();
    _shake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final settled = widget.placed;
    return AnimatedBuilder(
      animation: Listenable.merge([_x, _y, _lift, _shake]),
      builder: (_, child) => Positioned(
        left: _x.value + math.sin(_shake.value * math.pi * 5) * 6 * (1 - _shake.value), top: _y.value + 4, width: widget.size.width, height: widget.size.height - 8,
        child: Transform.scale(scale: 1 + _lift.value * .06, child: child),
      ),
      child: Semantics(
        button: true, label: widget.text, excludeSemantics: true, enabled: !widget.locked, onTap: widget.locked ? null : widget.onTap,
        child: GestureDetector(
          onTap: widget.locked ? null : widget.onTap,
          onPanStart: widget.locked
              ? null
              : (_) {
                  _dragging = true;
                  Feel.light();
                  _lift.forward();
                },
          onPanUpdate: (d) {
            _x.value += d.delta.dx;
            _y.value += d.delta.dy;
          },
          onPanEnd: (d) {
            _dragging = false;
            _lift.reverse();
            final at = Offset(_x.value + widget.size.width / 2, _y.value + widget.size.height / 2);
            widget.onDrop(at);
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (mounted) _go(widget.target, d.velocity.pixelsPerSecond);
            });
          },
          onPanCancel: () {
            _dragging = false;
            _lift.reverse();
          },
          child: AnimatedBuilder(
            animation: _lift,
            builder: (_, child) => AnimatedContainer(
              duration: context.motion(Motion.quick),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: widget.good && settled ? c.progressSoft : (widget.hinted ? c.goldSoft : c.raised),
                borderRadius: BorderRadius.circular(Gap.tile),
                border: Border.all(color: widget.good && settled ? c.progress : (widget.hinted ? c.gold : c.line), width: widget.hinted ? 2 : 1.5),
                boxShadow: _lift.value > 0 ? [BoxShadow(color: const Color(0xFF193326).withValues(alpha: .18 * _lift.value), blurRadius: 18 * _lift.value, offset: Offset(0, 8 * _lift.value))] : const [],
              ),
              child: child,
            ),
            // the font sits low on its line: lift it to the middle of the tile
            child: Transform.translate(offset: Offset(0, -widget.fontSize * .26), child: Text(widget.text, textDirection: TextDirection.rtl, textScaler: widget.scaler, softWrap: false, overflow: TextOverflow.visible, style: verseStyle(context, widget.fontSize, height: 1.9))),
          ),
        ),
      ),
    );
  }
}
