import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/course.dart';
import '../../data/progress.dart';
import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../domain/course.dart';
import '../../l10n/app_localizations.dart';
import 'path.dart';

/// Rows of the whole path: juz' banners, surahs, and the review stop.
sealed class _Row {}

class _Banner extends _Row {
  _Banner(this.juz);
  final int juz;
}

class _SurahRow extends _Row {
  _SurahRow(this.surah, this.k);
  final int surah, k;
}

class _ReviewRow extends _Row {
  _ReviewRow(this.k, this.count);
  final int k, count;
}

const _bannerExtent = 64.0;

class LearnScreen extends ConsumerStatefulWidget {
  const LearnScreen({super.key});
  @override
  ConsumerState<LearnScreen> createState() => _LearnState();
}

class _LearnState extends ConsumerState<LearnScreen> {
  ScrollController? _scroll;

  List<_Row> _rows(Quran q, int active, int due) {
    final out = <_Row>[];
    var juz = 0, k = 0;
    for (final s in courseOrder) {
      final j = q.juzOf((surah: s, ayah: 1));
      if (j != juz && s != 1) {
        out.add(_Banner(j));
        juz = j;
      }
      out.add(_SurahRow(s, k++));
      if (s == active && due > 0) out.add(_ReviewRow(k++, due));
    }
    return out;
  }

  double _offsetOf(List<_Row> rows, int surah) {
    var o = 0.0;
    for (final r in rows) {
      if (r is _SurahRow && r.surah == surah) break;
      o += r is _Banner ? _bannerExtent : nodeExtent;
    }
    return o;
  }

  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ar = context.isArabic;
    final q = ref.watch(quranProvider);
    final learned = ref.watch(learnedCountsProvider);
    final mastered = ref.watch(masteredCountsProvider);
    final known = <int, int>{};
    for (final r in ref.watch(progressProvider.select((p) => p.understood)).keys) {
      known[r.surah] = (known[r.surah] ?? 0) + 1;
    }
    final due = ref.watch(dueProvider).length;
    final next = firstUnfinished(q.counts, ref.watch(progressProvider).isLearned);
    final active = next?.surah ?? 2;
    final rows = _rows(q, active, due);
    final view = MediaQuery.sizeOf(context).height;
    _scroll ??= ScrollController(initialScrollOffset: (_offsetOf(rows, active) - view * .28).clamp(0, double.infinity));

    Widget row(_Row r) {
      switch (r) {
        case _Banner(:final juz):
          return Center(child: Text(context.d(juz == 30 ? l.juzAmma : l.juzN(juz)), style: context.t.titleMedium!.copyWith(color: context.c.inkSoft)));
        case _ReviewRow(:final k, :final count):
          return PathRow(index: k, isFirst: false, isLast: false, grown: true, grownNext: false, node: PathNode(look: NodeLook.review, mark: '', title: context.d(l.reviewNode(count)), subtitle: l.homeReviewBody, onTap: () => context.push('/review')));
        case _SurahRow(:final surah, :final k):
          final s = q.surah(surah);
          final st = surahStatus(surah, q.counts, (x) => learned[x - 1]);
          final n = learned[surah - 1];
          final look = switch (st) {
            SurahStatus.done => mastered[surah - 1] >= s.count ? NodeLook.mastered : NodeLook.done,
            _ when surah == active => NodeLook.active,
            SurahStatus.active => NodeLook.partial,
            SurahStatus.available => NodeLook.ready,
            SurahStatus.locked => NodeLook.later,
          };
          return PathRow(
            index: k, isFirst: k == 0, isLast: surah == 2, grown: st == SurahStatus.done || surah == active || st == SurahStatus.active, grownNext: st == SurahStatus.done || (surah == active && due > 0),
            node: PathNode(
              understood: (known[surah] ?? 0) == s.count,
              look: look, mark: context.d(surah), title: s.name(ar), subtitle: surah != active && n == 0 && known.containsKey(surah) ? context.d(l.understoodOf(known[surah]!, s.count)) : surah == active ? context.d([l.ayahN(next!.ayah), l.learnedOf(n, s.count)].join(' · ')) : context.d(n > 0 && n < s.count ? l.learnedOf(n, s.count) : (ar ? l.ayahCount(s.count) : '${s.en} · ${l.ayahCount(s.count)}')),
              progress: n / s.count, heroTag: 'surah-$surah',
              semantics: context.d('${s.name(ar)}. ${statusLabel(l, look)}. ${l.learnedOf(n, s.count)}${known.containsKey(surah) ? '. ${l.understoodOf(known[surah]!, s.count)}' : ''}'),
              onTap: () => context.push('/surah/$surah'),
            ),
          );
      }
    }

    return Scaffold(
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 10, 10),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Semantics(header: true, child: Text(l.learnTitle, style: context.t.titleLarge)),
                        Text(context.d([l.learnedOf(learned.fold(0, (a, b) => a + b), 6236), if (known.isNotEmpty) l.understoodCount(known.values.fold(0, (a, b) => a + b))].join(' · ')), style: context.t.bodySmall),
                      ],
                    ),
                  ),
                  IconTap(Icons.search_rounded, label: l.chooseSurah, onTap: () => _choose(context, rows)),
                ],
              ),
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.only(bottom: 40, top: 6),
              itemCount: rows.length,
              itemExtentBuilder: (i, _) => i >= rows.length ? null : (rows[i] is _Banner ? _bannerExtent : nodeExtent),
              itemBuilder: (_, i) => row(rows[i]),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _choose(BuildContext context, List<_Row> rows) async {
    final s = await showBayanSheet<int>(context, title: context.l.chooseSurah, builder: (_) => const SurahPicker());
    if (s == null || !context.mounted) return;
    _scroll!.jumpTo((_offsetOf(rows, s) - 160).clamp(0, _scroll!.position.maxScrollExtent));
    await context.push('/surah/$s');
  }
}

String statusLabel(AppLocalizations l, NodeLook s) => switch (s) {
  NodeLook.mastered => l.statusMastered,
  NodeLook.done => l.statusDone,
  NodeLook.active || NodeLook.partial => l.statusActive,
  NodeLook.ready => l.statusReady,
  _ => l.statusLater,
};

/// Arabic letters without marks, for searching.
String foldArabic(String s) => s
    .replaceAll(RegExp('[\u064B-\u065F\u0670\u0640\u06D6-\u06ED]'), '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه');

/// Searchable list of all surahs. Pops with the chosen number.
class SurahPicker extends ConsumerStatefulWidget {
  const SurahPicker({super.key, this.courseFirst = true, this.onPick});
  final ValueChanged<int>? onPick;
  final bool courseFirst;
  @override
  ConsumerState<SurahPicker> createState() => _SurahPickerState();
}

class _SurahPickerState extends ConsumerState<SurahPicker> {
  var _q = '';
  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final ar = context.isArabic;
    final q = ref.watch(quranProvider);
    final learned = ref.watch(learnedCountsProvider);
    final mastered = ref.watch(masteredCountsProvider);
    String norm(String s) => s.toLowerCase().replaceAll(RegExp("[^a-z0-9]"), '');
    final f = _q.trim();
    final list = [
      for (final n in widget.courseFirst ? courseOrder : List.generate(114, (i) => i + 1))
        if (f.isEmpty || '$n' == f || (norm(f).isNotEmpty && (norm(q.surah(n).tr).contains(norm(f)) || norm(q.surah(n).en).contains(norm(f)))) || (foldArabic(f).isNotEmpty && foldArabic(q.surah(n).ar).contains(foldArabic(f)))) n,
    ];
    return Column(
      children: [
        TextField(onChanged: (v) => setState(() => _q = v), decoration: InputDecoration(hintText: l.searchSurah, prefixIcon: const Icon(Icons.search_rounded))),
        const SizedBox(height: 12),
        for (final n in list)
          Pressable(
            onTap: () => widget.onPick != null ? widget.onPick!(n) : Navigator.pop(context, n), scale: .99,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 10),
              child: Row(
                children: [
                  SizedBox(width: 44, child: Text(context.d(n), style: context.t.titleMedium!.copyWith(color: context.c.inkSoft))),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(q.surah(n).name(ar), style: context.t.bodyLarge!.copyWith(fontWeight: FontWeight.w600)),
                        Text(context.d(ar ? l.ayahCount(q.counts[n - 1]) : '${q.surah(n).en} · ${l.ayahCount(q.counts[n - 1])}'), style: context.t.bodySmall),
                      ],
                    ),
                  ),
                  if (widget.courseFirst && learned[n - 1] > 0) Padding(padding: const EdgeInsetsDirectional.only(end: 10), child: Text(learned[n - 1] < q.counts[n - 1] ? l.statusActive : (mastered[n - 1] >= q.counts[n - 1] ? l.statusMastered : l.statusDone), style: context.t.bodySmall!.copyWith(color: context.c.progress))),
                  if (learned[n - 1] > 0) Ring(learned[n - 1] / q.counts[n - 1], size: 28, stroke: 4),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
