import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/prayer.dart';
import '../../data/settings.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../domain/prayer/times.dart';
import '../home/home_screen.dart' show clockText, hijriMonth, prayerName;
import 'methods.dart';
import 'place.dart';

/// Minus, value, plus.
class StepperRow extends StatelessWidget {
  const StepperRow({super.key, required this.title, this.subtitle, required this.value, required this.shown, required this.onChanged, required this.min, required this.max, this.step = 1});
  final String title, shown;
  final String? subtitle;
  final int value, min, max, step;
  final ValueChanged<int> onChanged;
  @override
  Widget build(BuildContext context) {
    Widget b(IconData i, String label, int to) => IconTap(i, label: '$label, $title', size: 22, color: to < min || to > max ? context.c.line : context.c.ink, onTap: to < min || to > max ? null : () => onChanged(to));
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(18, 6, 6, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Text(title, style: context.t.bodyLarge!.copyWith(fontWeight: FontWeight.w600)), if (subtitle != null) Text(subtitle!, style: context.t.bodySmall)],
            ),
          ),
          b(Icons.remove_rounded, context.l.less, value - step),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44),
            child: Semantics(
              container: true, liveRegion: true,
              child: AnimatedSwitcher(
                duration: context.motion(Motion.quick),
                child: Text(shown, key: ValueKey(shown), textAlign: TextAlign.center, textDirection: TextDirection.ltr, style: context.t.titleMedium!.copyWith(fontFeatures: const [FontFeature.tabularFigures()])),
              ),
            ),
          ),
          b(Icons.add_rounded, context.l.more, value + step),
        ],
      ),
    );
  }
}

String signed(int n) => n > 0 ? '+$n' : (n < 0 ? '−${-n}' : '0');

class ChoiceRow extends StatelessWidget {
  const ChoiceRow({super.key, required this.title, this.subtitle, required this.on, required this.onTap});
  final String title;
  final String? subtitle;
  final bool on;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Semantics(
    selected: on,
    child: RowItem(
      title: title, subtitle: subtitle, onTap: onTap,
      trailing: AnimatedSwitcher(
        duration: context.motion(Motion.quick),
        child: Icon(on ? Icons.radio_button_checked_rounded : Icons.radio_button_off_rounded, key: ValueKey(on), color: on ? context.c.progress : context.c.inkSoft),
      ),
    ),
  );
}

class PrayerSettingsScreen extends ConsumerWidget {
  const PrayerSettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, ar = context.isArabic;
    final p = ref.watch(prayerProvider);
    final h = ref.watch(hijriProvider);
    final offsets = ref.pref(Prefs.offsets), shift = ref.pref(Prefs.hijriShift), high = ref.pref(Prefs.highLat);
    final lat = ref.pref(Prefs.latitude);
    final place = placeName(ref, ar);
    return Scaffold(
      appBar: BayanAppBar(title: l.prayerSettings),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
        children: [
          RowGroup(
            children: [
              RowItem(title: l.prsPlace, subtitle: place.isEmpty ? l.setCityTitle : place, chevron: true, onTap: () => context.push('/prayer/place')),
              RowItem(title: l.prsMethod, subtitle: methodName(ref.pref(Prefs.method), ar), chevron: true, onTap: () => showMethodSheet(context)),
            ],
          ),
          SectionTitle(l.prsAsr),
          RowGroup(
            children: [
              for (final hanafi in [false, true]) ChoiceRow(title: hanafi ? l.prsAsrHanafi : l.prsAsrShafi, on: ref.pref(Prefs.hanafi) == hanafi, onTap: () => ref.put(Prefs.hanafi, hanafi)),
            ],
          ),
          if (p.real) ...[
            SectionTitle(l.prsOffsets),
            Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(l.prsOffsetsHelp, style: context.t.bodyMedium)),
            RowGroup(
              children: [
                for (final id in PrayerId.values)
                  StepperRow(
                    title: prayerName(l, id), subtitle: clockText(context, p.local(p.day.of(id))), min: -60, max: 60,
                    value: (offsets[id.name] as num? ?? 0).toInt(), shown: signed((offsets[id.name] as num? ?? 0).toInt()),
                    onChanged: (n) => ref.put(Prefs.offsets, <String, dynamic>{...offsets, id.name: n}),
                  ),
              ],
            ),
          ],
          SectionTitle(l.prsHijri),
          Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(l.prsHijriHelp, style: context.t.bodyMedium)),
          RowGroup(children: [StepperRow(title: context.d('${h.hDay} ${hijriMonth(context, h.hMonth)} ${h.hYear}'), value: shift, shown: signed(shift), min: -2, max: 2, onChanged: (n) => ref.put(Prefs.hijriShift, n))]),
          // only matters where the night can stay bright
          if (lat != null && lat.abs() > 44) ...[
            SectionTitle(l.prsHighLat),
            Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(l.prsHighLatHelp, style: context.t.bodyMedium)),
            RowGroup(
              children: [
                for (final (v, t) in [(HighLat.auto, l.prsAuto), (HighLat.middleOfNight, l.prsMiddle), (HighLat.seventhOfNight, l.prsSeventh), (HighLat.twilightAngle, l.prsAngle)])
                  ChoiceRow(title: t, on: high == v.name, onTap: () => ref.put(Prefs.highLat, v.name)),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
