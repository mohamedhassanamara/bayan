import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/progress.dart';
import '../../data/clock.dart';
import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/tree.dart';
import '../../design/widgets.dart';
import '../../domain/course.dart';
import '../../domain/orchard.dart';
import '../../domain/units.dart';
import 'learn_screen.dart' show statusLabel;
import 'path.dart';

/// A short surah opens straight on its ayahs. A long one first shows its parts.
class SurahScreen extends ConsumerWidget {
  const SurahScreen({super.key, required this.surah, this.unit});
  final int surah;
  final String? unit;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = ref.watch(quranProvider).surah(surah);
    if (s.isShort) return _AyahPath(s: s, unit: s.units.first);
    final u = s.units.where((u) => u.id == unit).firstOrNull;
    return u == null ? _Parts(s: s) : _AyahPath(s: s, unit: u);
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.s, required this.line});
  final Surah s;
  final String line;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final p = ref.watch(progressProvider);
    final slots = slotsFor(s.n, s.count, s.units);
    final ar = context.isArabic;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(s.name(ar), style: context.t.displayMedium),
                if (!ar) Text(s.en, style: context.t.bodyLarge!.copyWith(color: context.c.inkSoft)),
                const SizedBox(height: 6),
                Text(context.d('${s.meccan ? context.l.meccan : context.l.medinan} · ${context.l.ayahCount(s.count)}'), style: context.t.bodySmall),
                Text(context.d(line), style: context.t.bodySmall),
                if (p.understoodIn(s.n) case final n when n > 0) Text(context.d(context.l.understoodOf(n, s.count)), style: context.t.bodySmall!.copyWith(color: context.c.progress)),
              ],
            ),
          ),
          Pressable(
            label: context.l.navGarden, onTap: () => context.push('/garden/${s.n}'),
            child: SizedBox(
              width: 116, height: 124,
              child: Hero(tag: 'tree-${s.n}', child: TreeView(surah: s.n, slots: slots, night: context.isDark ? .6 : 0, states: [for (final x in slots) p.slot(s.n, x)])),
            ),
          ),
        ],
      ),
    );
  }
}

class _About extends StatelessWidget {
  const _About(this.s);
  final Surah s;
  @override
  Widget build(BuildContext context) => RowGroup(children: [RowItem(title: context.l.introTitle(s.name(context.isArabic)), leading: Icon(Icons.info_outline_rounded, color: context.c.progress), chevron: true, onTap: () => context.push('/intro/${s.n}'))]);
}

/// Every Rub' part of a long surah on one surface.
class _Parts extends ConsumerWidget {
  const _Parts({required this.s});
  final Surah s;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final p = ref.watch(progressProvider);
    final today = ref.watch(todayProvider);
    final learned = p.learnedIn(s.n);
    var foundNext = false;
    return Scaffold(
      appBar: BayanAppBar(actions: [_KnowButton(s: s)]),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 32),
        children: [
          _Header(s: s, line: l.learnedOf(learned, s.count)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _About(s),
                SectionTitle(l.partsTitle),
                RowGroup(
                  children: [
                    for (var i = 0; i < s.units.length; i++)
                      () {
                        final u = s.units[i];
                        final n = p.learnedIn(s.n, u.from, u.to);
                        final m = [for (var a = u.from; a <= u.to; a++) if (p.isMastered(s.n, a)) a].length;
                        final due = [for (final r in p.due(today)) if (r.surah == s.n && u.contains(r.ayah)) r].length;
                        final isNext = !foundNext && n < u.length;
                        if (isNext) foundNext = true;
                        final look = m == u.length ? NodeLook.mastered : (n == u.length ? NodeLook.done : (isNext ? NodeLook.active : (n > 0 ? NodeLook.partial : NodeLook.later)));
                        return RowItem(
                          leading: OliveNode(look: look, mark: context.d(i + 1), size: 40, progress: n / u.length),
                          title: context.d(l.ayahRange(u.from, u.to)),
                          subtitle: context.d([statusLabel(l, n > 0 && n < u.length ? NodeLook.partial : (n == 0 && isNext ? NodeLook.ready : look)), l.learnedOf(n, u.length), if (due > 0) l.reviewNode(due)].join(' · ')),
                          chevron: true,
                          onTap: () {
                            ref.read(progressProvider.notifier).setKv('lastUnit', {'s': s.n, 'u': u.id});
                            context.push('/surah/${s.n}?unit=${u.id}');
                          },
                        );
                      }(),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _KnowButton extends StatelessWidget {
  const _KnowButton({required this.s, this.unit});
  final Surah s;
  final UnitDef? unit;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 8),
    child: Pill(context.l.iKnowThis, onTap: () => context.push('/known/${s.n}${unit == null ? '' : '?unit=${unit!.id}'}')),
  );
}

class _AyahPath extends ConsumerStatefulWidget {
  const _AyahPath({required this.s, required this.unit});
  final Surah s;
  final UnitDef unit;
  @override
  ConsumerState<_AyahPath> createState() => _AyahPathState();
}

class _AyahPathState extends ConsumerState<_AyahPath> {
  ScrollController? _scroll;
  @override
  void dispose() {
    _scroll?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final s = widget.s, u = widget.unit;
    final p = ref.watch(progressProvider);
    int? active;
    for (var a = u.from; a <= u.to; a++) {
      if (!p.isLearned(s.n, a)) {
        active = a;
        break;
      }
    }
    final learned = p.learnedIn(s.n, u.from, u.to);
    _scroll ??= ScrollController(initialScrollOffset: active == null || active - u.from < 4 ? 0 : (active - u.from - 1) * nodeExtent);
    final draft = active != null && p.drafts.containsKey((surah: s.n, ayah: active));
    return Scaffold(
      appBar: BayanAppBar(actions: [_KnowButton(s: s, unit: s.isShort ? null : u)]),
      body: CustomScrollView(
        controller: _scroll,
        slivers: [
          SliverToBoxAdapter(child: _Header(s: s, line: s.isShort ? l.learnedOf(learned, u.length) : '${l.ayahRange(u.from, u.to)} · ${l.learnedOf(learned, u.length)}')),
          if (u.from == 1) SliverToBoxAdapter(child: Padding(padding: const EdgeInsets.fromLTRB(20, 0, 20, 12), child: _About(s))),
          SliverFixedExtentList.builder(
            itemExtent: nodeExtent,
            itemCount: u.length,
            itemBuilder: (context, i) {
              final a = u.from + i;
              final rec = p.ayahs[(surah: s.n, ayah: a)];
              final look = rec == null ? (a == active ? NodeLook.active : NodeLook.later) : (rec.schedule.isMastered ? NodeLook.mastered : NodeLook.done);
              final sub = switch (look) {
                NodeLook.mastered => l.statusMastered,
                NodeLook.done => l.statusDone,
                NodeLook.active => draft ? l.homeResumeEyebrow : l.statusReady,
                _ => '',
              };
              return PathRow(
                index: i, isFirst: i == 0, isLast: i == u.length - 1, grown: rec != null || a == active, grownNext: rec != null,
                node: PathNode(
                  look: look, mark: context.d(a), title: context.d(l.ayahN(a)), subtitle: p.isUnderstood(s.n, a) ? [if (sub.isNotEmpty) sub, l.understoodLabel].join(' · ') : sub, understood: p.isUnderstood(s.n, a), heroTag: 'ayah-${s.n}-$a',
                  onTap: () => look == NodeLook.later && a != active ? _later(context, a) : context.push('/lesson/${s.n}/$a'),
                ),
              );
            },
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 12),
          child: active == null
              ? BayanButton(l.testMe, onTap: () => context.push('/known/${s.n}${s.isShort ? '' : '?unit=${u.id}'}'))
              : BayanButton(context.d(draft ? l.homeResumeAction : l.continueAyah(active)), onTap: () => context.push('/lesson/${s.n}/$active')),
        ),
      ),
    );
  }

  Future<void> _later(BuildContext context, int ayah) async {
    final l = context.l;
    final go = await showBayanSheet<String>(
      context,
      title: l.lockTitle,
      builder: (context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l.lockBody, style: context.t.bodyLarge),
          const SizedBox(height: 20),
          BayanButton(l.lockStart, onTap: () => Navigator.pop(context, 'start')),
          const SizedBox(height: 8),
          BayanButton(l.iKnowThis, kind: ButtonKind.soft, onTap: () => Navigator.pop(context, 'test')),
          BayanButton(l.notNow, kind: ButtonKind.text, onTap: () => Navigator.pop(context)),
        ],
      ),
    );
    if (!context.mounted || go == null) return;
    await context.push(go == 'start' ? '/lesson/${widget.s.n}/$ayah' : '/known/${widget.s.n}${widget.s.isShort ? '' : '?unit=${widget.unit.id}'}');
  }
}

/// Kept here so both the path and tests agree on what is next in the course.
int? nextSurahAfter(int surah) => courseIndex(surah) == 113 ? null : courseOrder[courseIndex(surah) + 1];
