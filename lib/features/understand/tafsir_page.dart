import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/published.dart';
import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/report.dart';
import '../../domain/srs.dart';
import '../../services/tafsir.dart';
import 'source_text.dart';

/// The optional works: open when downloaded, else their size and a download.
class TafsirList extends ConsumerWidget {
  const TafsirList({super.key, this.r});

  /// Null in settings, where works are only managed.
  final AyahRef? r;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, ar = context.isArabic;
    final src = ref.watch(sourcesProvider).value, st = ref.watch(tafsirProvider);
    if (src == null || !st.ready) return const SizedBox(height: 60);
    final store = ref.read(tafsirProvider.notifier);
    return RowGroup(
      children: [
        for (final w in src.works)
          () {
            final done = st.done.contains(w.source), active = st.active[w.source];
            final mb = (w.bytes / 1048576).toStringAsFixed(1);
            return RowItem(
              title: src.all[w.source]!.work(ar),
              subtitle: context.d(active != null ? l.downloading((active * 100).round()) : (st.failed.contains(w.source) ? (ref.watch(tafsirBaseProvider).isEmpty ? l.tafsirNoAddress : l.downloadFailed) : (done ? (r == null ? l.removeDownload : (ar ? l.downloaded : l.arabicOnly)) : '${ar ? '' : '${l.arabicOnly} · '}${l.downloadSize(mb)}'))),
              trailing: active != null ? Ring(active, size: 26, stroke: 4) : Icon(done ? (r == null ? Icons.delete_outline_rounded : Icons.chevron_right_rounded) : Icons.download_rounded, color: done ? context.c.inkSoft : context.c.progress),
              onTap: () => active != null
                  ? store.cancel(w)
                  : !done
                  ? store.download(w)
                  : r == null
                  ? store.remove(w)
                  : Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => TafsirPage(r: r!, source: w.source))),
            );
          }(),
      ],
    );
  }
}

/// One work, ayah by ayah.
class TafsirPage extends ConsumerStatefulWidget {
  const TafsirPage({super.key, required this.r, required this.source});
  final AyahRef r;
  final String source;
  @override
  ConsumerState<TafsirPage> createState() => _TafsirState();
}

class _TafsirState extends ConsumerState<TafsirPage> {
  late var r = widget.r;
  @override
  Widget build(BuildContext context) {
    final l = context.l, q = ref.watch(quranProvider), s = q.surah(r.surah);
    final list = ref.watch(tafsirTextsProvider((source: widget.source, surah: r.surah)));
    final t = (list.value?.isEmpty ?? true) ? null : list.value![r.ayah - 1];
    final blocks = t?.blocks ?? const [];
    final text = q.text(r);
    void go(int a) => setState(() => r = (surah: r.surah, ayah: a));
    return Scaffold(
      appBar: BayanAppBar(title: ref.watch(sourcesProvider).value?.all[widget.source]?.work(context.isArabic), actions: const [TextSizeButton()]),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: ListView.builder(
            key: ValueKey(r),
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
            itemCount: blocks.length + 2,
            itemBuilder: (_, i) {
              if (i == 0) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    VerseText(text, size: text.length > 220 ? 22 : 26, ayah: r.ayah),
                    Divider(height: 28, color: context.c.line),
                    if (list.hasValue && t == null) Padding(padding: const EdgeInsets.symmetric(vertical: 20), child: Text(l.tafsirNothing, textAlign: TextAlign.center, style: context.t.bodyLarge)),
                    if (list.hasError) Padding(padding: const EdgeInsets.symmetric(vertical: 20), child: Text(l.textMissing, textAlign: TextAlign.center, style: context.t.bodyLarge)),
                  ],
                );
              }
              if (i <= blocks.length) return ProseBlock(blocks[i - 1], ar: true);
              return t == null ? const SizedBox() : SourceLine(t, r: r, field: ReportField.meaning);
            },
          ),
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Row(
          children: [
            const SizedBox(width: 12),
            IconTap(Icons.arrow_back_rounded, label: l.previousAyah, onTap: r.ayah == 1 ? null : () => go(r.ayah - 1)),
            Expanded(child: Text(context.d('${s.name(context.isArabic)} · ${l.ayahOf(r.ayah, s.count)}'), textAlign: TextAlign.center, style: context.t.labelLarge)),
            IconTap(Icons.arrow_forward_rounded, label: l.nextAyahPlay, onTap: r.ayah == s.count ? null : () => go(r.ayah + 1)),
            const SizedBox(width: 12),
          ],
        ),
      ),
    );
  }
}
