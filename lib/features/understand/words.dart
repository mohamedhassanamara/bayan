import 'dart:convert';
import 'dart:math' as math;

import 'package:crypto/crypto.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/published.dart';
import '../../data/quran.dart';
import '../../data/settings.dart';
import '../../design/tokens.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/config.dart';
import '../../domain/quran/scramble.dart';
import '../../domain/quran/text.dart';
import '../../domain/report.dart';
import '../../domain/srs.dart';
import '../../domain/tajweed/tajweed.dart';
import '../../services/audio.dart';
import '../lesson/word_sheets.dart';
import 'places.dart';
import 'source_text.dart';

/// Meaning, root and places of one word.
class WordCard extends ConsumerWidget {
  const WordCard({super.key, required this.r, required this.word, this.compact = false});
  final AyahRef r;
  final int word;

  /// In a bubble over the text: no credits, just the way to them.
  final bool compact;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, ar = context.isArabic, c = context.c;
    final src = ref.watch(sourcesProvider).value;
    final list = ref.watch(wordMeaningsProvider(r.surah)).value;
    final meaning = list?[r.ayah - 1]?[word];
    final gloss = ar ? null : ref.watch(glossProvider(r.surah)).value?[r.ayah - 1][word];
    final index = ref.watch(wordIndexProvider).value;
    final form = index?.formAt(r, word), roots = index?.rootsAt(r, word) ?? const <int>[];
    final n = form == null ? null : ref.watch(placesProvider((root: false, id: form))).value?.length;
    final timed = ref.watch(timingsProvider((reciter: ref.pref(Prefs.reciter), surah: r.surah))).value?.containsKey(r.ayah) ?? false;
    final spans = !compact || !ref.pref(Prefs.readTajweed) ? null : ref.watch(spansProvider(r.surah)).value?[r.ayah - 1];
    final rules = [for (final s in spans ?? const <TajweedSpan>[]) if (word >= s.fromWord && word <= s.toWord) s];
    final prose = proseStyle(context, ref, ar: true);
    final pill = compact ? null : c.raised;
    final guide = ref.watch(tajweedGuideProvider);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (gloss != null) Text(gloss, textDirection: TextDirection.ltr, style: context.t.titleMedium),
        if (meaning != null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(meaning, textDirection: TextDirection.rtl, locale: const Locale('ar'), style: prose)),
        if (list != null && meaning == null) Padding(padding: const EdgeInsets.only(top: 4), child: Text(l.wordNoMeaning, style: context.t.bodySmall)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8, runSpacing: 8,
          children: [
            if (timed) Pill(l.navLearnHear, background: pill, icon: Icons.volume_up_rounded, onTap: () => ref.read(recitationProvider.notifier).playAyah(r, fromWord: word, speed: ref.readPref(Prefs.speed))),
            if (n != null) Pill(context.d(l.wordTimes(n)), background: pill, icon: Icons.search_rounded, onTap: () => openPlaces(context, l.wordPlaces(coreWords(ref.read(quranProvider).text(r))[word]), (root: false, id: form!))),
            for (final id in roots) Pill(context.d(l.rootTimes('\u2068${index!.roots[id]}\u2069', index.counts[id])), background: pill, icon: Icons.account_tree_outlined, onTap: () => openPlaces(context, l.rootPlaces(index.roots[id]), (root: true, id: id))),
            for (final s in rules) Pill(guide.rules[s.cls]!.name(ar), icon: Icons.circle, color: guide.colors[s.category]!.reading(context.isDark), onTap: () => showRuleSheet(context, r, rules, s)),
          ],
        ),
        if (!compact && src != null) ...[
          const SizedBox(height: 6),
          if (meaning != null) CreditLine(src.all['word-meanings']!, onReport: () => openReport(context, r, ReportField.words, part: 'word:$word', work: 'word-meanings@${src.all['word-meanings']!.version}', sum: '${sha256.convert(utf8.encode(meaning))}'.substring(0, 16))),
          if (gloss != null) Text(l.glossSource, style: context.t.bodySmall),
        ],
        if (compact) Divider(height: 20, color: c.line),
      ],
    );
  }
}

/// The words of an ayah, one at a time. A long ayah shows a few words together.
class WordExplorer extends ConsumerStatefulWidget {
  const WordExplorer({super.key, required this.r, this.start = 0, this.onSeen});
  final AyahRef r;
  final int start;
  final ValueChanged<int>? onSeen;
  @override
  ConsumerState<WordExplorer> createState() => _ExplorerState();
}

class _ExplorerState extends ConsumerState<WordExplorer> {
  late final _words = splitWords(ref.read(quranProvider).text(widget.r));
  late final _parts = planRounds(_words, max: ProseRules.wordsAtOnce, min: 5);
  late var _at = widget.start.clamp(0, _words.length - 1);
  var _forward = true;

  void _go(int i) {
    if (i < 0 || i >= _words.length || i == _at) return;
    setState(() {
      _forward = i > _at;
      _at = i;
    });
    widget.onSeen?.call(i);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.c;
    final part = _parts.firstWhere((p) => _at >= p.from && _at <= p.to);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        VerseText(sliceWords(_words, part.from, part.to)!, size: part.length > 8 ? 26 : 30, highlightWord: _at - part.from, onWordTap: (w) => _go(part.from + w)),
        const SizedBox(height: 10),
        Row(
          children: [
            IconTap(Icons.arrow_back_rounded, label: l.previousWord, onTap: _at == 0 ? null : () => _go(_at - 1)),
            Expanded(
              child: Column(
                children: [
                  Text(context.d(l.wordOf(_at + 1, _words.length)), style: context.t.labelLarge),
                  const SizedBox(height: 6),
                  Padding(padding: const EdgeInsets.symmetric(horizontal: 24), child: ProgressBar((_at + 1) / _words.length, height: 4)),
                ],
              ),
            ),
            IconTap(Icons.arrow_forward_rounded, label: l.nextWord, onTap: _at == _words.length - 1 ? null : () => _go(_at + 1)),
          ],
        ),
        const SizedBox(height: 8),
        // the card turns to the next word; the verse above stays still
        GestureDetector(
          onHorizontalDragEnd: (d) {
            final v = d.primaryVelocity ?? 0;
            if (v.abs() > 200) _go(_at + ((v < 0) != rtl ? 1 : -1));
          },
          child: AnimatedSize(
            duration: context.motion(Motion.base), curve: Motion.curve, alignment: Alignment.topCenter,
            child: AnimatedSwitcher(
              duration: context.motion(Motion.base), switchInCurve: Motion.curve, switchOutCurve: Curves.easeInCubic,
              layoutBuilder: (now, before) => Stack(alignment: Alignment.topCenter, children: [for (final b in before) Positioned(top: 0, left: 0, right: 0, child: b), ?now]),
              transitionBuilder: (child, a) {
                final coming = child.key == ValueKey(_at);
                final side = (_forward == coming ? 1.0 : -1.0) * (rtl ? -1 : 1);
                return FadeTransition(opacity: a, child: context.reduceMotion ? child : SlideTransition(position: Tween(begin: Offset(.18 * side, 0), end: Offset.zero).animate(a), child: child));
              },
              child: Container(
                key: ValueKey(_at), padding: const EdgeInsets.fromLTRB(18, 16, 18, 10),
                decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(Gap.card)),
                child: WordCard(r: widget.r, word: _at),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A word's meaning in a bubble beside the word, without leaving the page.
Future<void> showWordBubble(BuildContext context, AyahRef r, int word, Rect place, {required VoidCallback onAyah}) {
  final l = context.l;
  final theme = Theme.of(context);
  return showGeneralDialog<void>(
    context: context, barrierDismissible: true, barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel, barrierColor: Colors.transparent,
    transitionDuration: context.motion(Motion.quick),
    transitionBuilder: (context, a, _, child) {
      final size = MediaQuery.sizeOf(context);
      final from = Alignment((place.center.dx / size.width * 2 - 1).clamp(-1, 1), _below(size, place) ? -1 : 1);
      return FadeTransition(opacity: a, child: context.reduceMotion ? child : ScaleTransition(scale: Tween(begin: .92, end: 1.0).animate(CurvedAnimation(parent: a, curve: Motion.curve)), alignment: from, child: child));
    },
    pageBuilder: (dialog, _, _) => Theme(
      data: theme,
      child: Builder(
        builder: (context) => CustomSingleChildLayout(
          delegate: _BubblePlace(place, MediaQuery.paddingOf(context)),
          child: Material(
            color: context.c.raised, elevation: 10, shadowColor: const Color(0x55101E17), borderRadius: BorderRadius.circular(Gap.card), clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 14, 18, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min,
                children: [
                  WordCard(r: r, word: word, compact: true),
                  Row(
                    children: [
                      Expanded(child: BayanButton(l.openAyah, kind: ButtonKind.text, dense: true, color: context.c.progress, onTap: () {
                        Navigator.pop(dialog);
                        onAyah();
                      })),
                      IconTap(Icons.outlined_flag_rounded, label: l.reportIssue, size: 20, color: context.c.inkSoft, onTap: () => openReport(context, r, ReportField.words, part: 'word:$word')),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

bool _below(Size size, Rect place) => size.height - place.bottom >= place.top;

class _BubblePlace extends SingleChildLayoutDelegate {
  _BubblePlace(this.word, this.safe);
  final Rect word;
  final EdgeInsets safe;
  @override
  BoxConstraints getConstraintsForChild(BoxConstraints c) {
    final room = _below(c.biggest, word) ? c.maxHeight - word.bottom - safe.bottom - 20 : word.top - safe.top - 20;
    return BoxConstraints(minWidth: math.min(c.maxWidth - 32, 360), maxWidth: math.min(c.maxWidth - 32, 360), maxHeight: math.max(160, math.min(room, 420)));
  }

  @override
  Offset getPositionForChild(Size size, Size child) => Offset(
    (word.center.dx - child.width / 2).clamp(16, math.max(16, size.width - child.width - 16)),
    _below(size, word) ? word.bottom + 8 : math.max(safe.top + 8, word.top - child.height - 8),
  );

  @override
  bool shouldRelayout(_BubblePlace o) => o.word != word || o.safe != safe;
}
