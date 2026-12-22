import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/daily.dart';
import '../../data/prayer.dart';
import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../l10n/app_localizations.dart';
import '../../services/feedback.dart';
import '../home/home_screen.dart' show clockText;
import '../tasbih/tasbih_screen.dart' show duaStyle;

String duaCategoryName(AppLocalizations l, String c) => switch (c) {
  'morning' => l.cat_morning, 'evening' => l.cat_evening, 'prayer' => l.cat_prayer, 'sleep' => l.cat_sleep, 'wake' => l.cat_wake, 'home' => l.cat_home,
  'mosque' => l.cat_mosque, 'food' => l.cat_food, 'travel' => l.cat_travel, 'distress' => l.cat_distress, 'choice' => l.cat_choice, 'illness' => l.cat_illness,
  'loss' => l.cat_loss, 'weather' => l.cat_weather, 'people' => l.cat_people, 'forgive' => l.cat_forgive, 'hajj' => l.cat_hajj, 'favourites' => l.adFavourites, _ => l.duaAdhkar,
};

IconData duaCategoryIcon(String c) => switch (c) {
  'morning' => Icons.wb_sunny_outlined, 'evening' => Icons.wb_twilight_rounded, 'prayer' => Icons.task_alt_rounded, 'sleep' => Icons.bedtime_outlined, 'wake' => Icons.light_mode_outlined,
  'home' => Icons.home_outlined, 'mosque' => Icons.mosque_outlined, 'food' => Icons.restaurant_rounded, 'travel' => Icons.route_outlined, 'distress' => Icons.water_drop_outlined,
  'choice' => Icons.alt_route_rounded, 'illness' => Icons.healing_outlined, 'loss' => Icons.spa_outlined, 'weather' => Icons.thunderstorm_outlined, 'people' => Icons.groups_outlined,
  'forgive' => Icons.refresh_rounded, _ => Icons.explore_outlined,
};

class AdhkarScreen extends ConsumerStatefulWidget {
  const AdhkarScreen({super.key});
  @override
  ConsumerState<AdhkarScreen> createState() => _AdhkarState();
}

class _AdhkarState extends ConsumerState<AdhkarScreen> {
  final _text = TextEditingController();
  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.c;
    final lib = ref.watch(duasProvider).value;
    final p = ref.watch(prayerProvider);
    final utc = p.now.toUtc();
    final fav = ref.watch(duaFavouritesProvider);
    final done = ref.watch(adhkarTodayProvider);
    // morning until dhuhr, evening from asr to isha, sleep after that
    final now = utc.isBefore(p.day.fajr) || utc.isAfter(p.day.isha) ? 'sleep' : utc.isBefore(p.day.dhuhr) ? 'morning' : utc.isBefore(p.day.asr) ? 'prayer' : 'evening';
    final until = switch (now) { 'morning' => p.day.dhuhr, 'evening' => p.day.isha, _ => null };
    double part(String cat) {
      final items = lib?.of(cat) ?? const <Dua>[];
      if (items.isEmpty) return 0;
      return items.where((d) => (done['$cat/${d.id}'] ?? 0) >= d.repeat).length / items.length;
    }

    final found = lib?.search(_text.text, ref.watch(quranProvider)) ?? const <Dua>[];
    final searching = _text.text.trim().length > 1;
    void open(String cat) => context.push('/adhkar/$cat');
    return Scaffold(
      appBar: BayanAppBar(title: l.duaAdhkar),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 30),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        children: [
          TextField(
            controller: _text, onChanged: (_) => setState(() {}), textInputAction: TextInputAction.search,
            decoration: InputDecoration(hintText: l.adSearch, prefixIcon: const Icon(Icons.search_rounded), suffixIcon: _text.text.isEmpty ? null : IconTap(Icons.close_rounded, label: l.close, size: 20, onTap: () => setState(_text.clear))),
          ),
          const SizedBox(height: 16),
          AnimatedSwitcher(
            duration: context.motion(Motion.base),
            layoutBuilder: (a, b) => Stack(alignment: Alignment.topCenter, children: [...b, ?a]),
            child: searching
                ? Column(
                    key: const ValueKey('found'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(context.d(found.isEmpty ? l.searchNone : l.adCount(found.length)), style: context.t.bodyMedium)),
                      for (final d in found.take(30)) Padding(padding: const EdgeInsets.only(bottom: 26), child: DuaView(d)),
                    ],
                  )
                : Column(
                    key: const ValueKey('list'),
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Pressable(
                        onTap: () => open(now),
                        child: Container(
                          padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: const Color(0xFF193326), borderRadius: BorderRadius.circular(Gap.card)),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(p.real && until != null ? l.adhkarNow(clockText(context, p.local(until))) : l.adNow, style: context.t.labelLarge!.copyWith(color: const Color(0xD9FDF8EA))),
                                    const SizedBox(height: 2),
                                    Text(now == 'morning' ? l.morningAdhkar : now == 'evening' ? l.eveningAdhkar : duaCategoryName(l, now), style: context.t.titleLarge!.copyWith(color: const Color(0xFFFDF8EA))),
                                  ],
                                ),
                              ),
                              Ring(part(now), size: 48, stroke: 5, color: const Color(0xFF8FCBA5), track: const Color(0x40FDF8EA), child: const Icon(Icons.play_arrow_rounded, color: Color(0xFFFDF8EA))),
                            ],
                          ),
                        ),
                      ),
                      SectionTitle(l.adDaily),
                      RowGroup(
                        children: [
                          for (final cat in dailyDuaCategories)
                            RowItem(
                              leading: Icon(duaCategoryIcon(cat), color: c.progress), title: duaCategoryName(l, cat),
                              trailing: part(cat) >= 1 ? Icon(Icons.check_circle_rounded, color: c.progress) : part(cat) > 0 ? Ring(part(cat), size: 24, stroke: 3.5) : Text('${lib?.of(cat).length ?? ''}', style: context.t.bodyMedium),
                              onTap: () => open(cat),
                            ),
                        ],
                      ),
                      SectionTitle(l.adSituations),
                      LayoutBuilder(
                        builder: (context, box) {
                          final wide = MediaQuery.textScalerOf(context).scale(10) > 13;
                          final w = wide ? box.maxWidth : (box.maxWidth - 10) / 2;
                          return Wrap(
                            spacing: 10, runSpacing: 10,
                            children: [
                              for (final cat in duaCategories.skip(dailyDuaCategories.length))
                                SizedBox(
                                  width: w,
                                  child: Pressable(
                                    onTap: () => open(cat),
                                    child: Container(
                                      constraints: const BoxConstraints(minHeight: 58), padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(18)),
                                      child: Row(children: [Icon(duaCategoryIcon(cat), size: 22, color: c.progress), const SizedBox(width: 10), Expanded(child: Text(duaCategoryName(l, cat), style: context.t.bodyMedium!.copyWith(color: c.ink, fontWeight: FontWeight.w600)))]),
                                    ),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                      SectionTitle(l.adFavourites),
                      if (fav.isEmpty)
                        Text(l.adFavEmptyBody, style: context.t.bodyMedium)
                      else
                        RowGroup(children: [RowItem(leading: Icon(Icons.favorite_rounded, color: c.progress), title: l.adFavourites, trailing: Text('${fav.length}', style: context.t.bodyMedium), chevron: true, onTap: () => open('favourites'))]),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

/// The words, their meaning and where they come from.
class DuaView extends ConsumerWidget {
  const DuaView(this.dua, {super.key, this.large = false});
  final Dua dua;
  final bool large;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, c = context.c, ar = context.isArabic;
    final q = ref.watch(quranProvider);
    final fav = ref.watch(duaFavouritesProvider.select((f) => f.contains(dua.id)));
    final size = large ? 26.0 : 23.0;
    final translation = ref.watch(translationProvider).value;
    final refs = dua.ayahs(q);
    // one block for each surah, exactly as in the mushaf
    final groups = <int, List<int>>{};
    for (final r in refs) {
      (groups[r.surah] ??= []).add(r.ayah);
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!large) Padding(padding: const EdgeInsets.only(bottom: 4), child: Text(dua.occasion(ar), style: context.t.titleMedium)),
        if (dua.ar != null) Text(dua.ar!, textDirection: TextDirection.rtl, textAlign: large ? TextAlign.center : TextAlign.start, style: duaStyle(context, size)),
        for (final g in groups.entries) ...[
          if (groups.length > 1 || g.value.length > 1) Padding(padding: const EdgeInsets.only(top: 8), child: Text(q.surah(g.key).name(ar), textAlign: TextAlign.center, style: context.t.labelLarge!.copyWith(color: c.inkSoft))),
          if (g.value.first == 1 && g.key != 1 && g.key != 9) Text(q.basmala, textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: verseStyle(context, size * .9)),
          Text.rich(
            TextSpan(children: [for (final a in g.value) ...[TextSpan(text: duaVerse(q.text((surah: g.key, ayah: a)), dua.from)), const TextSpan(text: '\u2060'), ayahSign(context, a, size), const TextSpan(text: ' ')]]),
            textAlign: TextAlign.center, textDirection: TextDirection.rtl, style: verseStyle(context, size),
          ),
        ],
        const SizedBox(height: 8),
        if (dua.translit != null && !ar) Padding(padding: const EdgeInsets.only(bottom: 8), child: Text(dua.translit!, textAlign: large ? TextAlign.center : null, style: context.t.bodyMedium!.copyWith(fontStyle: FontStyle.italic))),
        if (!ar && dua.en != null) Text(dua.en!, textAlign: large ? TextAlign.center : null, style: context.t.bodyLarge),
        if (!ar && dua.from == null && translation != null)
          for (final r in refs) Text('${r.ayah}. ${translation[r.surah - 1][r.ayah - 1]}', textDirection: TextDirection.ltr, style: context.t.bodyMedium),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              child: Text(
                [if (refs.isNotEmpty) [for (final (s, a) in dua.quran) a == 0 ? q.surah(s).name(ar) : '${q.surah(s).name(ar)} $a'].join(ar ? '، ' : ', '), dua.reference(ar)].join('  ·  '),
                style: context.t.bodySmall,
              ),
            ),
            IconTap(fav ? Icons.favorite_rounded : Icons.favorite_border_rounded, label: fav ? l.adDropFav : l.adSaveFav, selected: fav, color: fav ? c.progress : c.inkSoft, onTap: () {
              Feel.light();
              ref.read(duaFavouritesProvider.notifier).toggle(dua.id);
            }),
          ],
        ),
      ],
    );
  }
}

/// The whole ayah, or from the word where the duaa begins, cut by position.
String duaVerse(String text, String? from) {
  if (from == null) return text;
  final key = DuaLibrary.foldArabic(from.split(' ').first), words = text.split(' ');
  final i = words.indexWhere((w) => DuaLibrary.foldArabic(w) == key);
  return i < 0 ? text : words.sublist(i).join(' ');
}

/// One duaa at a time. The large button counts, and the list keeps its place
/// for the day.
class AdhkarListScreen extends ConsumerStatefulWidget {
  const AdhkarListScreen({super.key, required this.category});
  final String category;
  @override
  ConsumerState<AdhkarListScreen> createState() => _AdhkarListState();
}

class _AdhkarListState extends ConsumerState<AdhkarListScreen> {
  PageController? _pages;
  var _i = 0;

  @override
  void dispose() {
    _pages?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.c, cat = widget.category;
    final lib = ref.watch(duasProvider).value;
    final title = duaCategoryName(l, cat);
    if (lib == null) return Scaffold(appBar: BayanAppBar(title: title));
    final fav = ref.watch(duaFavouritesProvider);
    final items = cat == 'favourites' ? [for (final d in lib.items) if (fav.contains(d.id)) d] : lib.of(cat);
    if (items.isEmpty) {
      return Scaffold(appBar: BayanAppBar(title: title), body: Center(child: EmptyState(art: Icon(Icons.favorite_border_rounded, size: 52, color: c.progress), title: l.adFavEmpty, body: l.adFavEmptyBody)));
    }
    // moments of need are read, not worked through
    if (!dailyDuaCategories.contains(cat)) {
      return Scaffold(
        appBar: BayanAppBar(title: title),
        body: ListView.separated(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 36), itemCount: items.length,
          separatorBuilder: (_, _) => Padding(padding: const EdgeInsets.symmetric(vertical: 16), child: Container(height: 1, color: c.line)),
          itemBuilder: (_, i) => DuaView(items[i], key: ValueKey(items[i].id)),
        ),
      );
    }
    final counts = ref.watch(adhkarTodayProvider);
    int left(Dua d) => (d.repeat - (counts['$cat/${d.id}'] ?? 0)).clamp(0, d.repeat);
    final finished = items.every((d) => left(d) == 0);
    if (_pages == null) {
      final first = items.indexWhere((d) => left(d) > 0);
      _i = finished ? items.length : first;
      _pages = PageController(initialPage: _i);
    }
    void go(int i) => context.reduceMotion ? _pages!.jumpToPage(i) : _pages!.animateToPage(i, duration: Motion.slow, curve: Motion.curve);
    void count(Dua d) {
      final n = left(d);
      if (n == 0) return go(_i + 1);
      ref.read(adhkarTodayProvider.notifier).put('$cat/${d.id}', d.repeat - n + 1);
      if (n > 1) {
        Feel.light();
        return;
      }
      if (items.every((x) => x.id == d.id || left(x) == 0)) {
        Feel.play(Sfx.stage);
        Feel.heavy();
      } else {
        Feel.medium();
      }
      Future<void>.delayed(const Duration(milliseconds: 380), () {
        if (mounted) go(items.indexOf(d) + 1);
      });
    }

    final end = _i >= items.length;
    final d = end ? null : items[_i];
    return Scaffold(
      appBar: BayanAppBar(title: title),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Row(
              children: [
                Expanded(child: ProgressBar(items.where((d) => left(d) == 0).length / items.length)),
                const SizedBox(width: 12),
                Text(end ? '${items.length} / ${items.length}' : '${_i + 1} / ${items.length}', textDirection: TextDirection.ltr, style: context.t.labelLarge),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pages, itemCount: items.length + 1, onPageChanged: (i) => setState(() => _i = i),
              itemBuilder: (context, i) => i == items.length
                  ? Center(child: SingleChildScrollView(child: EmptyState(art: Ring(1, size: 84, stroke: 7, child: Icon(Icons.check_rounded, size: 40, color: c.progress)), title: l.adDoneAll, body: l.adDoneAllBody)))
                  : LayoutBuilder(
                      builder: (context, box) => SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                        child: ConstrainedBox(constraints: BoxConstraints(minHeight: box.maxHeight - 24), child: Center(child: DuaView(items[i], large: true))),
                      ),
                    ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 14),
              child: d == null
                  ? Column(
                      children: [
                        BayanButton(l.done, onTap: () => context.canPop() ? context.pop() : context.go('/home')),
                        BayanButton(l.adAgain, kind: ButtonKind.text, onTap: () {
                          ref.read(adhkarTodayProvider.notifier).clear(cat);
                          go(0);
                        }),
                      ],
                    )
                  : _CountButton(left: left(d), total: d.repeat, onTap: () => count(d)),
            ),
          ),
        ],
      ),
    );
  }
}

class _CountButton extends StatelessWidget {
  const _CountButton({required this.left, required this.total, required this.onTap});
  final int left, total;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final c = context.c, l = context.l;
    final done = left == 0;
    return Pressable(
      onTap: onTap, sound: false, label: done ? l.next : (total == 1 ? l.adRead : context.d('${l.adTapCount}, ${l.adLeft(left)}')),
      child: Container(
        height: 84, clipBehavior: Clip.antiAlias, decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(28)),
        child: Stack(
          children: [
            Positioned.fill(
              child: TweenAnimationBuilder(
                tween: Tween(end: 1 - left / total), duration: context.motion(Motion.base), curve: Motion.curve,
                builder: (context, v, _) => Align(alignment: AlignmentDirectional.centerStart, child: FractionallySizedBox(widthFactor: v, heightFactor: 1, child: ColoredBox(color: c.progressSoft))),
              ),
            ),
            Center(
              child: AnimatedSwitcher(
                duration: context.motion(Motion.quick),
                transitionBuilder: (w, a) => ScaleTransition(scale: Tween(begin: .8, end: 1.0).animate(a), child: FadeTransition(opacity: a, child: w)),
                child: done
                    ? Icon(Icons.check_rounded, key: const ValueKey('done'), size: 38, color: c.progress)
                    : total == 1
                    ? Text(l.adRead, key: const ValueKey('one'), style: context.t.titleLarge)
                    : FittedBox(
                        key: ValueKey(left),
                        child: Column(children: [Text('$left', style: context.t.displayMedium!.copyWith(fontSize: 36, height: 1.05)), Text(l.adTapCount, style: context.t.labelLarge!.copyWith(color: c.inkSoft))]),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
