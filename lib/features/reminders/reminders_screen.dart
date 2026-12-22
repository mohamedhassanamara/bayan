import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:material_ui/material_ui.dart';

import '../../data/clock.dart';
import '../../data/prayer.dart';
import '../../data/progress.dart';
import '../../data/quran.dart';
import '../../data/settings.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../domain/config.dart';
import '../../domain/dates.dart';
import '../../domain/prayer/times.dart';
import '../../domain/reminders.dart';
import '../../l10n/app_localizations.dart';
import '../../services/feedback.dart';
import '../../services/reminders.dart';
import '../home/home_screen.dart' show clockText, prayerName;
import '../prayer/prayer_settings.dart' show StepperRow;

/// Turning something on is the moment to ask for permission, not before.
Future<void> setReminders(WidgetRef ref, Map<String, dynamic> values) async {
  ref.put(Prefs.reminders, <String, dynamic>{...ref.read(settingsProvider)(Prefs.reminders), ...values});
  if (values.values.contains(true) && ref.read(reminderServiceProvider).permission != NotifyPermission.granted) await ref.read(reminderServiceProvider.notifier).askPermission();
}

String reminderName(AppLocalizations l, ReminderKind k) => switch (k) {
  ReminderKind.lesson => l.rmLesson, ReminderKind.morning => l.rmMorning, ReminderKind.evening => l.rmEvening, ReminderKind.khatma => l.rmKhatma,
  ReminderKind.kahf => l.rmKahf, ReminderKind.streak => l.rmStreak, ReminderKind.anchor => l.rmAnchor, _ => l.rmPrayers,
};

String whenText(BuildContext context, When w) => w.prayer == null
    ? clockText(context, DateTime(2000, 1, 1, w.hour, w.minute))
    : w.after == 0 ? context.l.rmAfter0(prayerName(context.l, w.prayer!)) : context.d(context.l.rmAfterN(w.after, prayerName(context.l, w.prayer!)));

class RemindersScreen extends ConsumerStatefulWidget {
  const RemindersScreen({super.key});
  @override
  ConsumerState<RemindersScreen> createState() => _RemindersState();
}

class _RemindersState extends ConsumerState<RemindersScreen> {
  late final AppLifecycleListener _life = AppLifecycleListener(onResume: () => ref.read(reminderServiceProvider.notifier).refresh());
  @override
  void initState() {
    super.initState();
    _life;
  }

  @override
  void dispose() {
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.c;
    final cfg = ref.watch(reminderConfigProvider);
    final p = ref.watch(prayerProvider);
    final khatma = ref.watch(progressProvider.select((x) => x.kv['khatma'])) != null;
    void put(Map<String, dynamic> v) => setReminders(ref, v);
    return Scaffold(
      appBar: BayanAppBar(title: l.reminders),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
        children: [
          Text(l.rmIntro, style: context.t.bodyMedium),
          const SizedBox(height: 14),
          PermissionNote(show: cfg.any),
          SectionTitle(l.rmPrayers),
          if (!p.real)
            RowGroup(children: [RowItem(title: l.rmNeedPlace, subtitle: l.placeTitle, chevron: true, onTap: () => context.push('/prayer/place'))])
          else
            RowGroup(
              children: [
                for (final id in PrayerId.values)
                  _Row(
                    title: prayerName(l, id), on: cfg.prayerOn(id), onSwitch: (v) => put({'p.${id.name}': v}),
                    subtitle: '${clockText(context, p.local(p.day.of(id)))}${cfg.before(id) > 0 ? '  ·  ${context.d(l.rmBeforeN(cfg.before(id)))}' : ''}',
                    onEdit: () => _before(context, id),
                  ),
                _Row(title: l.rmAnchor, subtitle: l.rmAnchorBody, on: cfg.on(ReminderKind.anchor), onSwitch: (v) => put({'anchor.on': v})),
              ],
            ),
          SectionTitle(l.rmYours),
          RowGroup(
            children: [
              for (final k in timedReminders)
                _Row(
                  title: reminderName(l, k), on: cfg.on(k), onSwitch: (v) => put({'${k.name}.on': v}),
                  subtitle: [whenText(context, cfg.when(k)), if (k == ReminderKind.khatma && !khatma) l.rmKhatmaNone, if (k == ReminderKind.streak) l.rmStreakBody].join('\n'),
                  onEdit: () => _when(context, k),
                ),
            ],
          ),
          SectionTitle(l.rmQuietLimits),
          RowGroup(
            children: [
              SwitchRow(title: l.rmQuiet, subtitle: l.rmQuietBody, value: cfg.quiet, onChanged: (v) => put({'quiet.on': v ? null : false})),
              if (cfg.quiet)
                for (final (key, name, w) in [('quiet.from', l.rmFrom, cfg.quietFrom), ('quiet.to', l.rmTo, cfg.quietTo)])
                  RowItem(title: name, trailing: Text(whenText(context, w), style: context.t.titleMedium!.copyWith(color: c.progress)), onTap: () async {
                    final t = await _clock(context, w);
                    if (t != null) put({key: '$t'});
                  }),
              StepperRow(title: l.rmMax, subtitle: l.rmMaxBody, value: cfg.dailyMax, shown: '${cfg.dailyMax}', min: 1, max: 8, onChanged: (n) => put({'max': n == ReminderRules.dailyMax ? null : n})),
            ],
          ),
          const SizedBox(height: 18),
          BayanButton(l.rmTest, icon: Icons.fact_check_outlined, onTap: () => context.push('/reminders/test')),
        ],
      ),
    );
  }

  Future<When?> _clock(BuildContext context, When w) async {
    final t = await showTimePicker(context: context, initialTime: TimeOfDay(hour: w.hour, minute: w.minute));
    return t == null ? null : When.time(t.hour, t.minute);
  }

  Future<void> _before(BuildContext context, PrayerId id) => showBayanSheet(context, title: '${context.l.rmBefore}: ${prayerName(context.l, id)}', builder: (_) => Consumer(
    builder: (context, ref, _) {
      final now = ref.watch(reminderConfigProvider).before(id);
      return Wrap(
        spacing: 10, runSpacing: 10,
        children: [
          for (final n in const [0, 5, 10, 15, 20, 30, 45])
            Pill(n == 0 ? context.l.rmBeforeNone : context.d(context.l.rmBeforeN(n)), selected: now == n, onTap: () {
              setReminders(ref, {'b.${id.name}': n, 'p.${id.name}': true});
              Navigator.pop(context);
            }),
        ],
      );
    },
  ));

  Future<void> _when(BuildContext context, ReminderKind k) => showBayanSheet(context, title: reminderName(context.l, k), builder: (_) => Consumer(
    builder: (context, ref, _) {
      final l = context.l, w = ref.watch(reminderConfigProvider).when(k);
      final hasPlace = ref.watch(hasPlaceProvider);
      void put(When x) => setReminders(ref, {'${k.name}.at': '$x', '${k.name}.on': true});
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Segmented(values: {false: l.rmTime, true: l.rmAfterPrayer}, value: w.prayer != null, onChanged: (after) => put(after ? const When.afterPrayer(PrayerId.maghrib, 20) : const When.time(20, 0))),
          const SizedBox(height: 16),
          AnimatedSize(
            duration: context.motion(Motion.base), curve: Motion.curve, alignment: Alignment.topCenter,
            child: w.prayer == null
                ? Pressable(
                    onTap: () async {
                      if (await _clock(context, w) case final t?) put(t);
                    },
                    child: Panel(child: Center(child: Text(whenText(context, w), style: context.t.displayMedium))),
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(spacing: 8, runSpacing: 8, children: [for (final p in PrayerId.values) Pill(prayerName(l, p), selected: w.prayer == p, onTap: () => put(When.afterPrayer(p, w.after)))]),
                      const SizedBox(height: 14),
                      Wrap(spacing: 8, runSpacing: 8, children: [for (final n in const [0, 10, 20, 30, 45, 60, 90]) Pill('+$n', selected: w.after == n, onTap: () => put(When.afterPrayer(w.prayer!, n)))]),
                      const SizedBox(height: 14),
                      Text(whenText(context, w), textAlign: TextAlign.center, style: context.t.titleMedium),
                      if (!hasPlace) Text(l.rmNeedPlace, textAlign: TextAlign.center, style: context.t.bodyMedium),
                    ],
                  ),
          ),
          const SizedBox(height: 18),
          BayanButton(l.done, onTap: () => Navigator.pop(context)),
        ],
      );
    },
  ));
}

/// Text opens the details, the switch only switches.
class _Row extends StatelessWidget {
  const _Row({required this.title, required this.subtitle, required this.on, required this.onSwitch, this.onEdit});
  final String title, subtitle;
  final bool on;
  final ValueChanged<bool> onSwitch;
  final VoidCallback? onEdit;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Pressable(
          onTap: onEdit ?? () => onSwitch(!on), scale: .99,
          child: Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(18, 11, 8, 11),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: context.t.bodyLarge!.copyWith(fontWeight: FontWeight.w600)),
                Text(subtitle, style: context.t.bodySmall!.copyWith(color: on && onEdit != null ? context.c.progress : context.c.inkSoft)),
              ],
            ),
          ),
        ),
      ),
      Semantics(label: title, child: Switch(value: on, onChanged: (v) {
        Feel.light();
        onSwitch(v);
      })),
      const SizedBox(width: 18),
    ],
  );
}

/// Says plainly what is missing before a reminder can arrive.
class PermissionNote extends ConsumerWidget {
  const PermissionNote({super.key, this.show = true});
  final bool show;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final s = ref.watch(reminderServiceProvider), service = ref.read(reminderServiceProvider.notifier);
    final denied = show && s.permission == NotifyPermission.denied, late = show && !denied && !s.exact;
    return AnimatedSize(
      duration: context.motion(Motion.base), curve: Motion.curve, alignment: Alignment.topCenter,
      child: !denied && !late
          ? const SizedBox(width: double.infinity)
          : Panel(
              color: context.c.goldSoft,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(denied ? l.rmAllow : l.rmExact, style: context.t.titleMedium),
                  const SizedBox(height: 4),
                  Text(denied ? l.rmAllowBody : l.rmExactBody, style: context.t.bodyMedium),
                  const SizedBox(height: 12),
                  BayanButton(denied ? l.rmAllow : l.rmExact, dense: true, expand: false, onTap: () async {
                    if (late) return service.askExact();
                    // once refused, the phone no longer shows its question
                    if (!await service.askPermission() && context.mounted) toast(context, l.rmDenied, action: l.rmOpenSettings, onAction: service.openSettings);
                  }),
                ],
              ),
            ),
    );
  }
}

/// Exactly what is planned, and whether the phone really holds it.
class ReminderTestScreen extends ConsumerStatefulWidget {
  const ReminderTestScreen({super.key});
  @override
  ConsumerState<ReminderTestScreen> createState() => _ReminderTestState();
}

class _ReminderTestState extends ConsumerState<ReminderTestScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => ref.read(reminderServiceProvider.notifier).sync());
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.c, code = context.isArabic ? 'ar' : 'en';
    final plan = ref.watch(reminderPlanProvider), s = ref.watch(reminderServiceProvider), service = ref.read(reminderServiceProvider.notifier);
    final q = ref.watch(quranProvider), today = ref.watch(todayProvider), streak = ref.watch(streakProvider).current;
    final held = s.pending.where((id) => id >= 100).length;
    String day(DateTime at) {
      final d = toDay(at);
      return d == today ? l.nextToday : d == addDays(today, 1) ? l.tomorrow : context.d(DateFormat('EEEE d MMMM', code).format(at));
    }

    Widget row(PlannedReminder r, {bool off = false}) {
      final t = reminderText(l, q, r, streak: streak);
      return Opacity(opacity: off ? .6 : 1, child: RowItem(title: context.d(t.title), subtitle: context.d(t.body), trailing: Text(clockText(context, r.at.toLocal()), style: context.t.titleMedium!.copyWith(fontFeatures: const [FontFeature.tabularFigures()]))));
    }

    final days = <String, List<PlannedReminder>>{};
    for (final r in plan.items) {
      (days[day(r.at.toLocal())] ??= []).add(r);
    }
    Widget status(bool ok, String good, String bad) => Row(children: [Icon(ok ? Icons.check_circle_rounded : Icons.error_outline_rounded, size: 20, color: ok ? c.progress : c.clay), const SizedBox(width: 10), Expanded(child: Text(ok ? good : bad, style: context.t.bodyMedium!.copyWith(color: c.ink)))]);
    return Scaffold(
      appBar: BayanAppBar(title: l.rmTest),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
        children: [
          Text(context.d(l.rmPlanned(plan.items.length)), style: context.t.displayMedium),
          if (plan.items.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 4), child: Text(l.rmPlannedUntil(day(plan.items.last.at.toLocal())), style: context.t.bodyMedium)),
          const SizedBox(height: 14),
          if (s.permission != NotifyPermission.unknown) status(s.permission == NotifyPermission.granted, l.rmStatusOk, l.rmAllowBody),
          if (Platform.isAndroid && s.exact) Padding(padding: const EdgeInsets.only(top: 6), child: status(s.exact, l.rmStatusExactOk, l.rmExactBody)),
          if (s.synced != null && held != plan.items.length)
            Pressable(onTap: service.sync, child: Padding(padding: const EdgeInsets.only(top: 6), child: status(false, '', context.d(l.rmMismatch(held, plan.items.length))))),
          const SizedBox(height: 12),
          const PermissionNote(),
          const SizedBox(height: 6),
          BayanButton(l.rmSendNow, icon: Icons.notifications_active_outlined, onTap: () async {
            if (!await _allowed(service)) return;
            await service.sendTest();
            if (context.mounted) toast(context, l.rmSent);
          }),
          BayanButton(l.rmSendSoon, kind: ButtonKind.text, onTap: () async {
            if (!await _allowed(service)) return;
            await service.sendTest(soon: true);
            if (context.mounted) toast(context, l.rmSoon);
          }),
          if (plan.items.isEmpty) Padding(padding: const EdgeInsets.only(top: 20), child: EmptyState(art: Icon(Icons.notifications_none_rounded, size: 52, color: c.progress), title: l.rmNothing, body: l.rmNothingBody)),
          for (final e in days.entries) ...[SectionTitle(e.key), RowGroup(children: [for (final r in e.value) row(r)])],
          if (plan.held.isNotEmpty) ...[
            SectionTitle(l.rmHeld),
            Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(l.rmHeldBody, style: context.t.bodyMedium)),
            RowGroup(children: [for (final r in plan.held.take(6)) row(r, off: true)]),
          ],
          if (Platform.isAndroid) ...[
            SectionTitle(l.rmBattery),
            Panel(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l.rmBatteryBody, style: context.t.bodyMedium), const SizedBox(height: 10), BayanButton(l.rmOpenSettings, kind: ButtonKind.soft, dense: true, expand: false, onTap: service.openSettings)])),
          ],
        ],
      ),
    );
  }

  Future<bool> _allowed(ReminderService service) async {
    if (ref.read(reminderServiceProvider).permission == NotifyPermission.granted || await service.askPermission()) return true;
    if (mounted) toast(context, context.l.rmDenied, action: context.l.rmOpenSettings, onAction: service.openSettings);
    return false;
  }
}

/// The onboarding step: three plain offers, all off until chosen.
class ReminderOffers extends ConsumerWidget {
  const ReminderOffers({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, cfg = ref.watch(reminderConfigProvider), place = ref.watch(hasPlaceProvider);
    return RowGroup(
      children: [
        if (place) SwitchRow(title: l.wRemPrayers, value: PrayerId.values.every(cfg.prayerOn), onChanged: (v) => setReminders(ref, {for (final p in PrayerId.values) 'p.${p.name}': v})),
        SwitchRow(title: l.wRemLesson, subtitle: whenText(context, place ? cfg.when(ReminderKind.lesson) : const When.time(20, 0)), value: cfg.on(ReminderKind.lesson), onChanged: (v) => setReminders(ref, {'lesson.on': v, if (!place) 'lesson.at': '20:00'})),
        SwitchRow(title: l.wRemAdhkar, subtitle: place ? null : context.d('${clockText(context, DateTime(2000, 1, 1, 7))}  ·  ${clockText(context, DateTime(2000, 1, 1, 17))}'), value: cfg.on(ReminderKind.morning) && cfg.on(ReminderKind.evening), onChanged: (v) => setReminders(ref, {'morning.on': v, 'evening.on': v, if (!place) ...{'morning.at': '07:00', 'evening.at': '17:00'}})),
      ],
    );
  }
}
