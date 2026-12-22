import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/prayer.dart';
import '../../data/quran.dart';
import '../../data/settings.dart';
import '../../design/sky.dart';
import '../../design/tokens.dart';
import '../../design/tree.dart';
import '../../design/widgets.dart';
import '../../domain/orchard.dart';
import '../../domain/prayer/times.dart';
import '../prayer/methods.dart';
import '../prayer/place.dart';
import '../reminders/reminders_screen.dart';

/// One sky that brightens from before dawn to full day as the steps go by.
class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key, this.initial = 0});
  final int initial;
  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingState();
}

class _OnboardingState extends ConsumerState<OnboardingScreen> {
  late var _i = widget.initial;
  var _forward = true;
  static const _phases = [.35, 1.0, 1.55, 2.2, 2.7, 3.2];

  void _to(int i) => setState(() {
    _forward = i > _i;
    _i = i;
  });

  void _finish(String go) {
    ref.put(Prefs.onboarded, true);
    context.go('/home');
    if (go != '/home') context.push(go);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final steps = [_welcome, _goal, _daily, _place, _reminders, _ready];
    final last = steps.length - 1;
    final phase = _phases[(_i * 5 / last).round().clamp(0, 5)];
    final colors = SkyColors.at(phase);
    final size = MediaQuery.sizeOf(context);
    // room for the words comes first on small phones and with large text
    final tight = size.height < 700 || MediaQuery.textScalerOf(context).scale(10) > 13;
    final sky = tight ? .27 : .4;
    return PopScope(
      canPop: _i == 0,
      onPopInvokedWithResult: (did, _) => did ? null : _to(_i - 1),
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: colors.ink.computeLuminance() > .5 ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
        child: Scaffold(
          resizeToAvoidBottomInset: true,
          body: Stack(
            children: [
              Positioned(
                left: 0, right: 0, top: 0, height: size.height * (sky + .06),
                child: SkyView(
                  moment: SkyMoment(phase, phase > 1.6 ? (phase - 1.6) / 3.4 : null, phase < 1.2 ? .75 : null), moonAge: 5, horizon: .74,
                  child: Center(
                    child: Padding(
                      padding: EdgeInsets.only(top: size.height * (tight ? .03 : .06), bottom: size.height * (tight ? .035 : .05)),
                      child: TreeView(surah: 1, slots: _slots, states: [for (var k = 0; k < 7; k++) SlotState(k < _i * 7 / last ? 1 : 0, k < (_i * 7 / last) - 3 ? 1 : 0, 1)], night: colors.ink.computeLuminance() > .5 ? 1 : 0),
                    ),
                  ),
                ),
              ),
              Positioned.fill(
                top: size.height * (MediaQuery.viewInsetsOf(context).bottom > 0 ? .14 : sky),
                child: Container(
                  decoration: BoxDecoration(color: context.c.page, borderRadius: const BorderRadius.vertical(top: Radius.circular(Gap.sheet))),
                  child: Column(
                    children: [
                      Expanded(
                        child: AnimatedSwitcher(
                          duration: context.motion(Motion.slow),
                          switchInCurve: Motion.curve,
                          layoutBuilder: (now, before) => Stack(alignment: Alignment.topCenter, children: [...before, ?now]),
                          transitionBuilder: (w, a) => FadeTransition(
                            opacity: a,
                            child: context.reduceMotion ? w : SlideTransition(position: Tween(begin: Offset((_forward ? .1 : -.1) * (context.isArabic ? -1 : 1), 0), end: Offset.zero).animate(a), child: w),
                          ),
                          child: SingleChildScrollView(key: ValueKey(_i), padding: const EdgeInsets.fromLTRB(24, 26, 24, 12), child: steps[_i](context)),
                        ),
                      ),
                      SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(20, 6, 20, 10),
                          child: Column(
                            children: [
                              if (_i == last) ...[
                                if (ref.pref(Prefs.goal) == 'read') BayanButton(l.wRead, onTap: () => _finish('/reader/1/1')) else BayanButton(l.wFirst, onTap: () => _finish('/lesson/1/1')),
                                BayanButton(l.wLook, kind: ButtonKind.text, onTap: () => _finish('/home')),
                              ] else ...[
                                BayanButton(_i == 0 ? l.wBegin : l.continueLabel, onTap: () => _to(_i + 1)),
                                SizedBox(
                                  height: 48,
                                  child: Row(
                                    children: [
                                      if (_i > 0) IconTap(Icons.arrow_back_rounded, label: l.back, onTap: () => _to(_i - 1)) else const SizedBox(width: 48),
                                      Expanded(
                                        child: ExcludeSemantics(
                                          child: Row(
                                            mainAxisAlignment: MainAxisAlignment.center,
                                            children: [
                                              for (var k = 0; k <= last; k++)
                                                AnimatedContainer(duration: context.motion(Motion.base), margin: const EdgeInsets.symmetric(horizontal: 3), width: k == _i ? 20 : 7, height: 7, decoration: BoxDecoration(color: k <= _i ? context.c.progress : context.c.line, borderRadius: BorderRadius.circular(4))),
                                            ],
                                          ),
                                        ),
                                      ),
                                      Pressable(
                                        onTap: () => _to(_i == 0 ? last : _i + 1),
                                        child: SizedBox(height: 48, child: Center(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 14), child: Text(l.skip, textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.3), style: context.t.labelLarge)))),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  late final _slots = slotsFor(1, 7, ref.read(quranProvider).surah(1).units);

  Widget _reminders(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [_head(context.l.wReminders, context.l.wRemindersBody), const ReminderOffers()]);

  Widget _head(String title, String body) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [Semantics(header: true, child: Text(title, style: context.t.displayMedium)), if (body.isNotEmpty) ...[const SizedBox(height: 6), Text(body, style: context.t.bodyLarge!.copyWith(color: context.c.inkSoft))]],
    ),
  );

  Widget _welcome(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      _head(context.l.wMemTitle, context.l.wMemBody),
      Segmented(values: const {'en': 'English', 'ar': 'العربية'}, value: Localizations.localeOf(context).languageCode, onChanged: (v) => ref.put(Prefs.locale, v)),
    ],
  );

  Widget _goal(BuildContext context) {
    final l = context.l, now = ref.pref(Prefs.goal);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _head(l.wGoalTitle, ''),
        RowGroup(
          children: [
            for (final (id, t, b, icon) in [('memorize', l.wGoalMem, l.wGoalMemBody, Icons.spa_outlined), ('read', l.wGoalRead, l.wGoalReadBody, Icons.auto_stories_outlined), ('both', l.wGoalBoth, l.wGoalBothBody, Icons.all_inclusive_rounded)])
              Semantics(
                selected: now == id,
                child: RowItem(
                  leading: Icon(icon, color: now == id ? context.c.progress : context.c.inkSoft), title: t, subtitle: b,
                  trailing: Icon(now == id ? Icons.check_circle_rounded : Icons.circle_outlined, color: now == id ? context.c.progress : context.c.line),
                  onTap: () => ref.put(Prefs.goal, id),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _daily(BuildContext context) {
    final l = context.l, n = ref.pref(Prefs.dailyGoal);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _head(l.wDailyTitle, l.wDailyBody),
        Center(child: CountUp(n, style: context.t.displayLarge!.copyWith(fontSize: 64, height: 1.1, fontWeight: FontWeight.w700))),
        Center(child: Text(l.wDailyUnit(n), style: context.t.bodyLarge)),
        const SizedBox(height: 16),
        GoalPicker(value: n, onChanged: (v) => ref.put(Prefs.dailyGoal, v)),
      ],
    );
  }

  Widget _place(BuildContext context) {
    final l = context.l;
    final has = ref.watch(hasPlaceProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _head(l.wPlaceTitle, l.placeWhy),
        AnimatedSwitcher(
          duration: context.motion(Motion.base),
          child: has
              ? RowGroup(
                  key: const ValueKey('set'),
                  children: [
                    RowItem(leading: Icon(Icons.place_rounded, color: context.c.progress), title: placeName(ref, context.isArabic), trailing: Text(l.wChange, style: context.t.labelLarge!.copyWith(color: context.c.progress)), onTap: () => ref.read(settingsProvider.notifier).putAll({'lat': null, 'lon': null, 'place': null, 'placeAr': null, 'zone': null})),
                    RowItem(leading: Icon(Icons.tune_rounded, color: context.c.inkSoft), title: l.calcMethod, subtitle: methodName(ref.pref(Prefs.method), context.isArabic), chevron: true, onTap: () => showMethodSheet(context)),
                  ],
                )
              : PlacePicker(key: const ValueKey('pick'), onPicked: () {}),
        ),
      ],
    );
  }

  Widget _ready(BuildContext context) => _head(context.l.wReadyTitle, context.l.wReadyBody);
}

class GoalPicker extends StatelessWidget {
  const GoalPicker({super.key, required this.value, required this.onChanged});
  final int value;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) => Segmented(values: {for (final x in const [1, 2, 3, 5, 10]) x: '$x'}, value: const [1, 2, 3, 5, 10].contains(value) ? value : 1, onChanged: onChanged);
}
