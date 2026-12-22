import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../data/clock.dart';
import '../../data/progress.dart';
import '../../data/quran.dart';
import '../../data/settings.dart';
import '../../design/tokens.dart';
import '../../design/tree.dart';
import '../../design/widgets.dart';
import '../../domain/dates.dart';
import '../../domain/gamification.dart';
import '../../domain/orchard.dart';
import '../../domain/srs.dart';
import '../../l10n/app_localizations.dart';
import '../../services/feedback.dart';

String dayText(BuildContext context, Day d) => context.d(DateFormat('EEE d MMM', context.isArabic ? 'ar' : 'en').format(dayToLocal(d)));

String badgeName(AppLocalizations l, BadgeId b) => switch (b) {
  BadgeId.firstAyah => l.badgeFirstAyah,
  BadgeId.firstSurah => l.badgeFirstSurah,
  BadgeId.streak7 => l.badgeStreak7,
  BadgeId.streak30 => l.badgeStreak30,
  BadgeId.ayahs100 => l.badgeAyahs100,
  BadgeId.juzAmma => l.badgeJuzAmma,
  BadgeId.firstTestOut => l.badgeFirstTest,
};

/// The surah's own tree grows and the new olive swells into place.
class LessonComplete extends ConsumerStatefulWidget {
  const LessonComplete({super.key, required this.r, required this.gain, required this.next});
  final AyahRef r;
  final Gain gain;
  final AyahRef? next;
  @override
  ConsumerState<LessonComplete> createState() => _CompleteState();
}

class _CompleteState extends ConsumerState<LessonComplete> {
  late final bool _bloom;
  @override
  void initState() {
    super.initState();
    final s = ref.read(quranProvider).surah(widget.r.surah);
    final slot = slotsFor(s.n, s.count, s.units).firstWhere((x) => widget.r.ayah >= x.from && widget.r.ayah <= x.to);
    // a repeated ayah has bloomed already
    _bloom = widget.gain.firstTime;
    if (_bloom) Future.delayed(const Duration(milliseconds: 700), () => mounted ? Feel.play(Sfx.bloom) : null);
    Future.microtask(() => ref.read(progressProvider.notifier).markBloomed([slot.id]));
    if (widget.gain.streak > widget.gain.streakBefore) {
      Future.delayed(const Duration(milliseconds: 1700), () => mounted ? Feel.play(Sfx.streak) : null);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, g = widget.gain, r = widget.r;
    final p = ref.watch(progressProvider);
    final s = ref.watch(quranProvider).surah(r.surah);
    final slots = slotsFor(s.n, s.count, s.units);
    final mine = slots.indexWhere((x) => r.ayah >= x.from && r.ayah <= x.to);
    final goal = ref.pref(Prefs.dailyGoal);
    final days = daysBetween(ref.watch(todayProvider), g.due);
    Widget stat(int i, Widget top, String label) => Expanded(child: Appear(index: i + 3, child: Column(children: [SizedBox(height: 44, child: Center(child: top)), const SizedBox(height: 4), Text(label, textAlign: TextAlign.center, style: context.t.bodySmall)])));
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                child: Column(
                  children: [
                    SizedBox(
                      height: (MediaQuery.sizeOf(context).height * .38).clamp(180, 360),
                      child: Hero(
                        tag: 'tree-${s.n}',
                        child: TreeView(surah: s.n, slots: slots, blooming: {if (_bloom) mine}, night: context.isDark ? .6 : 0, states: [for (final x in slots) slotState(x, (a) => p.isLearned(s.n, a), (a) => p.isMastered(s.n, a))]),
                      ),
                    ),
                    const SizedBox(height: 14),
                    Appear(index: 1, child: Text(context.d(g.firstTime ? l.completeTitle(r.ayah) : l.completeAgain), textAlign: TextAlign.center, style: context.t.displayMedium)),
                    Appear(index: 2, child: Text('${s.name(context.isArabic)} · ${context.d(l.learnedOf(p.learnedIn(s.n), s.count))}', style: context.t.bodyLarge!.copyWith(color: context.c.inkSoft))),
                    const SizedBox(height: 26),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        stat(0, CountUp(g.nur, from: 0, prefix: '+', style: context.t.titleLarge!.copyWith(color: context.c.goldInk)), l.nurGained),
                        stat(1, _SunRise(up: g.streak > g.streakBefore, child: CountUp(g.streak, from: g.streakBefore)), l.streakLabel),
                        stat(2, Ring(g.goalSteps / goal, size: 42, stroke: 5, color: g.goalSteps >= goal ? context.c.gold : null, child: Text(context.d(g.goalSteps), textScaler: TextScaler.noScaling, style: context.t.labelLarge)), g.goalSteps >= goal ? l.goalDone : l.goalLabel),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Appear(
                      index: 6,
                      child: Wrap(
                        alignment: WrapAlignment.center, spacing: 8, runSpacing: 8,
                        children: [
                          Pill(context.d((g.firstTime ? l.firstReview : l.nextReview)(l.inDays(days))), icon: Icons.replay_rounded),
                          if (g.leveledUp) Pill(context.d(l.levelUp(g.levelAfter)), icon: Icons.auto_awesome_rounded, color: context.c.goldInk, background: context.c.goldSoft),
                          for (final b in g.newBadges) Pill('${l.badgeEarned}: ${badgeName(l, b)}', icon: Icons.workspace_premium_rounded, color: context.c.goldInk, background: context.c.goldSoft),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
              child: Column(
                children: [
                  if (widget.next case final n?) ...[
                    BayanButton(l.nextAyah, onTap: () => context.pushReplacement('/lesson/${n.surah}/${n.ayah}')),
                    BayanButton(l.backToPath, kind: ButtonKind.text, onTap: () => _leave(context)),
                  ] else
                    BayanButton(l.backToPath, onTap: () => _leave(context)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _leave(BuildContext context) => context.canPop() ? context.pop() : context.go('/learn');
}

/// The streak's sun disc rises one notch.
class _SunRise extends StatelessWidget {
  const _SunRise({required this.up, required this.child});
  final bool up;
  final Widget child;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      TweenAnimationBuilder<double>(
        tween: Tween(begin: up ? 0 : 1, end: 1), duration: context.motion(const Duration(milliseconds: 1500)), curve: const Interval(.45, 1, curve: Curves.easeOutBack),
        builder: (_, v, _) => ClipRect(child: SizedBox(width: 26, height: 26, child: Transform.translate(offset: Offset(0, 24 * (1 - v)), child: Icon(Icons.wb_sunny_rounded, color: context.c.gold, size: 24)))),
      ),
      const SizedBox(width: 6),
      child,
    ],
  );
}
