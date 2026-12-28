import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../data/progress.dart';
import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/quran/text.dart';
import '../../domain/srs.dart';
import '../../services/audio.dart';
import '../lesson/check.dart';
import '../lesson/word_sheets.dart';
import '../understand/meaning.dart';
import '../understand/more.dart';
import '../understand/words.dart';

enum AyahTab { meaning, words, more, notes }

/// Everything about one ayah: its meaning, its words, more from the sources, and private notes.
Future<void> showAyahSheet(BuildContext context, AyahRef r, {AyahTab tab = AyahTab.meaning, int word = 0}) => showBayanSheet(context, builder: (_) => _AyahSheet(r: r, tab: tab, word: word));

class _AyahSheet extends ConsumerStatefulWidget {
  const _AyahSheet({required this.r, required this.tab, required this.word});
  final AyahRef r;
  final AyahTab tab;
  final int word;
  @override
  ConsumerState<_AyahSheet> createState() => _AyahSheetState();
}

class _AyahSheetState extends ConsumerState<_AyahSheet> {
  late final TextEditingController _note;
  late var _tab = widget.tab;
  late var _word = widget.word;
  late final ProgressStore _store;
  @override
  void initState() {
    super.initState();
    _store = ref.read(progressProvider.notifier);
    // made here: dispose saves it, also when the notes were never opened
    _note = TextEditingController(text: ref.read(progressProvider).marks[widget.r]?.note ?? '');
  }

  @override
  void dispose() {
    final t = _note.text;
    Future.microtask(() => _store.setMark(widget.r, note: t));
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, r = widget.r;
    final q = ref.watch(quranProvider);
    final s = q.surah(r.surah);
    final text = q.text(r);
    final saved = ref.watch(progressProvider.select((p) => p.marks[r]?.bookmarked)) ?? false;
    void leave(void Function(GoRouter router) then) {
      final router = GoRouter.of(context);
      Navigator.of(context, rootNavigator: true).popUntil((x) => x.settings is Page || x.isFirst);
      then(router);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text(context.d('${l.readingFrom(s.name(context.isArabic), r.ayah)} · ${l.pageN(q.pageOf(r))}'), style: context.t.bodySmall)),
            IconTap(Icons.play_arrow_rounded, label: l.playFromHere, onTap: () => leave((_) => ref.read(recitationProvider.notifier).playFrom(r))),
            IconTap(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, label: saved ? l.bookmarked : l.bookmark, color: saved ? context.c.gold : null, onTap: () => _store.setMark(r, bookmarked: !saved)),
            IconTap(Icons.ios_share_rounded, label: l.shareImage, onTap: () => showShareSheet(context, r)),
          ],
        ),
        if (q.sajda.contains(r)) Align(alignment: AlignmentDirectional.centerStart, child: Pill(l.sajdaHere, color: context.c.goldInk, background: context.c.goldSoft)),
        const SizedBox(height: 4),
        Segmented(values: {AyahTab.meaning: l.tabMeaning, AyahTab.words: l.tabWords, AyahTab.more: l.tabMore, AyahTab.notes: l.tabNotes}, value: _tab, onChanged: (v) => setState(() => _tab = v)),
        const SizedBox(height: 6),
        // the words tab shows the verse itself, a few words at a time
        AnimatedSize(
          duration: context.motion(Motion.base), curve: Motion.curve, alignment: Alignment.topCenter,
          child: _tab == AyahTab.words || (_tab != AyahTab.meaning && splitWords(text).length > 40)
              ? const SizedBox(width: double.infinity)
              : VerseText(text, size: splitWords(text).length > 80 ? 22 : (splitWords(text).length > 40 ? 24 : 28), ayah: r.ayah, onWordTap: (w) => setState(() => (_word = w, _tab = AyahTab.words))),
        ),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: context.motion(Motion.quick),
          layoutBuilder: (now, before) => now ?? const SizedBox(),
          child: KeyedSubtree(
            key: ValueKey(_tab),
            child: switch (_tab) {
              AyahTab.meaning => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [if (!context.isArabic) ...[TranslationLine(r: r), const SizedBox(height: 14), Divider(height: 1, color: context.c.line), const SizedBox(height: 14)], MeaningView(r: r), const SizedBox(height: 6), BayanButton(ref.watch(progressProvider.select((p) => p.understood.containsKey(r))) ? l.checkDone : l.checkMe, kind: ButtonKind.soft, icon: ref.watch(progressProvider.select((p) => p.understood.containsKey(r))) ? Icons.local_florist_rounded : Icons.extension_outlined, onTap: () => openCheck(context, r))]),
              AyahTab.words => WordExplorer(key: ValueKey(_word), r: r, start: _word),
              AyahTab.more => MoreView(r: r),
              AyahTab.notes => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(controller: _note, minLines: 4, maxLines: 10, maxLength: 2000, decoration: InputDecoration(hintText: l.noteHint, counterText: '')),
                  const SizedBox(height: 8),
                  Text(l.notePrivate, style: context.t.bodySmall),
                ],
              ),
            },
          ),
        ),
        const SizedBox(height: 22),
        BayanButton(l.memorizeThis, icon: Icons.spa_rounded, onTap: () => leave((router) {
          ref.read(recitationProvider.notifier).stop();
          router.push('/lesson/${r.surah}/${r.ayah}');
        })),
        BayanButton(l.reportIssue, kind: ButtonKind.text, icon: Icons.outlined_flag_rounded, onTap: () => leave((router) => router.push('/report?s=${r.surah}&a=${r.ayah}'))),
      ],
    );
  }
}

/// A preview of the picture that will be shared, then the system share sheet.
Future<void> showShareSheet(BuildContext context, AyahRef r) => showBayanSheet(context, title: context.l.shareImage, builder: (_) => _ShareCard(r: r));

class _ShareCard extends ConsumerStatefulWidget {
  const _ShareCard({required this.r});
  final AyahRef r;
  @override
  ConsumerState<_ShareCard> createState() => _ShareCardState();
}

class _ShareCardState extends ConsumerState<_ShareCard> {
  final _key = GlobalKey();
  var _busy = false;

  Future<void> _share() async {
    setState(() => _busy = true);
    final box = context.findRenderObject()! as RenderBox;
    final origin = box.localToGlobal(Offset.zero) & box.size;
    final b = _key.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    final img = await b.toImage(pixelRatio: 3);
    final data = await img.toByteData(format: ui.ImageByteFormat.png);
    final f = File('${(await getTemporaryDirectory()).path}/bayan_${widget.r.surah}_${widget.r.ayah}.png');
    await f.writeAsBytes(data!.buffer.asUint8List());
    await SharePlus.instance.share(ShareParams(files: [XFile(f.path, mimeType: 'image/png')], sharePositionOrigin: origin));
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final q = ref.watch(quranProvider);
    final r = widget.r, s = q.surah(r.surah);
    final text = q.text(r);
    final n = splitWords(text).length;
    final en = ref.watch(translationProvider).value?[r.surah - 1][r.ayah - 1] ?? '';
    const cream = Color(0xFFFDF8EA);
    return Column(
      children: [
        RepaintBoundary(
          key: _key,
          child: Container(
            width: double.infinity,
            color: const Color(0xFF193326),
            padding: const EdgeInsets.fromLTRB(24, 28, 24, 20),
            child: Column(
              children: [
                Text(text, textAlign: TextAlign.center, textDirection: TextDirection.rtl, textScaler: TextScaler.noScaling, style: verseStyle(context, n > 40 ? 21 : (n > 15 ? 26 : 32), color: cream)),
                const SizedBox(height: 14),
                Text(en, textAlign: TextAlign.center, textDirection: TextDirection.ltr, textScaler: TextScaler.noScaling, style: context.t.bodyLarge!.copyWith(color: cream.withValues(alpha: .88), fontSize: n > 40 ? 13 : 15, height: 1.45)),
                const SizedBox(height: 18),
                Text('${s.ar} · ${s.tr} ${r.surah}:${r.ayah}', textScaler: TextScaler.noScaling, style: context.t.labelLarge!.copyWith(color: const Color(0xFFF0CC78))),
                const SizedBox(height: 4),
                Text('Saheeh International · Tanzil.net · Bayan', textScaler: TextScaler.noScaling, style: context.t.bodySmall!.copyWith(color: cream.withValues(alpha: .7), fontSize: 11)),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        BayanButton(context.l.shareImage, icon: Icons.ios_share_rounded, busy: _busy, onTap: _share),
      ],
    );
  }
}
