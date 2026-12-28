import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../../data/progress.dart';
import '../../data/quran.dart';
import '../../data/settings.dart';
import '../../design/tokens.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/config.dart';
import '../../domain/quran/text.dart';
import '../../domain/srs.dart';
import '../../domain/tajweed/tajweed.dart';
import '../../services/audio.dart';
import '../lesson/word_sheets.dart';
import '../understand/meaning.dart';
import '../understand/words.dart';
import 'ayah_sheet.dart';
import 'mushaf_text.dart';
import 'reader_sheets.dart';

const readerSizes = [24.0, 28.0, 32.0, 38.0];

/// The meaning under each ayah. On from the start when reading ayah by ayah.
bool understands(WidgetRef ref) => ref.pref(Prefs.understand) ?? ref.pref(Prefs.readLayout) == 'ayah';

class ReaderScreen extends ConsumerStatefulWidget {
  const ReaderScreen({super.key, required this.start});
  final AyahRef start;
  @override
  ConsumerState<ReaderScreen> createState() => _ReaderState();
}

class _ReaderState extends ConsumerState<ReaderScreen> {
  late final Quran _q = ref.read(quranProvider);
  late final Recitation _audio;
  late final ProgressStore _store;
  late AyahRef _here = widget.start;
  late int _page = _q.pageOf(widget.start);
  late PageController _pages = PageController(initialPage: _page - 1);
  final _list = GlobalKey<_ScrollLayoutState>();
  final _single = GlobalKey<_AyahLayoutState>();
  AyahRef? _selected;
  var _chrome = true;
  Timer? _read;

  @override
  void initState() {
    super.initState();
    _audio = ref.read(recitationProvider.notifier);
    _store = ref.read(progressProvider.notifier);
    if (ref.read(settingsProvider)(Prefs.keepAwake)) WakelockPlus.enable().ignore();
    _arm();
  }

  @override
  void dispose() {
    _read?.cancel();
    _pages.dispose();
    WakelockPlus.disable().ignore();
    super.dispose();
  }

  String get _layout => ref.read(settingsProvider)(Prefs.readLayout);

  void _arm() {
    _read?.cancel();
    final p = _page, r = _here;
    _read = _layout == 'ayah'
        ? Timer(Duration(seconds: ReadRules.ayahSeconds(coreWords(_q.text(r)).length)), () => _store.readAyah(r))
        : Timer(const Duration(seconds: ReadRules.pageSeconds), () => _store.readPage(p));
  }

  /// The new layout opens where the old one was.
  void _relaid(String layout) {
    if (layout == 'pages' && !_pages.hasClients) {
      _pages.dispose();
      _pages = PageController(initialPage: _page - 1);
    }
    _arm();
  }

  void _moved(AyahRef r, int page) {
    final fresh = page != _page || (_layout == 'ayah' && r != _here);
    _here = r;
    Future.microtask(() => _store.setKv('lastRead', {'s': r.surah, 'a': r.ayah}));
    setState(() => _page = page);
    if (fresh) _arm();
  }

  void _jump(AyahRef r) {
    final page = _q.pageOf(r);
    if (_pages.hasClients) {
      (page - _page).abs() <= 2 && !context.reduceMotion ? _pages.animateToPage(page - 1, duration: Motion.slow, curve: Motion.curve) : _pages.jumpToPage(page - 1);
    } else {
      _pages.dispose();
      _pages = PageController(initialPage: page - 1);
    }
    _list.currentState?.jump(r);
    _single.currentState?.jump(r);
    _moved(r, page);
  }

  Future<void> _ayah(AyahRef r) async {
    setState(() => _selected = r);
    await showAyahSheet(context, r);
    if (mounted) setState(() => _selected = null);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ar = context.isArabic;
    final layout = ref.pref(Prefs.readLayout);
    final pages = layout == 'pages';
    final play = ref.watch(recitationProvider);
    ref.listen(settingsProvider.select((s) => s(Prefs.readLayout)), (_, v) => _relaid(v));
    ref.listen(recitationProvider.select((p) => p.mode == PlayMode.read ? p.ref : null), (_, r) {
      if (r == null) return;
      if (pages && _q.pageOf(r) != _page) _jump(r);
      if (layout == 'ayah' && r != _here) _jump(r);
      _list.currentState?.follow(r);
    });
    final paper = switch (ref.pref(Prefs.readTheme)) { 'sepia' => BayanColors.sepia, 'dark' => BayanColors.dark, _ => null };
    final theme = paper == null ? Theme.of(context) : buildTheme(paper, paper == BayanColors.dark ? Brightness.dark : Brightness.light, arabic: ar);
    final reading = play.mode == PlayMode.read;
    final s = _q.surah(_here.surah);
    return AnimatedTheme(
      data: theme,
      duration: context.motion(Motion.base),
      child: Builder(
        builder: (context) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: context.c.page.computeLuminance() > .4 ? SystemUiOverlayStyle.dark : SystemUiOverlayStyle.light,
          child: Scaffold(
            body: SafeArea(
              bottom: false,
              child: Column(
                children: [
                  AnimatedCrossFade(
                    duration: context.motion(Motion.base), crossFadeState: _chrome ? CrossFadeState.showFirst : CrossFadeState.showSecond, sizeCurve: Motion.curve,
                    secondChild: const SizedBox(width: double.infinity, height: 8),
                    firstChild: SizedBox(
                      height: 58,
                      child: Row(
                        children: [
                          IconTap(Icons.arrow_back_rounded, label: l.back, onTap: () => context.canPop() ? context.pop() : context.go('/read')),
                          Expanded(
                            child: Pressable(
                              label: '${s.name(ar)}. ${l.pageN(_page)}. ${l.chooseSurah}',
                              onTap: () async {
                                final r = await showJumpSheet(context, _page);
                                if (r != null && mounted) _jump(r);
                              },
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(s.name(ar), maxLines: 1, overflow: TextOverflow.ellipsis, textScaler: TextScaler.noScaling, style: context.t.titleMedium),
                                  Text('${l.pageN(_page)} · ${l.juzN(_q.juzOf(_here))}', maxLines: 1, textScaler: TextScaler.noScaling, style: context.t.bodySmall),
                                ],
                              ),
                            ),
                          ),
                          IconTap(reading ? Icons.graphic_eq_rounded : Icons.headphones_rounded, label: l.playFromHere, color: reading ? context.c.progress : null, onTap: () => reading ? showPlayerSheet(context) : _audio.playFrom(_here)),
                          IconTap(Icons.text_fields_rounded, label: l.readOptions, onTap: () => showReaderOptions(context)),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: context.motion(Motion.base),
                      child: pages
                          ? Directionality(
                              key: const ValueKey('pages'), textDirection: TextDirection.rtl,
                              child: PageView.builder(
                                controller: _pages, itemCount: Quran.pageCount,
                                onPageChanged: (i) => _moved(_q.pageStart(i + 1), i + 1),
                                itemBuilder: (_, i) => Directionality(textDirection: ar ? TextDirection.rtl : TextDirection.ltr, child: MushafPage(page: i + 1, selected: _selected, onAyah: _ayah, onBlank: () => setState(() => _chrome = !_chrome))),
                              ),
                            )
                          : layout == 'ayah'
                          ? _AyahLayout(key: _single, start: _here, onAyah: _ayah, onHere: (r) => _moved(r, _q.pageOf(r)))
                          : _ScrollLayout(key: _list, start: _here, selected: _selected, onAyah: _ayah, onHere: (r) => _moved(r, _q.pageOf(r))),
                    ),
                  ),
                  AnimatedSize(duration: context.motion(Motion.base), curve: Motion.curve, child: reading ? const PlayerBar() : SizedBox(width: double.infinity, height: MediaQuery.paddingOf(context).bottom)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The surah's opening: its name, and the basmala where the mushaf has it.
class SurahOpening extends ConsumerWidget {
  const SurahOpening({super.key, required this.surah, this.size = 26});
  final int surah;
  final double size;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = ref.watch(quranProvider);
    final s = q.surah(surah);
    final c = context.c;
    return Column(
      children: [
        Container(
          width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 4),
          decoration: BoxDecoration(border: Border.symmetric(horizontal: BorderSide(color: c.gold.withValues(alpha: .6)))),
          child: Text('سورة ${s.ar}', textAlign: TextAlign.center, textScaler: TextScaler.noScaling, style: context.t.titleMedium!.copyWith(fontFamily: 'IBM Plex Sans Arabic', height: 1.55, color: c.goldInk)),
        ),
        if (surah != 1 && surah != 9) Text(q.basmala, textDirection: TextDirection.rtl, textScaler: TextScaler.noScaling, style: verseStyle(context, size * .88, height: 2)),
      ],
    );
  }
}

class MushafPage extends ConsumerWidget {
  const MushafPage({super.key, required this.page, required this.onAyah, this.selected, this.onBlank});
  final int page;
  final AyahRef? selected;
  final void Function(AyahRef r) onAyah;
  final VoidCallback? onBlank;

  static final _fit = <(int, int, int, int), double>{};

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = ref.watch(quranProvider);
    final refs = q.page(page);
    final parts = <(int, int, List<String>)>[];
    for (final r in refs) {
      if (parts.isEmpty || parts.last.$1 != r.surah) parts.add((r.surah, r.ayah, []));
      parts.last.$3.add(q.text(r));
    }
    final translate = ref.pref(Prefs.readTranslation);
    final colour = ref.pref(Prefs.readTajweed);
    // a phone set to large text gets a larger page, which then scrolls
    final step = (ref.pref(Prefs.readSize) + (MediaQuery.textScalerOf(context).scale(10) >= 14 ? 1 : 0)).clamp(0, 3);
    final play = ref.watch(recitationProvider);
    final on = play.mode == PlayMode.read;
    if (translate || understands(ref)) {
      return ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [for (final r in refs) AyahBlock(r: r, size: readerSizes[step], selected: selected == r, onTap: onAyah)],
      );
    }
    return LayoutBuilder(
      builder: (context, box) {
        const pad = 22.0;
        final w = math.min(box.maxWidth - pad * 2, 620.0);
        final openings = parts.where((p) => p.$2 == 1).length;
        double height(double size) => parts.fold(0.0, (h, p) => h + MushafText.measure(context, p.$3, size, w)) + openings * (48 + size * 1.9) + 16;
        // largest size that shows the whole page at once; bigger settings scroll
        final size = _fit[(page, w.round(), box.maxHeight.round(), step)] ??= () {
          var lo = 15.0, hi = 34.0;
          for (var i = 0; i < 6; i++) {
            final mid = (lo + hi) / 2;
            height(mid) <= box.maxHeight ? lo = mid : hi = mid;
          }
          return math.max(lo, 17.0) * const [1.0, 1.15, 1.3, 1.5][step];
        }();
        return GestureDetector(
          behavior: HitTestBehavior.opaque,
          excludeFromSemantics: true,
          onTap: onBlank,
          child: SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight),
              child: Center(
                child: SizedBox(
                  width: w,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      for (final (s, from, texts) in parts) ...[
                        if (from == 1) Padding(padding: const EdgeInsets.only(top: 6), child: SurahOpening(surah: s, size: size)),
                        MushafText(
                          surah: s, from: from, texts: texts, size: size, spans: colour ? ref.watch(spansProvider(s)).value : null,
                          ayah: on && play.ref!.surah == s ? play.ref!.ayah : null, word: play.word, selected: selected?.surah == s ? selected!.ayah : null,
                          onTap: onAyah, onLongPress: (r, w) => _fromWord(ref, r, w),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Long press on a word: recitation moves there.
Future<void> _fromWord(WidgetRef ref, AyahRef r, int w) async {
  final a = ref.read(recitationProvider.notifier);
  final p = ref.read(recitationProvider);
  if (p.mode != PlayMode.read || p.ref != r) await a.playFrom(r);
  await a.seekWord(w);
}

/// One ayah with its translation, for the scroll layout.
class AyahBlock extends ConsumerWidget {
  const AyahBlock({super.key, required this.r, required this.size, required this.onTap, this.selected = false, this.translation, this.onRule, this.rule});
  final AyahRef r;
  final double size;
  final bool selected;

  /// Overrides the reading option.
  final bool? translation;

  /// Opens the rule behind a coloured letter; [rule] is the one being read about.
  final void Function(List<TajweedSpan> spans, TajweedSpan s)? onRule;
  final TajweedSpan? rule;
  final void Function(AyahRef r) onTap;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = ref.watch(quranProvider);
    final word = ref.watch(recitationProvider.select((p) => p.mode == PlayMode.read && p.ref == r ? p.word : -2));
    final spans = ref.pref(Prefs.readTajweed) ? ref.watch(spansProvider(r.surah)).value : null;
    final en = translation ?? ref.pref(Prefs.readTranslation) ? ref.watch(translationProvider).value : null;
    final mine = spans?[r.ayah - 1] ?? const <TajweedSpan>[];
    final mark = ref.watch(progressProvider.select((p) => p.marks[r]));
    final understand = understands(ref);
    final c = context.c;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (r.ayah == 1) Padding(padding: const EdgeInsets.only(top: 22, bottom: 8), child: SurahOpening(surah: r.surah, size: size)),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: () => onTap(r),
          child: AnimatedContainer(
            duration: context.motion(Motion.quick),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: selected || word > -2 ? c.progressSoft : c.progressSoft.withValues(alpha: 0), borderRadius: BorderRadius.circular(18)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                VerseText(q.text(r), size: size, ayah: r.ayah, align: TextAlign.start, spans: mine, underline: onRule != null && ref.pref(Prefs.underline), selectedSpan: rule, onSpanTap: onRule == null || mine.isEmpty ? null : (s) => onRule!(mine, s), highlightWord: word >= 0 ? word : null, onWordTap: (_) => onTap(r), onWordAt: understand ? (w, place) => showWordBubble(context, r, w, place, onAyah: () => onTap(r)) : null, onWordLongPress: (w) => _fromWord(ref, r, w)),
                if (en != null) Text(en[r.surah - 1][r.ayah - 1], textDirection: TextDirection.ltr, style: context.t.bodyLarge!.copyWith(color: c.inkSoft, height: 1.5)),
                if (understand) Padding(padding: const EdgeInsets.only(top: 12), child: MeaningView(r: r)),
                if (mark?.bookmarked ?? false) Align(alignment: AlignmentDirectional.centerEnd, child: Icon(Icons.bookmark_rounded, size: 18, color: c.gold)),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

/// One ayah at a time with its meaning. Turns in the direction of the app's
/// language, like the buttons below it.
class _AyahLayout extends ConsumerStatefulWidget {
  const _AyahLayout({super.key, required this.start, required this.onAyah, required this.onHere});
  final AyahRef start;
  final void Function(AyahRef r) onAyah, onHere;
  @override
  ConsumerState<_AyahLayout> createState() => _AyahLayoutState();
}

class _AyahLayoutState extends ConsumerState<_AyahLayout> {
  late final Quran _q = ref.read(quranProvider);
  late int _at = _q.indexOf(widget.start);
  late final _pages = PageController(initialPage: _at);

  void jump(AyahRef r) => _go(_q.indexOf(r));

  void _go(int i) {
    if (i < 0 || i >= ayahTotal || i == _at) return;
    (i - _at).abs() == 1 && !context.reduceMotion ? _pages.animateToPage(i, duration: Motion.slow, curve: Motion.curve) : _pages.jumpToPage(i);
  }

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, r = _q.refAt(_at);
    return Column(
      children: [
        Expanded(
          // A whole width: 6236 pages of a broken one add up to a rounding error that Flutter rejects.
          child: LayoutBuilder(
            builder: (_, box) => Center(
              child: SizedBox(
                width: box.maxWidth.floorToDouble(),
                child: PageView.builder(
                  controller: _pages, itemCount: ayahTotal,
                  onPageChanged: (i) {
                    setState(() => _at = i);
                    widget.onHere(_q.refAt(i));
                  },
                  itemBuilder: (_, i) => AyahPage(r: _q.refAt(i), onTap: widget.onAyah),
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          child: Row(
            children: [
              IconTap(Icons.arrow_back_rounded, label: l.previousAyah, onTap: _at == 0 ? null : () => _go(_at - 1)),
              Expanded(
                child: Pressable(
                  label: '${l.ayahOf(r.ayah, _q.surah(r.surah).count)}. ${l.ayahActions}', onTap: () => widget.onAyah(r),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 48),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Flexible(child: Text(context.d(l.ayahOf(r.ayah, _q.surah(r.surah).count)), style: context.t.labelLarge)),
                        const SizedBox(width: 8),
                        Icon(Icons.more_horiz_rounded, size: 20, color: context.c.inkSoft),
                      ],
                    ),
                  ),
                ),
              ),
              IconTap(Icons.arrow_forward_rounded, label: l.nextAyahPlay, onTap: _at == ayahTotal - 1 ? null : () => _go(_at + 1)),
            ],
          ),
        ),
      ],
    );
  }
}

/// The verse, its meaning and its words, on one scrolling page.
class AyahPage extends ConsumerStatefulWidget {
  const AyahPage({super.key, required this.r, required this.onTap});
  final AyahRef r;
  final void Function(AyahRef r) onTap;
  @override
  ConsumerState<AyahPage> createState() => _AyahPageState();
}

class _AyahPageState extends ConsumerState<AyahPage> {
  TajweedSpan? _rule;

  void _explain(List<TajweedSpan> spans, TajweedSpan s) {
    setState(() => _rule = s);
    showRuleSheet(context, widget.r, spans, s, onSelect: (x) => mounted ? setState(() => _rule = x) : null);
  }

  @override
  Widget build(BuildContext context) => ListView(
    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
    children: [
      AyahBlock(
        r: widget.r, size: readerSizes[ref.pref(Prefs.readSize).clamp(0, 3)], onTap: widget.onTap, translation: !context.isArabic || ref.pref(Prefs.readTranslation),
        onRule: _explain, rule: _rule,
      ),
      const SizedBox(height: 8),
      Wrap(
        alignment: WrapAlignment.center, spacing: 8, runSpacing: 8,
        children: [
          Pill(context.l.tabWords, icon: Icons.text_snippet_outlined, onTap: () => showAyahSheet(context, widget.r, tab: AyahTab.words)),
          Pill(context.l.tabMore, icon: Icons.menu_book_rounded, onTap: () => showAyahSheet(context, widget.r, tab: AyahTab.more)),
        ],
      ),
    ],
  );
}

/// Endless scroll in both directions from any ayah.
class _ScrollLayout extends ConsumerStatefulWidget {
  const _ScrollLayout({super.key, required this.start, required this.onAyah, required this.onHere, this.selected});
  final AyahRef start;
  final AyahRef? selected;
  final void Function(AyahRef r) onAyah, onHere;
  @override
  ConsumerState<_ScrollLayout> createState() => _ScrollLayoutState();
}

class _ScrollLayoutState extends ConsumerState<_ScrollLayout> {
  late final Quran _q = ref.read(quranProvider);
  late int _anchor = _q.indexOf(widget.start);
  final _center = GlobalKey();
  var _scroll = ScrollController();
  final _built = <int, BuildContext>{};
  int _top = -1;

  void jump(AyahRef r) => setState(() {
    _anchor = _q.indexOf(r);
    _built.clear();
    _scroll.dispose();
    _scroll = ScrollController();
  });

  void follow(AyahRef r) {
    final c = _built[_q.indexOf(r)];
    if (c != null && c.mounted) {
      Scrollable.ensureVisible(c, alignment: .2, duration: context.motion(Motion.slow), curve: Motion.curve);
    } else {
      jump(r);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool _onScroll(ScrollNotification n) {
    if (n is! ScrollEndNotification) return false;
    final box = context.findRenderObject()! as RenderBox;
    int? best;
    for (final e in _built.entries) {
      if (!e.value.mounted) continue;
      final b = e.value.findRenderObject();
      if (b is! RenderBox || !b.attached) continue;
      if (b.localToGlobal(Offset(0, b.size.height), ancestor: box).dy > 30 && (best == null || e.key < best)) best = e.key;
    }
    if (best != null && best != _top) {
      _top = best;
      widget.onHere(_q.refAt(best));
    }
    return false;
  }

  Widget _item(int i) => Builder(
    key: ValueKey(i),
    builder: (c) {
      _built[i] = c;
      final r = _q.refAt(i);
      return Padding(padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2), child: AyahBlock(r: r, size: readerSizes[ref.pref(Prefs.readSize).clamp(0, 3)], selected: widget.selected == r, onTap: widget.onAyah));
    },
  );

  @override
  Widget build(BuildContext context) => NotificationListener<ScrollNotification>(
    onNotification: _onScroll,
    child: CustomScrollView(
      key: ValueKey(_anchor), controller: _scroll, center: _center,
      slivers: [
        SliverList.builder(itemCount: _anchor, itemBuilder: (_, i) => _item(_anchor - 1 - i)),
        SliverList.builder(key: _center, itemCount: 6236 - _anchor, itemBuilder: (_, i) => _item(_anchor + i)),
      ],
    ),
  );
}
