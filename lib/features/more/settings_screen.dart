import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../understand/tafsir_page.dart';
import '../../data/backup.dart';
import '../../data/clock.dart';
import '../../data/progress.dart';
import '../../data/quran.dart';
import '../../data/settings.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../domain/config.dart';
import '../../services/audio.dart';
import '../../services/feedback.dart';
import '../onboarding/onboarding_screen.dart' show GoalPicker;
import '../prayer/place.dart';
import '../reader/reader_sheets.dart' show ReciterList;

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    Widget block(String t, Widget w) => Padding(padding: const EdgeInsets.only(bottom: 16), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Text(t, style: context.t.bodySmall), const SizedBox(height: 6), w]));
    return Scaffold(
      appBar: BayanAppBar(title: l.settings),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        children: [
          block(l.language, Segmented(values: const {'en': 'English', 'ar': 'العربية'}, value: Localizations.localeOf(context).languageCode, onChanged: (v) => ref.put(Prefs.locale, v))),
          block(l.appearance, Segmented(values: {'light': l.themeLight, 'dark': l.themeDark, 'system': l.themeSystem}, value: ref.pref(Prefs.theme), onChanged: (v) => ref.put(Prefs.theme, v))),
          block('${l.dailyGoalSetting} · ${l.dailyGoalHelp}', GoalPicker(value: ref.pref(Prefs.dailyGoal), onChanged: (v) => ref.put(Prefs.dailyGoal, v))),
          RowGroup(
            children: [
              RowItem(title: l.prayerSettings, subtitle: placeName(ref, context.isArabic), chevron: true, onTap: () => context.push('/prayer/settings')),
              RowItem(title: l.reminders, chevron: true, onTap: () => context.push('/reminders')),
            ],
          ),
          SectionTitle(l.recitation),
          ReciterList(value: ref.pref(Prefs.reciter), onPick: (id) => ref.put(Prefs.reciter, id)),
          const SizedBox(height: 16),
          block(l.speed, Segmented<double>(values: {for (final x in AudioRules.speeds) x: speedLabel(x)}, value: ref.pref(Prefs.speed), onChanged: (v) => ref.put(Prefs.speed, v))),
          block(l.repeats, Segmented<int>(values: {for (final x in AudioRules.repeatCounts) x: x == 0 ? '∞' : '$x'}, value: ref.pref(Prefs.repeats), onChanged: (v) => ref.put(Prefs.repeats, v))),
          block(l.pauseBetween, Segmented<double>(values: {0.0: l.pauseNone, 1.0: '\u20661×\u2069', 2.0: '\u20662×\u2069', 3.0: '\u20663×\u2069'}, value: ref.pref(Prefs.gap), onChanged: (v) => ref.put(Prefs.gap, v))),
          block(l.textSize, Segmented(values: const {0: 'S', 1: 'M', 2: 'L', 3: 'XL'}, value: ref.pref(Prefs.verseSize), onChanged: (v) => ref.put(Prefs.verseSize, v))),
          RowGroup(
            children: [
              SwitchRow(title: l.tajweedColours, value: ref.pref(Prefs.tajweed), onChanged: (v) => ref.put(Prefs.tajweed, v)),
              SwitchRow(title: l.tajweedUnderline, value: ref.pref(Prefs.underline), onChanged: (v) => ref.put(Prefs.underline, v)),
            ],
          ),
          SectionTitle(l.soundsTitle),
          RowGroup(
            children: [
              SwitchRow(title: l.soundsOn, subtitle: l.soundsNote, value: ref.pref(Prefs.sounds), onChanged: (v) => ref.put(Prefs.sounds, v)),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                child: Row(
                  children: [
                    Text(l.volume, style: context.t.bodyLarge),
                    Expanded(
                      child: Slider(
                        value: ref.pref(Prefs.volume), semanticFormatterCallback: (v) => '${(v * 100).round()}%',
                        onChanged: ref.pref(Prefs.sounds) ? (v) => ref.put(Prefs.volume, v) : null, onChangeEnd: (_) => Feel.play(Sfx.correct),
                      ),
                    ),
                  ],
                ),
              ),
              SwitchRow(title: l.hapticsOn, value: ref.pref(Prefs.haptics), onChanged: (v) => ref.put(Prefs.haptics, v)),
            ],
          ),
          SectionTitle(l.tafsirsTitle),
          const TafsirList(),
          SectionTitle(l.dataTitle),
          Padding(padding: const EdgeInsets.only(bottom: 12), child: Text(l.dataNote, style: context.t.bodyLarge)),
          RowGroup(
            children: [
              RowItem(title: l.exportData, subtitle: l.exportNote, trailing: Icon(Icons.ios_share_rounded, color: context.c.inkSoft), onTap: () => _export(context, ref)),
              RowItem(title: l.importData, subtitle: l.importNote, trailing: Icon(Icons.file_open_outlined, color: context.c.inkSoft), onTap: () => _import(context, ref)),
            ],
          ),
          const SizedBox(height: 14),
          BayanButton(l.resetData, kind: ButtonKind.text, color: context.c.clay, onTap: () => _reset(context, ref)),
        ],
      ),
    );
  }

  Future<void> _export(BuildContext context, WidgetRef ref) async {
    final box = context.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & Size(box.size.width, 200);
    await ref.read(progressProvider.notifier).pending;
    final now = ref.read(nowProvider)();
    final text = await exportBackup(ref.read(dbProvider), ref.read(settingsProvider).raw, now);
    final f = File('${(await getTemporaryDirectory()).path}/bayan-${now.year}-${'${now.month}'.padLeft(2, '0')}-${'${now.day}'.padLeft(2, '0')}.json');
    await f.writeAsString(text);
    await SharePlus.instance.share(ShareParams(files: [XFile(f.path, mimeType: 'application/json')], sharePositionOrigin: origin));
  }

  Future<void> _import(BuildContext context, WidgetRef ref) async {
    final l = context.l;
    final file = await FilePicker.pickFile();
    if (file == null) return;
    final BackupData data;
    try {
      data = parseBackup(utf8.decode(await file.readAsBytes(), allowMalformed: true), ref.read(quranProvider).counts);
    } on BackupError catch (e) {
      if (context.mounted) {
        toast(context, switch (e.problem) { BackupProblem.notBayan => l.importNotBayan, BackupProblem.newer => l.importNewer, BackupProblem.damaged => l.importDamaged });
      }
      return;
    }
    if (!context.mounted || !await confirmSheet(context, title: l.importTitle, body: l.importBody(data.ayahs.length), action: l.importAction)) return;
    await ref.read(recitationProvider.notifier).stop();
    final store = ref.read(progressProvider.notifier);
    await store.pending;
    await restoreBackup(ref.read(dbProvider), data);
    await store.reload();
    ref.read(settingsProvider.notifier).putAll(data.settings);
    if (context.mounted) toast(context, context.l.importDone);
  }

  Future<void> _reset(BuildContext context, WidgetRef ref) async {
    final l = context.l;
    if (!await confirmSheet(context, title: l.resetTitle, body: l.resetBody, action: l.resetData, danger: true)) return;
    final store = ref.read(progressProvider.notifier);
    await store.pending;
    await eraseProgress(ref.read(dbProvider));
    await store.reload();
    if (context.mounted) toast(context, l.resetDone);
  }
}
