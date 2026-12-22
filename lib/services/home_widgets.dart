import 'dart:convert';

import 'package:flutter_riverpod/misc.dart' show ProviderListenable;
import 'package:home_widget/home_widget.dart';
import 'package:timezone/timezone.dart' as tz;

import '../data/clock.dart';
import '../data/prayer.dart';
import '../data/progress.dart';
import '../data/quran.dart';
import '../data/course.dart';
import '../data/settings.dart';
import '../domain/dates.dart';
import '../domain/prayer/times.dart';
import 'reminders.dart';

const _group = 'group.app.bayan.bayan';
const androidPrayerWidget = 'app.bayan.bayan.PrayerWidget', androidGoalWidget = 'app.bayan.bayan.GoalWidget';

/// Several days of times, so the widgets stay right while the app is closed.
/// No coordinates leave the app: only the finished times.
Map<String, dynamic> homeWidgetData(T Function<T>(ProviderListenable<T>) read) {
  final s = read(settingsProvider), l = stringsFor(s), ar = l.localeName == 'ar';
  final p = read(progressProvider), today = read(todayProvider), view = read(prayerProvider);
  final here = view.local(view.now.toUtc());
  final prayers = [
    if (view.real)
      for (var i = 0; i < 8; i++)
        if (read(prayerDayProvider(DateTime(here.year, here.month, here.day + i))) case final d?)
          for (final id in PrayerId.values) {'n': prayerNameOf(l, id), 't': d.of(id).millisecondsSinceEpoch},
  ];
  final step = read(nextStepProvider), q = read(quranProvider);
  final next = switch (step.kind) {
    NextKind.review => l.ntReviews(step.due),
    NextKind.allDone => l.wgDone,
    _ => step.ref == null ? '' : '${q.surah(step.ref!.surah).name(ar)} ${step.ref!.ayah}',
  };
  final total = s(Prefs.dailyGoal), done = p.days[today]?.goalSteps ?? 0;
  return {
    'ar': ar, 'zone': view.zone?.name ?? tz.local.name, 'prayers': prayers, 'day': today, 'done': done, 'total': total, 'streak': p.streak(today).current, 'next': next,
    'streakText': l.wgStreak(p.streak(today).current),
    'l': {'next': l.wgNext, 'goal': l.wgGoal, 'none': l.wgNoPlace, 'done': l.wgDone, 'of': l.wgGo(-1, -2).replaceFirst('-1', '{n}').replaceFirst('-2', '{m}')},
  };
}

String? _last;
Future<void> updateHomeWidgets(T Function<T>(ProviderListenable<T>) read) async {
  try {
    final data = homeWidgetData(read);
    final json = jsonEncode(data);
    if (json == _last) return;
    await HomeWidget.setAppGroupId(_group);
    await HomeWidget.saveWidgetData<String>('bayan', json);
    await HomeWidget.updateWidget(iOSName: 'NextPrayer', qualifiedAndroidName: androidPrayerWidget);
    await HomeWidget.updateWidget(iOSName: 'TodayGoal', qualifiedAndroidName: androidGoalWidget);
    final now = DateTime.now().millisecondsSinceEpoch;
    final turns = [for (final x in data['prayers'] as List) if (((x as Map)['t'] as int) > now) DateTime.fromMillisecondsSinceEpoch(x['t'] as int)];
    if (turns.isNotEmpty) await HomeWidget.scheduleWidgetUpdates(turns, qualifiedAndroidName: androidPrayerWidget);
    await HomeWidget.scheduleWidgetUpdates([for (var i = 1; i < 8; i++) dayToLocal(addDays(toDay(DateTime.now()), i))], qualifiedAndroidName: androidGoalWidget);
    _last = json;
  } on Object {
    // a widget that cannot update is not worth an error
  }
}
