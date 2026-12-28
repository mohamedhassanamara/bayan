import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/clock.dart';
import '../../data/lesson.dart';
import '../../data/progress.dart';
import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/tree.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/config.dart';
import '../../domain/dates.dart';
import '../../domain/orchard.dart';
import '../../domain/srs.dart';
import '../../services/audio.dart';
import '../../services/feedback.dart';
import '../lesson/check.dart';
import '../lesson/complete.dart';
import '../lesson/stages.dart';

/// Up to five ayahs. Each starts at the level its history asks for and always
/// ends with the learner's own rating.
class ReviewScreen extends ConsumerStatefulWidget {
  const ReviewScreen({super.key});
  @override
  ConsumerState<ReviewScreen> createState() => _ReviewState();
}

class _ReviewState extends ConsumerState<ReviewScreen> {
  late List<AyahRef> _queue;
  late final Recitation _audio;
  var _i = 0, _reciting = false, _nur = 0;
  int? _level;
  Gain? _gain;

  /// A question about the meaning after the recitation, now and then.
  var _wants = false, _asked = false, _stage = 0;

  @override
  void initState() {
    super.initState();
    _audio = ref.read(recitationProvider.notifier);
    _load();
  }

  void _load() {
    _queue = ref.read(dueProvider).take(Srs.sessionSize).toList();
    _i = 0;
    _nur = 0;
    _level = null;
    _prepare();
  }

  void _prepare() {
    _gain = null;
    _asked = false;
    if (_i < _queue.length) {
      final p = ref.read(progressProvider);
      _stage = p.ayahs[_queue[_i]]!.schedule.stage;
      _wants = !p.understood.containsKey(_queue[_i]) || _stage % MeaningRules.every == 0;
    }
    _reciting = _i < _queue.length && ref.read(progressProvider).ayahs[_queue[_i]]!.schedule.reviewLevel == 100;
  }

  @override
  void dispose() {
    Future.microtask(_audio.stop);
    super.dispose();
  }

  void _rate(Rating r) {
    final g = ref.read(progressProvider.notifier).review(_queue[_i], r);
    r == Rating.good ? Feel.correct() : Feel.play(Sfx.stage);
    setState(() {
      _gain = g;
      _nur += g.nur;
      if (g.leveledUp) _level = g.levelAfter;
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    void leave() => context.canPop() ? context.pop() : context.go('/home');
    if (_queue.isEmpty) return _empty(context, leave);
    if (_i >= _queue.length) return _done(context, leave);
    final r = _queue[_i];
    final q = ref.watch(quranProvider);
    final s = q.surah(r.surah);
    final level = ref.watch(progressProvider).ayahs[r]!.schedule.reviewLevel;
    final play = ref.watch(recitationProvider);
    final playing = play.isOn(r) && play.active;
    final plan = ref.watch(lessonPlanProvider((r: r, ar: context.isArabic, attempt: _stage + 1))).value;
    final question = _wants && !_asked ? plan?.pick : null;
    return Scaffold(
      appBar: BayanAppBar(
        close: true, onBack: leave, title: context.d(l.reviewOf(_i + 1, _queue.length)),
        actions: [IconTap(playing ? Icons.stop_rounded : Icons.volume_up_rounded, label: playing ? l.stopListening : l.listenAyah, onTap: () => playing ? _audio.stop() : _audio.playAyah(r))],
      ),
      body: Column(
        children: [
          Padding(padding: const EdgeInsets.fromLTRB(20, 4, 20, 12), child: ProgressBar((_i + (_gain != null ? 1 : 0)) / _queue.length)),
          Expanded(
            child: AnimatedSwitcher(
              duration: context.motion(Motion.base),
              layoutBuilder: (now, before) => Stack(alignment: Alignment.topCenter, children: [...before, ?now]),
              child: SingleChildScrollView(
                key: ValueKey('$_i$_reciting${_gain != null}$_asked'),
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(context.d(l.readingFrom(s.name(context.isArabic), r.ayah)), style: context.t.titleLarge),
                    const SizedBox(height: 4),
                    if (_gain == null) ...[
                      Text(r.ayah > 1 ? context.d(l.reviewAfter(r.ayah - 1)) : l.reviewStart, style: context.t.bodySmall),
                      if (r.ayah > 1) VerseText(s.text(r.ayah - 1), size: 21, color: context.c.inkSoft, ayah: r.ayah - 1),
                      const SizedBox(height: 18),
                      if (_reciting) ReciteCard(r: r, onRate: _rate) else FillBoard(r: r, level: level, onDone: (_) => Future.delayed(const Duration(milliseconds: 900), () => mounted ? setState(() => _reciting = true) : null)),
                    ] else if (question case final pick?) ...[
                      const SizedBox(height: 10),
                      StageTitle(l.pickTitle, l.pickHelp),
                      PickMeaning(r: r, options: pick, onDone: (first) {
                        if (first) ref.read(progressProvider.notifier).markUnderstood(r);
                        Future.delayed(const Duration(milliseconds: 1400), () => mounted ? setState(() => _asked = true) : null);
                      }),
                    ] else ...[
                      const SizedBox(height: 14),
                      VerseText(q.text(r), ayah: r.ayah),
                      const SizedBox(height: 20),
                      Center(child: Pill(context.d(l.reviewNextIn(l.inDays(daysBetween(ref.watch(todayProvider), _gain!.due)))), icon: Icons.replay_rounded, color: context.c.progress, background: context.c.progressSoft)),
                    ],
                  ],
                ),
              ),
            ),
          ),
          if (_gain != null && question == null)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: BayanButton(_i == _queue.length - 1 ? l.done : l.next, onTap: () {
                  _audio.stop();
                  setState(() {
                    _i++;
                    _prepare();
                    if (_i == _queue.length) Feel.play(Sfx.complete);
                  });
                }),
              ),
            ),
        ],
      ),
    );
  }

  Widget _empty(BuildContext context, VoidCallback leave) {
    final l = context.l;
    final p = ref.watch(progressProvider);
    final dates = [for (final a in p.ayahs.values) a.schedule.due]..sort();
    return Scaffold(
      appBar: BayanAppBar(close: true, onBack: leave, title: l.reviewTitle),
      body: EmptyState(
        art: const TreeView(surah: 107, slots: [], states: <SlotState>[]), title: l.reviewEmptyTitle,
        body: dates.isEmpty ? l.reviewEmptyNew : l.reviewEmptyBody(context.d(l.inDays(daysBetween(ref.watch(todayProvider), dates.first)))),
        action: l.navLearn, onAction: () => context.go('/learn'),
      ),
    );
  }

  Widget _done(BuildContext context, VoidCallback leave) {
    final l = context.l;
    final p = ref.watch(progressProvider);
    final s = ref.watch(quranProvider).surah(_queue.last.surah);
    final slots = slotsFor(s.n, s.count, s.units);
    final more = ref.watch(dueProvider).length;
    final streak = ref.watch(streakProvider).current;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        SizedBox(height: 260, child: TreeView(surah: s.n, slots: slots, night: context.isDark ? .6 : 0, states: [for (final x in slots) p.slot(s.n, x)])),
                        const SizedBox(height: 16),
                        Text(l.reviewDoneTitle, style: context.t.displayMedium, textAlign: TextAlign.center),
                        Text(context.d(l.reviewDoneBody(_queue.length)), style: context.t.bodyLarge!.copyWith(color: context.c.inkSoft)),
                        const SizedBox(height: 18),
                        Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
                          Pill('\u2066+$_nur\u2069 ${l.nurGained}', color: context.c.goldInk, background: context.c.goldSoft),
                          if (_level case final n?) Pill(context.d(l.levelUp(n)), icon: Icons.auto_awesome_rounded, color: context.c.goldInk, background: context.c.goldSoft),
                          if (streak > 0) Pill('${context.d(l.streakDays(streak))} ${l.streakLabel}', icon: Icons.wb_sunny_rounded, color: context.c.goldInk, background: context.c.goldSoft),
                        ]),
                      ],
                    ),
                  ),
                ),
              ),
              if (more > 0) BayanButton(l.reviewMore, onTap: () => setState(_load)),
              BayanButton(l.done, kind: more > 0 ? ButtonKind.text : ButtonKind.filled, onTap: leave),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kept for other screens that show a review date.
String reviewDate(BuildContext context, Day d) => dayText(context, d);
