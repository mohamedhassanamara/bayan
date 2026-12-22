import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/clock.dart';
import '../../data/progress.dart';
import '../../data/quran.dart';
import '../../design/board.dart';
import '../../design/tokens.dart';
import '../../design/tree.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/orchard.dart';
import '../../domain/placement.dart';
import '../../domain/units.dart';
import '../../services/feedback.dart';
import '../lesson/stages.dart' show boardSize;

/// "I know this": choose a part, answer, and see an honest result.
class PlacementScreen extends ConsumerStatefulWidget {
  const PlacementScreen({super.key, required this.surah, this.unit});
  final int surah;
  final String? unit;
  @override
  ConsumerState<PlacementScreen> createState() => _PlacementState();
}

class _PlacementState extends ConsumerState<PlacementScreen> {
  late final _s = ref.read(quranProvider).surah(widget.surah);
  late final _scopes = testScopes(widget.unit == null ? _s.units : _s.units.where((u) => u.id == widget.unit).toList());
  late final _ayahs = [for (var a = 1; a <= _s.count; a++) TestAyah(a, _s.text(a))];
  late UnitDef _scope = _scopes.firstWhere((u) => ref.read(progressProvider).learnedIn(_s.n, u.from, u.to) < u.length, orElse: () => _scopes.first);
  List<Question>? _qs;
  var _i = 0;
  final _missed = <int>[];
  bool? _passed;

  void _start() => setState(() {
    final seed = ref.read(nowProvider)().millisecondsSinceEpoch & 0x7fffffff;
    _qs = buildTest(_ayahs, sampleScope(_scope.from, _scope.to), seed);
    _i = 0;
    _missed.clear();
    _passed = null;
  });

  void _answered(bool right) {
    if (!right) _missed.add(_qs![_i].ayah);
    if (_i < _qs!.length - 1) {
      setState(() => _i++);
      return;
    }
    final total = _qs!.length, correct = total - _missed.length;
    final pass = isPass(correct, total);
    ref.read(progressProvider.notifier).recordTest(_s.n, _scope.id, _scope.from, _scope.to, correct: correct, total: total, passed: pass);
    Feel.play(pass ? Sfx.complete : Sfx.stage);
    setState(() => _passed = pass);
  }

  Future<void> _skip() async {
    final l = context.l;
    if (!await confirmSheet(context, title: l.knowSkipTitle, body: l.knowSkipBody, action: l.knowSkipAction)) return;
    ref.read(progressProvider.notifier).recordTest(_s.n, _scope.id, _scope.from, _scope.to, correct: 0, total: 0, passed: true, skipped: true);
    if (mounted) _leave();
  }

  void _leave() => context.canPop() ? context.pop() : context.go('/surah/${_s.n}');

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    if (_passed != null) return _result(context);
    if (_qs != null) {
      return PopScope(
        canPop: false,
        onPopInvokedWithResult: (did, _) => did ? null : _ask(),
        child: Scaffold(
          appBar: BayanAppBar(close: true, onBack: _ask, title: context.d(l.reviewOf(_i + 1, _qs!.length))),
          body: Column(
            children: [
              Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 8), child: ProgressBar(_i / _qs!.length)),
              Expanded(
                child: AnimatedSwitcher(
                  duration: context.motion(Motion.base),
                  layoutBuilder: (now, before) => Stack(alignment: Alignment.topCenter, children: [...before, ?now]),
                  child: QuestionView(key: ValueKey(_i), q: _qs![_i], ayahs: _ayahs, onDone: _answered),
                ),
              ),
            ],
          ),
        ),
      );
    }
    final p = ref.watch(progressProvider);
    return Scaffold(
      appBar: BayanAppBar(onBack: _leave),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          Text('${l.knowTitle}\n${_s.name(context.isArabic)}', style: context.t.displayMedium),
          const SizedBox(height: 12),
          Text(l.knowIntro, style: context.t.bodyLarge),
          const SizedBox(height: 6),
          Text(l.knowRule, style: context.t.bodyLarge!.copyWith(color: context.c.inkSoft)),
          if (_scopes.length > 1) ...[
            SectionTitle(l.knowPick),
            RowGroup(
              children: [
                for (final u in _scopes)
                  Semantics(
                    selected: u == _scope,
                    child: RowItem(
                      leading: Icon(u == _scope ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, color: u == _scope ? context.c.progress : context.c.inkSoft),
                      title: context.d(l.ayahRange(u.from, u.to)),
                      subtitle: switch (p.tests['${_s.n}:${u.id}']) {
                        final t? when t.skipped => l.known,
                        final t? => context.d(l.lastTest(t.correct, t.total)),
                        _ => context.d(l.learnedOf(p.learnedIn(_s.n, u.from, u.to), u.length)),
                      },
                      onTap: () => setState(() => _scope = u),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: Column(mainAxisSize: MainAxisSize.min, children: [BayanButton(l.knowStart, onTap: _start), BayanButton(l.knowSkip, kind: ButtonKind.text, onTap: _skip)]),
        ),
      ),
    );
  }

  Future<void> _ask() async {
    final l = context.l;
    if (await confirmSheet(context, title: l.leaveTest, body: l.leaveTestBody, action: l.leaveAction) && mounted) setState(() => _qs = null);
  }

  Widget _result(BuildContext context) {
    final l = context.l;
    final pass = _passed!;
    final total = _qs!.length, right = total - _missed.length;
    final p = ref.watch(progressProvider);
    final slots = slotsFor(_s.n, _s.count, _s.units);
    final after = _scopes.where((u) => u.from > _scope.to && p.learnedIn(_s.n, u.from, u.to) < u.length).firstOrNull;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
                children: [
                  if (pass) SizedBox(height: 250, child: TreeView(surah: _s.n, slots: slots, night: context.isDark ? .6 : 0, states: [for (final x in slots) slotState(x, (a) => p.isLearned(_s.n, a), (a) => p.isMastered(_s.n, a))])),
                  const SizedBox(height: 12),
                  Text(pass ? l.testPassed : l.testMissed, textAlign: pass ? TextAlign.center : TextAlign.start, style: context.t.displayMedium),
                  const SizedBox(height: 8),
                  Text(context.d(pass ? l.testPassedBody(right, total) : l.testMissedBody(right, total)), textAlign: pass ? TextAlign.center : TextAlign.start, style: context.t.bodyLarge),
                  if (!pass)
                    for (final a in _missed) Padding(padding: const EdgeInsets.only(top: 16), child: VerseText(_s.text(a), size: 26, ayah: a, align: TextAlign.start)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                children: [
                  if (!pass) BayanButton(l.testAgain, onTap: _start),
                  if (pass && after != null)
                    BayanButton(l.testNextPart, onTap: () {
                      _scope = after;
                      _start();
                    }),
                  BayanButton(l.backToPath, kind: pass && after == null ? ButtonKind.filled : ButtonKind.text, onTap: _leave),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One question. The first answer counts; the right one is then shown.
class QuestionView extends StatefulWidget {
  const QuestionView({super.key, required this.q, required this.ayahs, required this.onDone});
  final Question q;
  final List<TestAyah> ayahs;
  final ValueChanged<bool> onDone;
  @override
  State<QuestionView> createState() => _QuestionState();
}

class _QuestionState extends State<QuestionView> {
  bool? _right;
  int? _picked;
  var _placed = <int>[];
  var _filled = <int, int>{};
  int? _active;

  TestAyah _a(int n) => widget.ayahs[n - 1];

  void _grade(bool ok) {
    ok ? Feel.correct() : Feel.wrong();
    setState(() => _right = ok);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.c, q = widget.q;
    final a = _a(q.ayah);
    final done = _right != null;
    final (title, body, VoidCallback? check) = switch (q) {
      NextQuestion() => (q.askPrevious ? l.qPrevious : l.qNext, _next(context, q), null),
      RebuildQuestion() => (l.qRebuild(q.ayah), _rebuild(context, q), _placed.length == q.answer.length ? () => _grade(q.check(_placed)) : null),
      FillQuestion() => (l.qFill, _fill(context, q, a), _filled.length == q.hidden.length ? () => _grade(q.check(a.words, _filled)) : null),
      OrderQuestion() => (l.qOrder, _order(context, q), _placed.length == q.items.length ? () => _grade(q.check(_placed, widget.ayahs)) : null),
    };
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Text(context.d(title), style: context.t.titleLarge), const SizedBox(height: 14), body]),
          ),
        ),
        AnimatedSize(
          duration: context.motion(Motion.base), curve: Motion.curve, alignment: Alignment.bottomCenter,
          child: Container(
            width: double.infinity,
            color: done ? (_right! ? c.progressSoft : c.card) : c.page,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (done) ...[
                    Semantics(liveRegion: true, child: Text(_right! ? l.qRight : l.qWrong, style: context.t.titleMedium!.copyWith(color: _right! ? c.progress : c.ink))),
                    if (!_right! && q is! NextQuestion && q is! OrderQuestion) ...[Text(l.qSeeRight, style: context.t.bodySmall), VerseText(a.text, size: 24, ayah: a.n)],
                    const SizedBox(height: 10),
                    BayanButton(l.next, onTap: () => widget.onDone(_right!)),
                  ] else if (q is! NextQuestion)
                    BayanButton(l.qCheck, onTap: check),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _choice(BuildContext context, {required Widget child, required VoidCallback? onTap, Color? border, Color? fill}) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Pressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: context.motion(Motion.quick), width: double.infinity, padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
        decoration: BoxDecoration(color: fill ?? context.c.raised, borderRadius: BorderRadius.circular(18), border: Border.all(color: border ?? context.c.line, width: 1.5)),
        child: child,
      ),
    ),
  );

  Widget _next(BuildContext context, NextQuestion q) {
    final c = context.c;
    return Column(
      children: [
        VerseText(_a(q.ayah).text, size: 28, ayah: q.ayah),
        const SizedBox(height: 16),
        for (final o in q.options)
          _choice(
            context,
            border: _right != null && o == q.answer ? c.progress : (o == _picked && _right == false ? c.clay : null),
            fill: _right != null && o == q.answer ? c.progressSoft : null,
            onTap: _right != null ? null : () {
              _picked = o;
              _grade(q.check(o));
            },
            child: _Clamped(text: _a(o).text),
          ),
      ],
    );
  }

  Widget _rebuild(BuildContext context, RebuildQuestion q) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      if (q.cue case final cue?) Padding(padding: const EdgeInsets.only(bottom: 14), child: VerseText(_a(cue).text, size: 22, color: context.c.inkSoft, ayah: cue)),
      TileBoard(
        size: boardSize(q.tiles.length), answerMinLines: 2, locked: _right != null, good: _right ?? false,
        items: [for (var i = 0; i < _placed.length; i++) Slot(i, tile: _placed[i]), if (_placed.length < q.answer.length) Slot(_placed.length, active: true)],
        tiles: {for (final t in q.tiles) t.id: t.text}, bank: [for (final t in q.tiles) t.id],
        onTile: (id) => setState(() => _placed.contains(id) ? _placed = ([..._placed]..remove(id)) : (_placed.length < q.answer.length ? _placed = [..._placed, id] : null)),
      ),
    ],
  );

  Widget _fill(BuildContext context, FillQuestion q, TestAyah a) {
    final target = _active != null && !_filled.containsKey(_active) ? _active : q.hidden.where((h) => !_filled.containsKey(h)).firstOrNull;
    return TileBoard(
      size: boardSize(a.words.length + 6), locked: _right != null, good: _right ?? false,
      items: [for (var i = 0; i < a.words.length; i++) q.hidden.contains(i) ? Slot(i, tile: _filled[i], active: i == target) : FixedWord(a.words[i])],
      tiles: {for (final t in q.bank) t.id: t.text}, bank: [for (final t in q.bank) t.id],
      onSlot: (s) => setState(() => _active = s),
      onTile: (id) => setState(() {
        if (_filled.containsValue(id)) {
          _filled = {..._filled}..removeWhere((_, v) => v == id);
        } else if (target != null) {
          _filled = {..._filled, target: id};
          _active = null;
        }
      }),
    );
  }

  Widget _order(BuildContext context, OrderQuestion q) => Column(
    children: [
      for (final n in q.items)
        _choice(
          context,
          border: _right == null ? (_placed.contains(n) ? context.c.progress : null) : (_placed.indexOf(n) == q.answer.indexOf(n) ? context.c.progress : context.c.clay),
          onTap: _right != null ? null : () => setState(() => _placed.contains(n) ? _placed = _placed.sublist(0, _placed.indexOf(n)) : _placed = [..._placed, n]),
          child: Row(
            children: [
              AnimatedContainer(
                duration: context.motion(Motion.quick), width: 32, height: 32, alignment: Alignment.center,
                decoration: BoxDecoration(shape: BoxShape.circle, color: _placed.contains(n) ? context.c.progress : context.c.card),
                child: Text(_right != null ? '${q.answer.indexOf(n) + 1}' : (_placed.contains(n) ? '${_placed.indexOf(n) + 1}' : ''), textScaler: TextScaler.noScaling, style: context.t.labelLarge!.copyWith(color: _placed.contains(n) ? context.c.onPrimary : context.c.ink)),
              ),
              const SizedBox(width: 10),
              Expanded(child: _Clamped(text: _a(n).text)),
            ],
          ),
        ),
    ],
  );
}

/// An option in full when short. A long ayah shows its opening words.
class _Clamped extends StatelessWidget {
  const _Clamped({required this.text});
  final String text;
  @override
  Widget build(BuildContext context) => Text(text, textDirection: TextDirection.rtl, maxLines: 2, overflow: TextOverflow.ellipsis, style: verseStyle(context, 23, height: 1.95));
}
