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
import '../lesson/commentary_view.dart';
import '../lesson/word_sheets.dart';

Future<void> showAyahSheet(BuildContext context, AyahRef r) => showBayanSheet(context, builder: (_) => _AyahSheet(r: r));

class _AyahSheet extends ConsumerStatefulWidget {
  const _AyahSheet({required this.r});
  final AyahRef r;
  @override
  ConsumerState<_AyahSheet> createState() => _AyahSheetState();
}

class _AyahSheetState extends ConsumerState<_AyahSheet> {
  late final _note = TextEditingController(text: ref.read(progressProvider).marks[widget.r]?.note ?? '');
  late var _writing = _note.text.isNotEmpty;
  late final ProgressStore _store;
  @override
  void initState() {
    super.initState();
    _store = ref.read(progressProvider.notifier);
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
    final l = context.l, r = widget.r, c = context.c;
    final q = ref.watch(quranProvider);
    final s = q.surah(r.surah);
    final text = q.text(r);
    final en = ref.watch(translationProvider).value?[r.surah - 1][r.ayah - 1] ?? '';
    final mark = ref.watch(progressProvider.select((p) => p.marks[r]));
    final info = ref.watch(wordInfoProvider(r.surah)).value?[r.ayah - 1];
    final words = coreWords(text);
    final saved = mark?.bookmarked ?? false;
    Widget action(IconData i, String t, VoidCallback f, {bool on = false}) => Expanded(
      child: Pressable(
        onTap: f, selected: on,
        child: Column(
          children: [
            AnimatedContainer(duration: context.motion(Motion.quick), width: 50, height: 50, decoration: BoxDecoration(color: on ? c.goldSoft : c.card, shape: BoxShape.circle), child: Icon(i, color: on ? c.goldInk : c.ink)),
            const SizedBox(height: 6),
            Text(t, maxLines: 2, textAlign: TextAlign.center, overflow: TextOverflow.ellipsis, style: context.t.bodySmall),
          ],
        ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('${l.readingFrom(s.name(context.isArabic), r.ayah)} · ${l.pageN(q.pageOf(r))}', style: context.t.bodySmall),
        if (q.sajda.contains(r)) Padding(padding: const EdgeInsets.only(top: 6), child: Align(alignment: AlignmentDirectional.centerStart, child: Pill(l.sajdaHere, color: c.goldInk, background: c.goldSoft))),
        VerseText(text, size: words.length > 40 ? 24 : 28, ayah: r.ayah, onWordTap: (w) => showWordSheet(context, r, w)),
        const SizedBox(height: 8),
        Text(en, textDirection: TextDirection.ltr, style: context.t.bodyLarge),
        const SizedBox(height: 18),
        BayanButton(l.memorizeThis, icon: Icons.spa_rounded, onTap: () {
          final router = GoRouter.of(context);
          Navigator.pop(context);
          ref.read(recitationProvider.notifier).stop();
          router.push('/lesson/${r.surah}/${r.ayah}');
        }),
        const SizedBox(height: 18),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            action(Icons.play_arrow_rounded, l.playFromHere, () {
              Navigator.pop(context);
              ref.read(recitationProvider.notifier).playFrom(r);
            }),
            action(saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded, saved ? l.bookmarked : l.bookmark, () => _store.setMark(r, bookmarked: !saved), on: saved),
            action(Icons.edit_note_rounded, l.noteLabel, () => setState(() => _writing = !_writing), on: _writing),
            action(Icons.ios_share_rounded, l.shareImage, () => showShareSheet(context, r)),
          ],
        ),
        AnimatedSize(
          duration: context.motion(Motion.base), curve: Motion.curve,
          child: _writing ? Padding(padding: const EdgeInsets.only(top: 16), child: TextField(controller: _note, minLines: 2, maxLines: 6, maxLength: 2000, decoration: InputDecoration(hintText: l.noteHint, counterText: ''))) : const SizedBox(width: double.infinity),
        ),
        SectionTitle(l.commentary),
        CommentaryView(ayah: r),
        SectionTitle(l.wordByWord),
        Directionality(
          textDirection: TextDirection.rtl,
          child: Wrap(
            spacing: 8, runSpacing: 10,
            children: [
              for (var i = 0; i < words.length; i++)
                Pressable(
                  onTap: () => showWordSheet(context, r, i),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minWidth: 56, maxWidth: 140),
                    child: Column(children: [Text(words[i], style: verseStyle(context, 23, height: 1.8)), Text(info?[i].gloss ?? '', textDirection: TextDirection.ltr, textAlign: TextAlign.center, maxLines: 2, style: context.t.bodySmall)]),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 18),
        BayanButton(l.reportIssue, kind: ButtonKind.text, icon: Icons.flag_outlined, onTap: () {
          final router = GoRouter.of(context);
          Navigator.pop(context);
          router.push('/report?s=${r.surah}&a=${r.ayah}');
        }),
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
