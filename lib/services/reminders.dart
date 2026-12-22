import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart' show PlatformException, MissingPluginException;
import 'package:flutter/widgets.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/clock.dart';
import '../data/prayer.dart';
import '../data/progress.dart';
import '../data/quran.dart';
import '../data/settings.dart';
import '../domain/dates.dart';
import '../domain/khatma.dart';
import '../domain/prayer/times.dart';
import '../domain/reminders.dart';
import '../domain/srs.dart' show AyahRef;
import '../l10n/app_localizations.dart';

String prayerNameOf(AppLocalizations l, PrayerId p) => switch (p) { PrayerId.fajr => l.fajr, PrayerId.dhuhr => l.dhuhr, PrayerId.asr => l.asr, PrayerId.maghrib => l.maghrib, PrayerId.isha => l.isha };

AppLocalizations stringsFor(Settings s) {
  final code = s(Prefs.locale).isEmpty ? WidgetsBinding.instance.platformDispatcher.locale.languageCode : s(Prefs.locale);
  return lookupAppLocalizations(Locale(code == 'ar' ? 'ar' : 'en'));
}

/// Surah name and ayah number only. Verse text never enters a notification.
({String title, String body}) reminderText(AppLocalizations l, Quran q, PlannedReminder r, {int streak = 0}) {
  final ar = l.localeName == 'ar';
  final p = r.prayer == null ? '' : prayerNameOf(l, r.prayer!);
  final refs = [for (final x in r.refs) '${q.surah(x.surah).name(ar)} ${x.ayah}'].join(ar ? '، ' : ', ');
  return switch (r.kind) {
    ReminderKind.prayer => (title: p, body: refs.isEmpty ? l.ntPrayerBody(p) : l.ntRecite(refs, p)),
    ReminderKind.before => (title: l.ntBefore(p, r.minutes), body: ''),
    ReminderKind.anchor => (title: p, body: l.ntRecite(refs, p)),
    ReminderKind.lesson => (title: l.ntLesson, body: r.count > 0 ? l.ntReviews(r.count) : l.ntLessonBody),
    ReminderKind.morning => (title: l.rmMorning, body: l.ntMorningBody),
    ReminderKind.evening => (title: l.rmEvening, body: l.ntEveningBody),
    ReminderKind.khatma => (title: l.ntKhatma, body: l.ntKhatmaBody),
    ReminderKind.kahf => (title: l.ntKahf, body: l.ntKahfBody),
    ReminderKind.streak => (title: l.ntStreak, body: l.ntStreakBody(streak)),
    ReminderKind.renew => (title: l.ntRenew, body: l.ntRenewBody),
  };
}

final reminderConfigProvider = Provider<ReminderConfig>((ref) => ReminderConfig(ref.pref(Prefs.reminders)));

/// The one plan for every notification.
final reminderPlanProvider = Provider<ReminderPlan>((ref) {
  final config = ref.watch(reminderConfigProvider);
  final p = ref.watch(progressProvider);
  final today = ref.watch(todayProvider);
  final goal = ref.pref(Prefs.dailyGoal);
  final activity = p.days[today] ?? const DayActivity();
  final khatma = switch (p.kv['khatma']) { final Map<String, dynamic> k => Khatma.fromJson(k), _ => null };
  final anchors = <PrayerId, List<AyahRef>>{};
  final learned = p.ayahs.entries.where((e) => e.value.prayer != null).toList()..sort((a, b) => b.value.learnedOn.compareTo(a.value.learnedOn));
  for (final e in learned) {
    final id = PrayerId.values.asNameMap()[e.value.prayer!];
    if (id != null && (anchors[id]?.length ?? 0) < 2) (anchors[id] ??= []).add(e.key);
  }
  return planReminders(
    now: ref.read(nowProvider)().toUtc(), today: today, config: config,
    facts: ReminderFacts(
      due: (d) => p.due(d).length, anchors: anchors, khatma: khatma != null && !khatma.finished, khatmaDoneToday: khatma?.doneToday(today) ?? false,
      streak: p.streak(today).current, goalMetToday: activity.goalSteps >= goal, activeToday: activity.active,
    ),
    prayers: (d) => ref.read(prayerDayProvider(dayToLocal(d))),
    // the phone's own clock, so summer time is already in it
    instant: (d, h, m) {
      final x = dayToLocal(d);
      return DateTime(x.year, x.month, x.day, h, m).toUtc();
    },
  );
});

enum NotifyPermission { unknown, granted, denied }

class ReminderStatus {
  const ReminderStatus({this.permission = NotifyPermission.unknown, this.exact = true, this.pending = const [], this.synced});
  final NotifyPermission permission;

  /// Android only: whether exact alarms are allowed.
  final bool exact;

  /// Ids the phone really holds.
  final List<int> pending;
  final DateTime? synced;
}

/// Hands the plan to the phone. Everything pending is replaced together.
class ReminderService extends Notifier<ReminderStatus> {
  final _plugin = FlutterLocalNotificationsPlugin();
  var _ready = false;
  Future<void> _chain = Future.value();
  Timer? _later;

  AndroidFlutterLocalNotificationsPlugin? get _android => Platform.isAndroid ? _plugin.resolvePlatformSpecificImplementation() : null;
  IOSFlutterLocalNotificationsPlugin? get _ios => Platform.isIOS ? _plugin.resolvePlatformSpecificImplementation() : null;

  @override
  ReminderStatus build() {
    ref.onDispose(() => _later?.cancel());
    return const ReminderStatus();
  }

  /// Returns the route of the notification that opened the app, if any.
  Future<String?> start(void Function(String route) onTap) async {
    try {
      await _init(onTap);
      final launch = await _plugin.getNotificationAppLaunchDetails();
      await refresh();
      return launch?.didNotificationLaunchApp ?? false ? launch!.notificationResponse?.payload : null;
    } on PlatformException {
      return null;
    } on MissingPluginException {
      return null;
    }
  }

  Future<void> _init([void Function(String route)? onTap]) async {
    if (_ready) return;
    await _plugin.initialize(
      settings: const InitializationSettings(
        android: AndroidInitializationSettings('ic_notification'),
        iOS: DarwinInitializationSettings(requestAlertPermission: false, requestBadgePermission: false, requestSoundPermission: false),
      ),
      onDidReceiveNotificationResponse: (r) {
        if (r.payload case final p? when p.isNotEmpty) onTap?.call(p);
      },
    );
    _ready = true;
  }

  Future<void> refresh() async {
    if (!_ready) return;
    try {
      final allowed = Platform.isIOS ? (await _ios?.checkPermissions())?.isEnabled ?? false : await _android?.areNotificationsEnabled() ?? false;
      final exact = await _android?.canScheduleExactNotifications() ?? true;
      final held = await _plugin.pendingNotificationRequests();
      if (ref.mounted) state = ReminderStatus(permission: allowed ? NotifyPermission.granted : NotifyPermission.denied, exact: exact, pending: [for (final x in held) x.id], synced: state.synced);
    } on PlatformException {
      // the screen then keeps saying what was last known
    }
  }

  Future<bool> askPermission() async {
    // while the phone asks, the screen does not also say it is missing
    state = ReminderStatus(exact: state.exact, pending: state.pending, synced: state.synced);
    try {
      final ok = Platform.isIOS ? await _ios?.requestPermissions(alert: true, sound: true) : await _android?.requestNotificationsPermission();
      await refresh();
      if (ok ?? false) await sync();
      return ok ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  Future<void> askExact() async {
    await _android?.requestExactAlarmsPermission();
    await refresh();
    await sync();
  }

  Future<void> openSettings() async => _plugin.openAppNotificationSettings();

  /// Many small changes become one update.
  void syncSoon() {
    _later?.cancel();
    _later = Timer(const Duration(milliseconds: 900), sync);
  }

  Future<void> sync() => _chain = _chain.then((_) => _sync()).catchError((Object _) {});

  Future<void> _sync() async {
    if (!_ready || !ref.mounted) return;
    ref.invalidate(reminderPlanProvider);
    final plan = ref.read(reminderPlanProvider);
    await _plugin.cancelAllPendingNotifications();
    if (plan.items.isEmpty) return refresh();
    final l = stringsFor(ref.read(settingsProvider)), q = ref.read(quranProvider);
    final streak = ref.read(progressProvider).streak(ref.read(todayProvider)).current;
    final exact = await _android?.canScheduleExactNotifications() ?? true;
    for (final (i, r) in plan.items.indexed) {
      final t = reminderText(l, q, r, streak: streak);
      await _plugin.zonedSchedule(
        id: 100 + i, title: t.title, body: t.body.isEmpty ? null : t.body, payload: r.route,
        scheduledDate: tz.TZDateTime.from(r.at, tz.UTC), notificationDetails: _details(l, r.kind),
        androidScheduleMode: exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
      );
    }
    if (ref.mounted) state = ReminderStatus(permission: state.permission, exact: exact, synced: DateTime.now());
    await refresh();
  }

  NotificationDetails _details(AppLocalizations l, ReminderKind k) {
    final prayer = k == ReminderKind.prayer || k == ReminderKind.before || k == ReminderKind.anchor;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        prayer ? 'prayer' : 'daily', prayer ? l.ntChPrayer : l.ntChDaily, importance: prayer ? Importance.high : Importance.defaultImportance,
        priority: prayer ? Priority.high : Priority.defaultPriority, color: const Color(0xFF237350), category: AndroidNotificationCategory.reminder,
        // a prayer reminder that has passed says nothing useful
        timeoutAfter: k == ReminderKind.before ? 30 * 60 * 1000 : null,
      ),
      iOS: DarwinNotificationDetails(threadIdentifier: prayer ? 'prayer' : 'daily', interruptionLevel: InterruptionLevel.active),
    );
  }

  /// For the test screen: the next planned one, now or in ten seconds.
  Future<void> sendTest({bool soon = false}) async {
    final l = stringsFor(ref.read(settingsProvider));
    final next = ref.read(reminderPlanProvider).items.where((x) => x.kind != ReminderKind.renew).firstOrNull ?? PlannedReminder(ReminderKind.lesson, DateTime.now().toUtc(), route: '/learn');
    final t = reminderText(l, ref.read(quranProvider), next, streak: ref.read(progressProvider).streak(ref.read(todayProvider)).current);
    final d = _details(l, next.kind);
    if (!soon) return _plugin.show(id: 1, title: t.title, body: t.body.isEmpty ? null : t.body, notificationDetails: d, payload: next.route);
    final exact = await _android?.canScheduleExactNotifications() ?? true;
    await _plugin.zonedSchedule(
      id: 2, title: t.title, body: t.body.isEmpty ? null : t.body, payload: next.route, notificationDetails: d,
      scheduledDate: tz.TZDateTime.now(tz.UTC).add(const Duration(seconds: 10)), androidScheduleMode: exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  /// The background task, with no screen: only plans again.
  Future<void> syncInBackground() async {
    await _init();
    await sync();
  }
}

final reminderServiceProvider = NotifierProvider<ReminderService, ReminderStatus>(ReminderService.new);

/// The phone may have moved to another zone since the app started.
Future<void> readPhoneZone() async {
  try {
    tz.setLocalLocation(tz.getLocation((await FlutterTimezone.getLocalTimezone()).identifier));
  } on Exception {
    // an unknown zone name: device local time still works
  }
}
