import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../data/quran.dart';
import '../../data/settings.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../domain/config.dart';
import '../../domain/srs.dart';
import '../../services/audio.dart';
import '../home/home_screen.dart' show clockText;
import '../learn/learn_screen.dart' show SurahPicker;
import '../understand/source_text.dart' show TextSizePicker;
import 'reader_screen.dart' show understands;

Future<void> showReaderOptions(BuildContext context) => showBayanSheet(
  context,
  title: context.l.readOptions,
  builder: (_) => Consumer(
    builder: (context, ref, _) {
      final l = context.l;
      Widget block(String t, Widget w) => Padding(padding: const EdgeInsets.only(bottom: 16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(t, style: context.t.bodySmall), const SizedBox(height: 6), w]));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(padding: const EdgeInsets.only(bottom: 16), child: Segmented(values: {'ayah': l.layoutAyah, 'pages': l.layoutPages, 'scroll': l.layoutScroll}, value: ref.pref(Prefs.readLayout), onChanged: (v) => ref.put(Prefs.readLayout, v))),
          block(l.readingTheme, Segmented(values: {'app': l.themeApp, 'sepia': l.themeSepia, 'dark': l.themeDark}, value: ref.pref(Prefs.readTheme), onChanged: (v) => ref.put(Prefs.readTheme, v))),
          block(l.textSize, Segmented(values: const {0: 'S', 1: 'M', 2: 'L', 3: 'XL'}, value: ref.pref(Prefs.readSize), onChanged: (v) => ref.put(Prefs.readSize, v))),
          if (understands(ref)) block(l.explanationSize, const TextSizePicker()),
          RowGroup(
            children: [
              SwitchRow(title: l.understandSwitch, subtitle: l.understandHelp, value: understands(ref), onChanged: (v) => ref.put(Prefs.understand, v)),
              // ayah by ayah always shows the English meaning in English
              if (context.isArabic || ref.pref(Prefs.readLayout) != 'ayah') SwitchRow(title: l.translation, value: ref.pref(Prefs.readTranslation), onChanged: (v) => ref.put(Prefs.readTranslation, v)),
              SwitchRow(title: l.tajweedColours, value: ref.pref(Prefs.readTajweed), onChanged: (v) => ref.put(Prefs.readTajweed, v)),
              SwitchRow(title: l.keepAwake, value: ref.pref(Prefs.keepAwake), onChanged: (v) {
                ref.put(Prefs.keepAwake, v);
                WakelockPlus.toggle(enable: v).ignore();
              }),
            ],
          ),
        ],
      );
    },
  ),
);

/// Page number or surah.
Future<AyahRef?> showJumpSheet(BuildContext context, int page) => showBayanSheet<AyahRef>(
  context,
  title: context.l.chooseSurah,
  builder: (context) => Consumer(
    builder: (context, ref, _) => Column(
      children: [
        TextField(
          keyboardType: TextInputType.number, inputFormatters: [FilteringTextInputFormatter.digitsOnly], textInputAction: TextInputAction.go,
          decoration: InputDecoration(hintText: '${context.l.goToPage} (1-604)', prefixIcon: const Icon(Icons.auto_stories_outlined)),
          onSubmitted: (v) {
            final p = int.tryParse(v);
            if (p != null && p >= 1 && p <= 604) Navigator.pop(context, ref.read(quranProvider).pageStart(p));
          },
        ),
        const SizedBox(height: 10),
        SurahPicker(courseFirst: false, onPick: (s) => Navigator.pop(context, (surah: s, ayah: 1))),
      ],
    ),
  ),
);

/// Compact controls under the text while reciting.
class PlayerBar extends ConsumerWidget {
  const PlayerBar({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = context.c;
    final p = ref.watch(recitationProvider);
    final a = ref.read(recitationProvider.notifier);
    final r = p.ref;
    if (r == null) return const SizedBox();
    final rec = AudioRules.reciters.firstWhere((x) => x.id == ref.pref(Prefs.reciter), orElse: () => AudioRules.reciters.first);
    return Container(
      decoration: BoxDecoration(color: c.card, borderRadius: const BorderRadius.vertical(top: Radius.circular(Gap.sheet))),
      padding: EdgeInsets.fromLTRB(16, 8, 8, 8 + MediaQuery.paddingOf(context).bottom),
      child: Row(
        children: [
          Expanded(
            child: Pressable(
              onTap: () => showPlayerSheet(context),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(l.readingFrom(ref.watch(quranProvider).surah(r.surah).name(context.isArabic), r.ayah), maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.labelLarge!.copyWith(fontWeight: FontWeight.w700)),
                  Text(p.failed ? l.audioFailed : (context.isArabic ? rec.nameAr : rec.nameEn), maxLines: 2, overflow: TextOverflow.ellipsis, style: context.t.bodySmall!.copyWith(color: p.failed ? c.clay : null)),
                ],
              ),
            ),
          ),
          IconTap(Icons.skip_previous_rounded, label: l.previousAyah, onTap: () => a.skip(-1)),
          p.loading
              ? SizedBox.square(dimension: 48, child: Padding(padding: const EdgeInsets.all(12), child: CircularProgressIndicator(strokeWidth: 3, color: c.progress)))
              : IconTap(p.failed ? Icons.refresh_rounded : (p.active ? Icons.pause_rounded : Icons.play_arrow_rounded), label: p.failed ? l.retry : (p.active ? l.pause : l.play), background: c.primary, color: c.onPrimary, onTap: a.toggle),
          IconTap(Icons.skip_next_rounded, label: l.nextAyahPlay, onTap: () => a.skip(1)),
          IconTap(Icons.close_rounded, label: l.stopListening, onTap: a.stop),
        ],
      ),
    );
  }
}

Future<void> showPlayerSheet(BuildContext context) => showBayanSheet(
  context,
  builder: (_) => Consumer(
    builder: (context, ref, _) {
      final l = context.l;
      final p = ref.watch(recitationProvider);
      final a = ref.read(recitationProvider.notifier);
      final reciter = ref.pref(Prefs.reciter);
      final s = p.ref?.surah ?? 1;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.chooseReciter, style: context.t.titleMedium),
          const SizedBox(height: 10),
          ReciterList(
            value: reciter,
            onPick: (id) {
              ref.put(Prefs.reciter, id);
              if (p.ref case final r? when p.mode == PlayMode.read) a.playFrom(r);
            },
          ),
          const SizedBox(height: 14),
          DownloadRow(surah: s, reciter: reciter),
          SectionTitle(l.sleepTimer),
          Wrap(
            spacing: 8, runSpacing: 8,
            children: [
              Pill(l.sleepOff, selected: p.sleepAt == null && !p.surahEnd, onTap: () => a.sleepIn(0)),
              for (final m in const [10, 20, 30, 60]) Pill(l.sleepMinutes(m), onTap: () => a.sleepIn(m)),
              Pill(l.sleepSurah, selected: p.surahEnd, onTap: () => a.sleepIn(-1)),
            ],
          ),
          if (p.sleepAt case final t?) Padding(padding: const EdgeInsets.only(top: 10), child: Text(l.sleepingIn(clockText(context, t)), style: context.t.bodySmall)),
        ],
      );
    },
  ),
);

class ReciterList extends StatelessWidget {
  const ReciterList({super.key, required this.value, required this.onPick});
  final String value;
  final ValueChanged<String> onPick;
  @override
  Widget build(BuildContext context) => RowGroup(
    children: [
      for (final r in AudioRules.reciters)
        RowItem(
          title: context.isArabic ? r.nameAr : r.nameEn, onTap: () => onPick(r.id),
          trailing: AnimatedOpacity(duration: context.motion(Motion.quick), opacity: r.id == value ? 1 : 0, child: Icon(Icons.check_circle_rounded, color: context.c.progress)),
        ),
    ],
  );
}

class DownloadRow extends ConsumerWidget {
  const DownloadRow({super.key, required this.surah, required this.reciter});
  final int surah;
  final String reciter;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final d = ref.watch(downloadsProvider);
    final store = ref.read(downloadsProvider.notifier);
    final k = DownloadStore.key(reciter, surah);
    final done = d.done.contains(k), active = d.active[k];
    return RowGroup(
      children: [
        RowItem(
          leading: active != null ? Ring(active, size: 26, stroke: 4) : Icon(done ? Icons.download_done_rounded : Icons.download_rounded, color: context.c.progress),
          title: '${ref.watch(quranProvider).surah(surah).name(context.isArabic)} · ${done ? l.removeDownload : l.downloadSurah}',
          subtitle: active != null ? l.downloading((active * 100).round()) : (d.failed.contains(k) ? l.downloadFailed : (done ? l.downloaded : null)),
          onTap: () => done ? store.remove(reciter, surah) : (active != null ? store.cancel(reciter, surah) : store.download(reciter, surah)),
        ),
      ],
    );
  }
}
