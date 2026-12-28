import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/progress.dart';
import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/orchard.dart';
import '../../domain/srs.dart';
import '../../services/audio.dart';
import '../lesson/word_sheets.dart';
import '../lesson/complete.dart' show dayText;

Future<void> showOliveSheet(BuildContext context, int surah, OliveSlot x) => showBayanSheet(context, builder: (_) => _Olive(surah: surah, slot: x));

class _Olive extends ConsumerStatefulWidget {
  const _Olive({required this.surah, required this.slot});
  final int surah;
  final OliveSlot slot;
  @override
  ConsumerState<_Olive> createState() => _OliveState();
}

class _OliveState extends ConsumerState<_Olive> {
  /// Chosen ayah of a group, or the only one.
  late int? _ayah = widget.slot.isGroup ? null : widget.slot.from;
  @override
  Widget build(BuildContext context) => AnimatedSize(
    duration: context.motion(Motion.base), curve: Motion.curve, alignment: Alignment.topCenter,
    child: _ayah == null ? _group(context) : _one(context, (surah: widget.surah, ayah: _ayah!)),
  );

  Widget _group(BuildContext context) {
    final l = context.l;
    final p = ref.watch(progressProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l.ayahRange(widget.slot.from, widget.slot.to), style: context.t.titleLarge),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: [
            for (var a = widget.slot.from; a <= widget.slot.to; a++)
              Pill(
                '$a', onTap: () => setState(() => _ayah = a),
                background: p.isMastered(widget.surah, a) ? context.c.goldSoft : (p.isLearned(widget.surah, a) ? context.c.progressSoft : null),
                color: p.isMastered(widget.surah, a) ? context.c.goldInk : (p.isLearned(widget.surah, a) ? context.c.progress : context.c.inkSoft),
              ),
          ],
        ),
      ],
    );
  }

  Widget _one(BuildContext context, AyahRef r) {
    final l = context.l;
    final q = ref.watch(quranProvider);
    final rec = ref.watch(progressProvider.select((p) => p.ayahs[r]));
    final play = ref.watch(recitationProvider);
    final on = play.isOn(r) && play.active;
    final a = ref.read(recitationProvider.notifier);
    final s = rec?.schedule;
    final state = s == null ? l.oliveEmpty : (s.isMastered ? l.oliveMastered : l.oliveLearned);
    void go(String path) {
      final router = GoRouter.of(context);
      Navigator.pop(context);
      a.stop();
      router.push(path);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            if (widget.slot.isGroup) IconTap(Icons.arrow_back_rounded, label: l.back, onTap: () => setState(() => _ayah = null)),
            Expanded(child: Text(l.readingFrom(q.surah(r.surah).name(context.isArabic), r.ayah), style: context.t.titleLarge)),
            IconTap(on ? Icons.stop_rounded : Icons.volume_up_rounded, label: on ? l.stopListening : l.listenAyah, onTap: () => on ? a.stop() : a.playAyah(r)),
          ],
        ),
        VerseText(q.text(r), size: q.text(r).length > 220 ? 23 : 28, ayah: r.ayah, highlightWord: play.isOn(r) && play.word >= 0 ? play.word : null),
        const SizedBox(height: 8),
        if (!context.isArabic) TranslationLine(r: r),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: [
            Pill(state, color: s == null ? null : (s.isMastered ? context.c.goldInk : context.c.progress), background: s == null ? null : (s.isMastered ? context.c.goldSoft : context.c.progressSoft)),
            if (ref.watch(progressProvider.select((p) => p.understood.containsKey(r)))) Pill(l.understoodLabel, icon: Icons.local_florist_rounded, color: context.c.progress, background: context.c.progressSoft),
            if (s != null) Pill(l.oliveNext(dayText(context, s.due)), icon: Icons.replay_rounded),
            if (s?.lastReview case final d?) Pill(l.oliveLast(dayText(context, d))),
          ],
        ),
        if (rec != null && rec.journal.isNotEmpty) Padding(padding: const EdgeInsets.only(top: 16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(l.journalTitle, style: context.t.bodySmall), Text(rec.journal, style: context.t.bodyLarge)])),
        const SizedBox(height: 20),
        BayanButton(rec == null ? l.learnThis : l.relearn, kind: rec == null ? ButtonKind.filled : ButtonKind.soft, onTap: () => go('/lesson/${r.surah}/${r.ayah}')),
      ],
    );
  }
}
