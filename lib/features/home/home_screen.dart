import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../data/clock.dart';
import '../../data/course.dart';
import '../../data/prayer.dart';
import '../../data/progress.dart';
import '../../data/quran.dart';
import '../../data/settings.dart';
import '../../design/sky.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../domain/dates.dart';
import '../../domain/prayer/times.dart';
import '../../l10n/app_localizations.dart';

String prayerName(AppLocalizations l, PrayerId p) => switch (p) {
  PrayerId.fajr => l.fajr,
  PrayerId.dhuhr => l.dhuhr,
  PrayerId.asr => l.asr,
  PrayerId.maghrib => l.maghrib,
  PrayerId.isha => l.isha,
};

String clockText(BuildContext context, DateTime t) {
  final h24 = MediaQuery.alwaysUse24HourFormatOf(context);
  final s = DateFormat(h24 ? 'HH:mm' : 'h:mm a', context.isArabic ? 'ar' : 'en').format(t);
  return context.d(s);
}

String untilText(BuildContext context, Duration d) {
  final m = (d.inSeconds / 60).ceil();
  if (m <= 0) return context.l.nowLabel;
  return context.d(m < 60 ? context.l.inMinutes(m) : context.l.inHoursMinutes(m ~/ 60, m % 60));
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sky = ref.watch(prayerProvider.select((p) => p.sky));
    final colors = SkyColors.at(sky.phase);
    final light = colors.ink.computeLuminance() > .5;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: light ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(child: _SkyHeader(colors: colors)),
            SliverToBoxAdapter(child: _NextAction(ground: colors.ground)),
            SliverPadding(padding: const EdgeInsets.fromLTRB(20, 22, 20, 28), sliver: SliverList.list(children: const [_Today(), _Doors()])),
          ],
        ),
      ),
    );
  }
}

class _SkyHeader extends ConsumerWidget {
  const _SkyHeader({required this.colors});
  final SkyColors colors;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(prayerProvider);
    final h = ref.watch(hijriProvider);
    final top = MediaQuery.paddingOf(context).top;
    final screen = MediaQuery.sizeOf(context).height;
    final ink = colors.ink;
    final date = DateFormat('EEEE d MMMM', context.isArabic ? 'ar' : 'en').format(p.now);
    return SizedBox(
      height: top + (screen * .34).clamp(210, 330),
      child: SkyView(
        moment: p.sky, moonAge: h.hDay, horizon: .84, textSide: true,
        child: Pressable(
          onTap: () => context.push(p.real ? '/prayer' : '/prayer/place'),
          scale: .995,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, top + 12, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(context.d('$date  ·  ${h.hDay} ${hijriMonth(context, h.hMonth)}'), style: context.t.labelLarge!.copyWith(color: ink)),
                const SizedBox(height: 14),
                if (p.real) ...[
                  Text(prayerName(context.l, p.next.id), style: context.t.displayMedium!.copyWith(color: ink, fontSize: 36, height: 1.2)),
                  Text(
                    '${clockText(context, p.local(p.next.at))}  ·  ${untilText(context, p.until)}',
                    style: context.t.titleMedium!.copyWith(color: ink, fontWeight: FontWeight.w600),
                  ),
                ] else ...[
                  Text(context.l.setCityTitle, style: context.t.displayMedium!.copyWith(color: ink)),
                  SizedBox(width: MediaQuery.sizeOf(context).width * .56, child: Text(context.l.setCityBody, style: context.t.titleMedium!.copyWith(color: ink, fontWeight: FontWeight.w600))),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

String hijriMonth(BuildContext context, int m) => (context.isArabic
    ? const ['محرم', 'صفر', 'ربيع الأول', 'ربيع الآخر', 'جمادى الأولى', 'جمادى الآخرة', 'رجب', 'شعبان', 'رمضان', 'شوال', 'ذو القعدة', 'ذو الحجة']
    : const ['Muharram', 'Safar', "Rabi' al-Awwal", "Rabi' al-Akhir", 'Jumada al-Ula', 'Jumada al-Akhirah', 'Rajab', "Sha'ban", 'Ramadan', 'Shawwal', "Dhu al-Qi'dah", 'Dhu al-Hijjah'])[m - 1];

/// The main action stands on the near hill, part of the same picture.
class _NextAction extends ConsumerWidget {
  const _NextAction({required this.ground});
  final Color ground;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final step = ref.watch(nextStepProvider);
    final q = ref.watch(quranProvider);
    const cream = Color(0xFFFDF8EA);
    final r = step.ref;
    final name = r == null ? '' : q.surah(r.surah).name(context.isArabic);
    final (eyebrow, title, action, go) = switch (step.kind) {
      NextKind.review => (l.homeReviewBody, context.d(l.homeReviewTitle(step.due)), l.homeReviewAction, '/review'),
      NextKind.resume => (l.homeResumeEyebrow, context.d(l.readingFrom(name, r!.ayah)), l.homeResumeAction, '/lesson/${r.surah}/${r.ayah}'),
      NextKind.lesson => (l.homeLessonEyebrow, context.d(l.readingFrom(name, r!.ayah)), l.homeLessonAction, '/lesson/${r.surah}/${r.ayah}'),
      NextKind.allDone => (l.homeAllDoneBody, l.homeAllDone, l.homeOpenReader, '/read'),
    };
    return AnimatedContainer(
      duration: context.motion(const Duration(milliseconds: 900)),
      // the shadow closes the hairline between the two slivers
      decoration: BoxDecoration(color: ground, borderRadius: const BorderRadius.vertical(bottom: Radius.circular(Gap.sheet)), boxShadow: [BoxShadow(color: ground, offset: const Offset(0, -1.5))]),
      padding: const EdgeInsets.fromLTRB(20, 2, 20, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(eyebrow, style: context.t.labelLarge!.copyWith(color: cream.withValues(alpha: .82))),
          const SizedBox(height: 2),
          AnimatedSwitcher(
            duration: context.motion(Motion.base),
            layoutBuilder: (a, b) => Stack(alignment: AlignmentDirectional.centerStart, children: [...b, ?a]),
            child: Text(title, key: ValueKey(title), style: context.t.displayMedium!.copyWith(color: cream, fontSize: 28, height: context.isArabic ? 1.5 : 1.25)),
          ),
          const SizedBox(height: 16),
          Pressable(
            onTap: () => context.push(go),
            child: Container(
              constraints: const BoxConstraints(minHeight: 58),
              padding: const EdgeInsets.symmetric(horizontal: 22),
              alignment: Alignment.center,
              decoration: BoxDecoration(color: cream, borderRadius: BorderRadius.circular(30)),
              child: Text(action, style: context.t.titleMedium!.copyWith(color: const Color(0xFF193326))),
            ),
          ),
          if (step.kind == NextKind.review && r != null)
            Pressable(
              onTap: () => context.push('/lesson/${r.surah}/${r.ayah}'),
              child: Container(
                height: 48, width: double.infinity, alignment: Alignment.center,
                child: Text(l.homeOrLearn, style: context.t.labelLarge!.copyWith(color: cream, fontWeight: FontWeight.w600)),
              ),
            ),
        ],
      ),
    );
  }
}

class _Today extends ConsumerWidget {
  const _Today();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final p = ref.watch(progressProvider);
    final today = ref.watch(todayProvider);
    final streak = ref.watch(streakProvider);
    final goal = ref.pref(Prefs.dailyGoal);
    final done = p.days[today]?.goalSteps ?? 0;
    final met = done >= goal;
    return Pressable(
      onTap: () => context.push('/stats'),
      scale: .985,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Ring(
            done / goal, size: 84, stroke: 9, color: met ? context.c.gold : null,
            child: AnimatedSwitcher(
              duration: context.motion(Motion.base),
              transitionBuilder: (w, a) => ScaleTransition(scale: a, child: w),
              child: met
                  ? Icon(Icons.check_rounded, key: const ValueKey('met'), size: 34, color: context.c.goldInk)
                  : Text(context.d('$done/$goal'), key: ValueKey(done), style: context.t.titleMedium, textScaler: TextScaler.noScaling),
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(met ? l.goalDone : l.goalLabel, style: context.t.bodySmall),
                Text(
                  streak.current == 0 ? l.streakStart : '${context.d(l.streakDays(streak.current))} ${l.streakLabel}',
                  style: context.t.titleMedium,
                ),
                const SizedBox(height: 10),
                WeekRow(days: [for (var i = 6; i >= 0; i--) addDays(today, -i)]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Seven suns: filled when practised, a soft ring on a rest day.
class WeekRow extends ConsumerWidget {
  const WeekRow({super.key, required this.days});
  final List<Day> days;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(progressProvider);
    final rest = ref.watch(streakProvider).restDays.toSet();
    final c = context.c;
    final fmt = DateFormat('EEEEE', context.isArabic ? 'ar' : 'en');
    return ExcludeSemantics(
      child: Row(
        children: [
          for (final d in days)
            Expanded(
              child: Column(
                children: [
                  AnimatedContainer(
                    duration: context.motion(Motion.base),
                    width: 22, height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: (p.days[d]?.active ?? false) ? c.gold : (rest.contains(d) || (p.days[d]?.excused ?? false) ? c.goldSoft : c.card),
                      border: Border.all(color: d == days.last ? c.gold : Colors.transparent, width: 2),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(fmt.format(dayToLocal(d)), textScaler: TextScaler.noScaling, style: context.t.bodySmall!.copyWith(fontSize: 12)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Quiet ways into the rest of the day.
class _Doors extends ConsumerWidget {
  const _Doors();
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final q = ref.watch(quranProvider);
    final p = ref.watch(prayerProvider);
    final last = ref.watch(progressProvider.select((x) => x.kv['lastRead'])) as Map<String, dynamic>?;
    final now = p.now.toUtc();
    final morning = !now.isBefore(p.day.fajr) && now.isBefore(p.day.dhuhr);
    final evening = !now.isBefore(p.day.asr) && now.isBefore(p.day.isha);
    final s = last?['s'] as int? ?? 1, a = last?['a'] as int? ?? 1;
    Widget icon(IconData i, Color bg, Color fg) => Container(width: 44, height: 44, decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)), child: Icon(i, color: fg, size: 23));
    final c = context.c;
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Column(
        children: [
          RowGroup(
            children: [
              if (morning || evening)
                RowItem(
                  leading: icon(morning ? Icons.wb_twilight_rounded : Icons.nights_stay_outlined, c.goldSoft, c.goldInk),
                  title: morning ? l.morningAdhkar : l.eveningAdhkar,
                  subtitle: p.real ? l.adhkarNow(clockText(context, p.local(morning ? p.day.dhuhr : p.day.isha))) : null,
                  chevron: true, onTap: () => context.push('/adhkar/${morning ? 'morning' : 'evening'}'),
                ),
              RowItem(
                leading: icon(Icons.auto_stories_outlined, c.progressSoft, c.progress),
                title: last == null ? l.homeOpenReader : l.continueReading,
                subtitle: context.d(l.readingFrom(q.surah(s).name(context.isArabic), a)),
                chevron: true, onTap: () => context.push('/reader/$s/$a'),
              ),
              RowItem(leading: icon(Icons.blur_circular_rounded, c.progressSoft, c.progress), title: l.tasbih, chevron: true, onTap: () => context.push('/tasbih')),
            ],
          ),
        ],
      ),
    );
  }
}
