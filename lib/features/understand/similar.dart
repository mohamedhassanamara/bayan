import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/published.dart';
import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/quran/similar.dart';
import '../../domain/quran/text.dart';
import '../../domain/report.dart';
import '../../domain/srs.dart';
import '../../l10n/app_localizations.dart';
import '../reader/ayah_sheet.dart';
import 'source_text.dart';

String likenessLabel(AppLocalizations l, Likeness k) => switch (k) {
  Likeness.same => l.likeSame,
  Likeness.near => l.likeNear,
  Likeness.opening => l.likeOpening,
  Likeness.ending => l.likeEnding,
  Likeness.phrase => l.likePhrase,
};

void openSimilar(BuildContext context, AyahRef r, {int start = 0}) =>
    Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => SimilarPage(r: r, start: start)));

/// Two ayahs one under the other, with the places where they part. No reason is given.
class SimilarPage extends ConsumerStatefulWidget {
  const SimilarPage({super.key, required this.r, this.start = 0});
  final AyahRef r;
  final int start;
  @override
  ConsumerState<SimilarPage> createState() => _SimilarState();
}

class _SimilarState extends ConsumerState<SimilarPage> with SingleTickerProviderStateMixin {
  late var _at = widget.start;
  var _forward = true, _cover = false;
  final _shown = <(bool, int)>{};

  /// The marks appear once both ayahs are in place.
  late final _marks = AnimationController(vsync: this, duration: Motion.slow);
  Timer? _wait;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_marks.value == 0) _light();
  }

  void _light() {
    _wait?.cancel();
    if (context.reduceMotion) {
      _marks.value = 1;
      return;
    }
    _marks.value = 0;
    _wait = Timer(Motion.base, () => mounted ? _marks.forward() : null);
  }

  @override
  void dispose() {
    _wait?.cancel();
    _marks.dispose();
    super.dispose();
  }

  void _go(int i, int n) {
    if (i < 0 || i >= n) return;
    setState(() {
      _forward = i > _at;
      _at = i;
      _shown.clear();
    });
    _light();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.c, q = ref.watch(quranProvider);
    final list = ref.watch(similarProvider(widget.r.surah)).value?[widget.r.ayah - 1];
    final rtl = Directionality.of(context) == TextDirection.rtl;
    if (list == null || list.isEmpty) return Scaffold(appBar: BayanAppBar(title: l.similarTitle));
    final s = list[_at.clamp(0, list.length - 1)], other = q.refAt(s.other);
    final a = q.text(widget.r), b = q.text(other);
    final d = differences(s, coreWords(a), coreWords(b));
    final run = s.kind.index >= Likeness.opening.index;
    Widget verse(AyahRef r, String text, Set<int> marks, int from, bool mine) => AnimatedBuilder(
      animation: _marks,
      builder: (context, _) => VerseText(
        text, size: splitWords(text).length > 30 ? 24 : 28, ayah: r.ayah, align: TextAlign.start,
        marks: _cover ? const {} : marks, strength: _marks.value,
        covers: _cover ? {for (final m in marks) if (!_shown.contains((mine, m))) m} : const {},
        highlightRange: run ? (from, from + s.length - 1) : null,
        onWordTap: (w) => _cover && marks.contains(w) && !_shown.contains((mine, w)) ? setState(() => _shown.add((mine, w))) : showAyahSheet(context, r),
      ),
    );
    Widget side(AyahRef r, String text, Set<int> marks, int from, bool mine) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.d('${q.surah(r.surah).name(context.isArabic)} ${r.surah}:${r.ayah}'), style: context.t.titleMedium!.copyWith(color: mine ? c.ink : c.progress)),
        verse(r, text, marks, from, mine),
        // for a repeated ayah, what follows is what tells the two places apart
        if (s.kind == Likeness.same && r.ayah < q.surah(r.surah).count) ...[
          Text(l.whatFollows, style: context.t.bodySmall),
          VerseText(q.text((surah: r.surah, ayah: r.ayah + 1)), size: 24, ayah: r.ayah + 1, align: TextAlign.start, color: c.inkSoft),
        ],
      ],
    );
    Widget key(Color color, String t) => Row(mainAxisSize: MainAxisSize.min, children: [Container(width: 18, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4))), const SizedBox(width: 7), Flexible(child: Text(t, style: context.t.bodySmall))]);
    return Scaffold(
      appBar: BayanAppBar(title: l.similarTitle, actions: [IconTap(Icons.outlined_flag_rounded, label: l.reportIssue, size: 20, color: c.inkSoft, onTap: () => openReport(context, widget.r, ReportField.similar))]),
      body: GestureDetector(
        behavior: HitTestBehavior.translucent,
        onHorizontalDragEnd: (x) {
          final v = x.primaryVelocity ?? 0;
          if (v.abs() > 250) _go(_at + ((v < 0) != rtl ? 1 : -1), list.length);
        },
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            side(widget.r, a, d.a, s.from, true),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: Divider(color: c.line)),
                Padding(padding: const EdgeInsets.symmetric(horizontal: 12), child: AnimatedSwitcher(duration: context.motion(Motion.base), child: Text(likenessLabel(l, s.kind), key: ValueKey(s.kind), textAlign: TextAlign.center, style: context.t.labelLarge))),
                Expanded(child: Divider(color: c.line)),
              ],
            ),
            const SizedBox(height: 14),
            AnimatedSize(
              duration: context.motion(Motion.base), curve: Motion.curve, alignment: Alignment.topCenter,
              child: AnimatedSwitcher(
                duration: context.motion(Motion.base), switchInCurve: Motion.curve,
                layoutBuilder: (now, before) => Stack(alignment: Alignment.topCenter, children: [for (final x in before) Positioned(top: 0, left: 0, right: 0, child: x), ?now]),
                transitionBuilder: (child, x) {
                  final side = (_forward == (child.key == ValueKey(_at)) ? 1.0 : -1.0) * (rtl ? -1 : 1);
                  return FadeTransition(opacity: x, child: context.reduceMotion ? child : SlideTransition(position: Tween(begin: Offset(.25 * side, 0), end: Offset.zero).animate(x), child: child));
                },
                child: KeyedSubtree(key: ValueKey(_at), child: side(other, b, d.b, s.otherFrom, false)),
              ),
            ),
            const SizedBox(height: 18),
            Wrap(spacing: 18, runSpacing: 8, children: [if (run) key(c.progressSoft, l.sharedWords), if (d.a.isNotEmpty || d.b.isNotEmpty) key(_cover ? c.line : c.highlight, run ? l.whereTheyPart : l.differentWords)]),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 6, 12, 10),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (d.a.isNotEmpty || d.b.isNotEmpty)
                BayanButton(_cover ? l.showDifferences : l.coverDifferences, kind: _cover ? ButtonKind.soft : ButtonKind.filled, icon: _cover ? Icons.visibility_rounded : Icons.visibility_off_rounded, onTap: () => setState(() {
                  _cover = !_cover;
                  _shown.clear();
                })),
              if (list.length > 1)
                Row(
                  children: [
                    IconTap(Icons.arrow_back_rounded, label: l.previousLabel, onTap: _at == 0 ? null : () => _go(_at - 1, list.length)),
                    Expanded(child: Text(context.d(l.nOfM(_at + 1, list.length)), textAlign: TextAlign.center, style: context.t.labelLarge)),
                    IconTap(Icons.arrow_forward_rounded, label: l.next, onTap: _at == list.length - 1 ? null : () => _go(_at + 1, list.length)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}
