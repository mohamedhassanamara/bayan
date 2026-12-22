import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/clock.dart';
import '../../data/progress.dart';
import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/tree.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/khatma.dart';
import '../../domain/orchard.dart';
import '../../domain/search.dart';
import '../../domain/srs.dart';

final khatmaProvider = Provider<Khatma?>((ref) => switch (ref.watch(progressProvider.select((p) => p.kv['khatma']))) { final Map<String, dynamic> k => Khatma.fromJson(k), _ => null });

class ReadTab extends ConsumerStatefulWidget {
  const ReadTab({super.key});
  @override
  ConsumerState<ReadTab> createState() => _ReadTabState();
}

class _ReadTabState extends ConsumerState<ReadTab> {
  var _tab = 0;

  @override
  Widget build(BuildContext context) {
    final l = context.l, c = context.c, ar = context.isArabic;
    final q = ref.watch(quranProvider);
    final last = ref.watch(progressProvider.select((p) => p.kv['lastRead'])) as Map<String, dynamic>?;
    final here = (surah: last?['s'] as int? ?? 1, ayah: last?['a'] as int? ?? 1);
    final k = ref.watch(khatmaProvider);
    final today = ref.watch(todayProvider);
    final s = q.surah(here.surah);
    void open(AyahRef r) => context.push('/reader/${r.surah}/${r.ayah}');
    final marks = ref.watch(progressProvider.select((p) => p.marks)).entries.toList()..sort((a, b) => b.value.updated.compareTo(a.value.updated));
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 0),
              sliver: SliverList.list(
                children: [
                  Pressable(
                    label: l.readSearch, onTap: () => context.push('/search'),
                    child: Container(
                      constraints: const BoxConstraints(minHeight: 50), padding: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(color: c.card, borderRadius: BorderRadius.circular(26)),
                      child: Row(children: [Icon(Icons.search_rounded, color: c.inkSoft), const SizedBox(width: 10), Expanded(child: Text(l.readSearch, style: context.t.bodyLarge!.copyWith(color: c.inkSoft)))]),
                    ),
                  ),
                  const SizedBox(height: 22),
                  Text(last == null ? l.readStartHere : l.readNow, style: context.t.bodySmall),
                  Text(s.name(ar), style: context.t.displayMedium),
                  Text('${l.ayahN(here.ayah)} · ${l.pageN(q.pageOf(here))}', style: context.t.bodyLarge!.copyWith(color: c.inkSoft)),
                  const SizedBox(height: 14),
                  BayanButton(last == null ? l.readStartHere : l.continueLabel, icon: Icons.auto_stories_rounded, onTap: () => open(here)),
                  const SizedBox(height: 14),
                  _KhatmaLine(k: k, today: today, open: (p) => open(q.pageStart(p))),
                  const SizedBox(height: 18),
                  Segmented(values: {0: l.tabSurahs, 1: l.tabJuz, 2: l.tabSaved}, value: _tab, onChanged: (v) => setState(() => _tab = v)),
                  const SizedBox(height: 8),
                ],
              ),
            ),
            if (_tab == 0)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList.separated(
                  itemCount: 114, separatorBuilder: (_, _) => Container(height: 1, color: c.line),
                  itemBuilder: (_, i) {
                    final x = q.surahs[i];
                    return _Line(
                      lead: '${x.n}', title: x.name(ar), sub: '${ar ? '' : '${x.en} · '}${l.ayahCount(x.count)}',
                      end: ar ? l.pageN(q.pageOf((surah: x.n, ayah: 1))) : x.ar, endArabic: !ar, onTap: () => open((surah: x.n, ayah: 1)),
                    );
                  },
                ),
              )
            else if (_tab == 1)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList.separated(
                  itemCount: 30, separatorBuilder: (_, _) => Container(height: 1, color: c.line),
                  itemBuilder: (_, i) {
                    final r = q.juzStart(i + 1);
                    return _Line(lead: '${i + 1}', title: i == 29 ? l.juzAmma : l.juzN(i + 1), sub: l.readingFrom(q.surah(r.surah).name(ar), r.ayah), end: l.pageN(q.pageOf(r)), onTap: () => open(r));
                  },
                ),
              )
            else if (marks.isEmpty)
              SliverToBoxAdapter(child: EmptyState(art: const TreeView(surah: 110, slots: [], states: <SlotState>[]), title: l.savedEmptyTitle, body: l.savedEmptyBody))
            else
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                sliver: SliverList.separated(
                  itemCount: marks.length, separatorBuilder: (_, _) => Container(height: 1, color: c.line),
                  itemBuilder: (_, i) => Pressable(
                    onTap: () => open(marks[i].key), scale: .99,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(children: [Icon(marks[i].value.bookmarked ? Icons.bookmark_rounded : Icons.edit_note_rounded, size: 18, color: c.gold), const SizedBox(width: 6), Text(l.readingFrom(q.surah(marks[i].key.surah).name(ar), marks[i].key.ayah), style: context.t.labelLarge)]),
                          Text(q.text(marks[i].key), maxLines: 1, overflow: TextOverflow.ellipsis, textDirection: TextDirection.rtl, style: verseStyle(context, 22, height: 1.9)),
                          if (marks[i].value.note.isNotEmpty) Text(marks[i].value.note, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.t.bodyLarge),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            const SliverToBoxAdapter(child: SizedBox(height: 30)),
          ],
        ),
      ),
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.lead, required this.title, required this.sub, required this.end, required this.onTap, this.endArabic = false});
  final String lead, title, sub, end;
  final bool endArabic;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap, scale: .99,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          SizedBox(width: 42, child: Text(lead, style: context.t.titleMedium!.copyWith(color: context.c.goldInk))),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: context.t.bodyLarge!.copyWith(fontWeight: FontWeight.w600)), Text(sub, style: context.t.bodySmall)])),
          const SizedBox(width: 8),
          Text(end, textScaler: MediaQuery.textScalerOf(context).clamp(maxScaleFactor: 1.2), style: endArabic ? context.t.titleMedium!.copyWith(fontFamily: 'IBM Plex Sans Arabic', color: context.c.inkSoft) : context.t.bodySmall),
        ],
      ),
    ),
  );
}

class _KhatmaLine extends ConsumerWidget {
  const _KhatmaLine({required this.k, required this.today, required this.open});
  final Khatma? k;
  final String today;
  final ValueChanged<int> open;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final plan = k;
    final portion = plan?.portion(today);
    return RowGroup(
      children: [
        RowItem(
          leading: Ring(plan == null ? 0 : (plan.next - 1) / quranPages, size: 44, stroke: 5, color: context.c.gold, child: Icon(Icons.flag_outlined, size: 18, color: context.c.goldInk)),
          title: plan == null ? l.khatmaStart : (plan.finished ? l.khatmaFinished : (plan.doneToday(today) ? l.khatmaTodayDone : l.khatmaToday(portion!.$1, portion.$2))),
          subtitle: plan == null ? l.khatmaBody : (plan.finished ? null : l.khatmaProgress(plan.next - 1)),
          trailing: plan == null ? null : IconTap(Icons.more_horiz_rounded, label: l.khatmaTitle, onTap: () => _edit(context, ref)),
          onTap: () => plan == null || plan.finished ? _start(context, ref) : open(plan.next.clamp(1, quranPages)),
        ),
      ],
    );
  }

  Future<void> _start(BuildContext context, WidgetRef ref) => showBayanSheet(
    context,
    title: context.l.khatmaTitle,
    builder: (context) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(context.l.khatmaBody, style: context.t.bodyLarge),
        const SizedBox(height: 14),
        RowGroup(
          children: [
            for (final d in const [30, 60, 90, 180, 365])
              RowItem(
                title: context.l.khatmaDays(d), subtitle: context.l.khatmaPerDay((quranPages / d).ceil()), chevron: true,
                onTap: () {
                  ref.read(progressProvider.notifier).setKv('khatma', Khatma(start: today, days: d, next: 1).toJson());
                  Navigator.pop(context);
                },
              ),
          ],
        ),
      ],
    ),
  );

  Future<void> _edit(BuildContext context, WidgetRef ref) async {
    final l = context.l;
    if (await confirmSheet(context, title: l.khatmaStop, body: l.khatmaStopBody, action: l.khatmaStop)) ref.read(progressProvider.notifier).setKv('khatma', null);
  }
}

final quranIndexProvider = Provider<QuranIndex>((ref) => QuranIndex([for (final s in ref.watch(quranProvider).surahs) ...s.ayahs]));

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key, this.initial = ''});
  final String initial;
  @override
  ConsumerState<SearchScreen> createState() => _SearchState();
}

class _SearchState extends ConsumerState<SearchScreen> {
  late final _text = TextEditingController(text: widget.initial);
  Timer? _wait;
  List<int>? _found;

  @override
  void initState() {
    super.initState();
    if (widget.initial.isNotEmpty) Future.microtask(() => _run(widget.initial));
  }

  @override
  void dispose() {
    _wait?.cancel();
    _text.dispose();
    super.dispose();
  }

  Future<void> _run(String v) async {
    final t = v.trim();
    final q = ref.read(quranProvider);
    if (parseReference(t) case (final s, final a) when q.isValid(s, a)) {
      setState(() => _found = [q.indexOf((surah: s, ayah: a))]);
      return;
    }
    if (t.length < 2) {
      setState(() => _found = null);
      return;
    }
    final List<int> out;
    if (hasArabic(t)) {
      out = ref.read(quranIndexProvider).arabic(t);
    } else {
      final en = await ref.read(translationProvider.future);
      final f = foldEnglish(t);
      var i = 0;
      out = [];
      for (final s in en) {
        for (final x in s) {
          if (foldEnglish(x).contains(f)) out.add(i);
          i++;
        }
      }
    }
    if (mounted) setState(() => _found = out);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final q = ref.watch(quranProvider);
    final en = ref.watch(translationProvider).value;
    final f = _found;
    return Scaffold(
      appBar: BayanAppBar(title: l.readSearch),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: TextField(
              controller: _text, autofocus: widget.initial.isEmpty, textInputAction: TextInputAction.search,
              decoration: InputDecoration(hintText: l.readSearchHint, prefixIcon: const Icon(Icons.search_rounded)),
              onChanged: (v) {
                _wait?.cancel();
                _wait = Timer(const Duration(milliseconds: 250), () => _run(v));
              },
            ),
          ),
          if (f != null) Padding(padding: const EdgeInsets.symmetric(horizontal: 20), child: Align(alignment: AlignmentDirectional.centerStart, child: Text(l.searchResults(f.length), style: context.t.bodySmall))),
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 6, 20, 30),
              keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
              itemCount: f?.length ?? 0, separatorBuilder: (_, _) => Container(height: 1, color: context.c.line),
              itemBuilder: (_, i) {
                final r = q.refAt(f![i]);
                return Pressable(
                  onTap: () => context.push('/reader/${r.surah}/${r.ayah}'), scale: .99,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('${q.surah(r.surah).name(context.isArabic)} ${r.surah}:${r.ayah}', style: context.t.labelLarge!.copyWith(color: context.c.goldInk)),
                        Text(q.text(r), textDirection: TextDirection.rtl, style: verseStyle(context, 22, height: 1.95)),
                        if (en != null) Text(en[r.surah - 1][r.ayah - 1], textDirection: TextDirection.ltr, maxLines: 3, overflow: TextOverflow.ellipsis, style: context.t.bodySmall),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
