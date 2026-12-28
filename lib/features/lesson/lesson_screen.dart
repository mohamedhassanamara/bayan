import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/course.dart';
import '../../data/lesson.dart';
import '../../data/progress.dart';
import '../../data/quran.dart';
import '../../data/settings.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../domain/course.dart';
import '../../domain/srs.dart';
import '../../services/audio.dart';
import '../../services/feedback.dart';
import '../learn/path.dart';
import '../understand/surah_intro.dart';
import 'check.dart';
import 'complete.dart';
import 'draft.dart';
import 'stages.dart';

class LessonScreen extends ConsumerStatefulWidget {
  const LessonScreen({super.key, required this.r});
  final AyahRef r;
  @override
  ConsumerState<LessonScreen> createState() => _LessonState();
}

class _LessonState extends ConsumerState<LessonScreen> {
  late final LessonDraft _d = switch (ref.read(progressProvider).drafts[widget.r]) { final j? => LessonDraft.fromJson(j), _ => LessonDraft() };
  final _scroll = ScrollController();
  late final Recitation _audio;
  Gain? _gain;
  var _forward = true;

  /// Before the first lesson of a surah: what the sources say about it.
  late var _intro = _first;
  bool get _first {
    final p = ref.read(progressProvider), s = widget.r.surah;
    return p.learnedIn(s) == 0 && !p.drafts.containsKey(widget.r) && !((p.kv['introSeen'] as List?)?.contains(s) ?? false);
  }

  @override
  void initState() {
    super.initState();
    _audio = ref.read(recitationProvider.notifier);
  }

  @override
  void dispose() {
    // after this frame: providers may not change while the tree is closing
    Future.microtask(_audio.stop);
    _scroll.dispose();
    super.dispose();
  }

  void _save() => ref.read(progressProvider.notifier).saveDraft(widget.r, _d.toJson());

  void _saveAndShow() {
    _save();
    setState(() {});
  }

  void _go(int stage) {
    _audio.stop();
    setState(() {
      _forward = stage > _d.stage;
      if (stage > _d.reached) {
        _d.reached = stage;
        Feel.play(Sfx.stage);
        Feel.medium();
      }
      _d
        ..stage = stage
        ..part = 0;
    });
    _save();
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _part(int part) {
    _audio.stop();
    setState(() {
      _forward = part > _d.part;
      _d.part = part;
    });
    Feel.light();
    _save();
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _finish() {
    _audio.stop();
    final g = ref.read(progressProvider.notifier).completeLesson(
      widget.r, prayer: _d.prayer, actions: _d.actions, journal: _d.journal, fadingLevelsPassed: _d.ratings.length,
      stats: {'scrambleMistakes': _d.slips, 'scrambleSeconds': _d.seconds, 'fading': {for (final e in _d.ratings.entries) '${e.key}': e.value.name}},
    );
    Feel.play(Sfx.complete);
    Feel.heavy();
    setState(() => _gain = g);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = ref.watch(quranProvider).surah(widget.r.surah);
    if (_gain case final g?) return LessonComplete(r: widget.r, gain: g, next: _next());
    if (_intro) {
      return SurahIntroScreen(surah: widget.r.surah, onStart: () {
        final store = ref.read(progressProvider.notifier);
        store.setKv('introSeen', [...?(ref.read(progressProvider).kv['introSeen'] as List?), widget.r.surah]);
        setState(() => _intro = false);
      });
    }
    final p = ref.watch(recitationProvider);
    final plan = ref.watch(lessonPlanProvider((r: widget.r, ar: context.isArabic, attempt: 0))).value;
    final challenge = plan?.challenge;
    final names = [l.stageMeaning, l.stageOrder, l.stageMemory, l.stageListen, l.stageLive];
    final playing = p.isOn(widget.r) && p.active;
    final (label, ready) = switch (_d.stage) {
      0 when _d.part == 0 => (l.toMeaning, true),
      0 when _d.part == 1 => (l.toWords, true),
      0 when _d.part == 2 => (l.toCheck, true),
      0 => (l.toOrder, _d.check.done || _d.reached > 0 || plan != null && !plan.hasCheck),
      1 => (l.toMemory, _d.ordered || _d.reached > 1),
      2 => (l.toListen, _d.ratings.containsKey(100) || _d.reached > 2),
      3 when _d.part == 0 && challenge != null => (l.toChallenge, true),
      3 => (l.toLive, _d.part == 0 || _d.challenged || _d.reached > 3),
      _ => (l.finishLesson, true),
    };
    return Scaffold(
      appBar: BayanAppBar(
        close: true, onBack: () => context.canPop() ? context.pop() : context.go('/learn'), title: context.d(l.readingFrom(s.name(context.isArabic), widget.r.ayah)),
        actions: [
          Hero(tag: 'ayah-${s.n}-${widget.r.ayah}', child: OliveNode(look: NodeLook.active, mark: context.d(widget.r.ayah), size: 30)),
          IconTap(playing ? Icons.stop_rounded : Icons.volume_up_rounded, label: playing ? l.stopListening : l.listenAyah, onTap: () => playing ? _audio.stop() : _audio.playAyah(widget.r, speed: ref.readPref(Prefs.speed))),
        ],
      ),
      body: Column(
        children: [
          Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 10), child: StageBar(stage: _d.stage, reached: _d.reached, names: names, onTap: (i) => i <= _d.reached ? _go(i) : null)),
          Expanded(
            child: AnimatedSwitcher(
              duration: context.motion(Motion.base),
              switchInCurve: Motion.curve,
              layoutBuilder: (now, before) => Stack(alignment: Alignment.topCenter, children: [...before, ?now]),
              transitionBuilder: (w, a) => FadeTransition(
                opacity: a,
                child: context.reduceMotion ? w : SlideTransition(position: Tween(begin: Offset((_forward ? .06 : -.06) * (context.isArabic ? -1 : 1), 0), end: Offset.zero).animate(a), child: w),
              ),
              child: SingleChildScrollView(
                key: ValueKey((_d.stage, _d.part)), controller: _scroll, padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                child: switch (_d.stage) {
                  0 => MeaningStage(r: widget.r, d: _d, save: _saveAndShow),
                  1 => OrderStage(r: widget.r, d: _d, save: _saveAndShow),
                  2 => MemoryStage(r: widget.r, d: _d, save: _saveAndShow, onDone: () => _go(3)),
                  3 when _d.part == 1 && challenge != null => ChallengeView(r: widget.r, challenge: challenge, done: _d.challenged, onDone: () {
                    _d.challenged = true;
                    _saveAndShow();
                  }),
                  3 => ListenStage(r: widget.r),
                  _ => LiveStage(r: widget.r, d: _d, save: _save),
                },
              ),
            ),
          ),
          AnimatedSize(
            duration: context.motion(Motion.base), curve: Motion.curve, alignment: Alignment.topCenter,
            child: ready
                ? SafeArea(top: false, child: Padding(padding: const EdgeInsets.fromLTRB(20, 8, 20, 12), child: BayanButton(label, onTap: () => _d.stage == 4 ? _finish() : (_d.stage == 0 && _d.part < MeaningStage.parts - 1 || _d.stage == 3 && _d.part == 0 && challenge != null ? _part(_d.part + 1) : _go(_d.stage + 1)))))
                : const SizedBox(width: double.infinity),
          ),
        ],
      ),
    );
  }

  AyahRef? _next() {
    final q = ref.read(quranProvider), p = ref.read(progressProvider), r = widget.r;
    for (var a = r.ayah + 1; a <= q.surah(r.surah).count; a++) {
      if (!p.isLearned(r.surah, a)) return (surah: r.surah, ayah: a);
    }
    return ref.read(nextStepProvider).ref ?? firstUnfinished(q.counts, p.isLearned);
  }
}

/// Five steps along a small branch. A leaf unrolls when a step is reached.
class StageBar extends StatelessWidget {
  const StageBar({super.key, required this.stage, required this.reached, required this.names, required this.onTap});
  final int stage, reached;
  final List<String> names;
  final ValueChanged<int> onTap;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      for (var i = 0; i < names.length; i++)
        Expanded(
          child: Semantics(
            label: context.d(context.l.stageOf(i + 1, names.length, names[i])), selected: i == stage, button: i <= reached, excludeSemantics: true,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => onTap(i),
              child: Column(
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(end: i < reached || i == stage ? 1 : 0),
                    duration: context.motion(Motion.slow), curve: Curves.easeOutBack,
                    builder: (_, v, _) => SizedBox(height: 26, width: double.infinity, child: CustomPaint(painter: _LeafStep(v, i, i <= reached, context.c))),
                  ),
                  Text(names[i], maxLines: 1, overflow: TextOverflow.fade, softWrap: false, textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.1), style: context.t.bodySmall!.copyWith(color: i == stage ? context.c.ink : context.c.inkSoft, fontWeight: i == stage ? FontWeight.w700 : FontWeight.w500)),
                ],
              ),
            ),
          ),
        ),
    ],
  );
}

class _LeafStep extends CustomPainter {
  _LeafStep(this.v, this.i, this.reached, this.c);
  final double v;
  final int i;
  final bool reached;
  final BayanColors c;
  @override
  void paint(Canvas canvas, Size s) {
    final y = s.height * .72;
    canvas.drawLine(Offset(0, y), Offset(s.width, y), Paint()..strokeWidth = 3..color = reached ? const Color(0xFF8A7455) : c.line);
    final o = Offset(s.width / 2, y);
    if (v <= .01) {
      canvas.drawCircle(o, 4, Paint()..color = c.line);
      return;
    }
    // the leaf unrolls out of the branch
    canvas
      ..save()
      ..translate(o.dx, o.dy)
      ..rotate(-.5 + (1 - v) * 1.6)
      ..scale(v.clamp(0, 1.2), v.clamp(0, 1.2) * (.3 + .7 * v.clamp(0, 1)));
    canvas.drawPath(Path()..moveTo(0, 0)..quadraticBezierTo(10, -13, 26, -5)..quadraticBezierTo(13, 7, 0, 0)..close(), Paint()..color = c.progress);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_LeafStep o) => o.v != v || o.reached != reached || o.c != c;
}
