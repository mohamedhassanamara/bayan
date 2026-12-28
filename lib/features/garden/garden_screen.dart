import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/course.dart';
import '../../data/prayer.dart';
import '../../data/progress.dart';
import '../../data/quran.dart';
import '../../design/sky.dart';
import '../../design/tokens.dart';
import '../../design/tree.dart';
import '../../design/widgets.dart';
import '../../domain/course.dart';
import '../../domain/orchard.dart';
import '../../services/feedback.dart';
import 'olive_sheet.dart';

/// The tree of one surah with everything it needs from progress.
class SurahTree extends ConsumerStatefulWidget {
  const SurahTree(this.surah, {super.key, this.night = 0, this.simple = false, this.sway = true, this.onOlive, this.bloomNew = false});
  final int surah;
  final double night;
  final bool simple, sway, bloomNew;
  final void Function(OliveSlot slot)? onOlive;
  @override
  ConsumerState<SurahTree> createState() => _SurahTreeState();
}

class _SurahTreeState extends ConsumerState<SurahTree> {
  Set<int>? _blooming;
  @override
  Widget build(BuildContext context) {
    final s = ref.watch(quranProvider).surah(widget.surah);
    final slots = slotsFor(s.n, s.count, s.units);
    ref.watch(progressProvider.select((p) => (p.ayahs, p.understood)));
    final p = ref.read(progressProvider);
    final states = [
      for (final x in slots) p.slot(s.n, x),
    ];
    if (widget.bloomNew && _blooming == null) {
      // olives that opened or turned golden since the last visit bloom once,
      // then are remembered (a golden one as `id*`)
      final seen = ref.read(progressProvider).bloomed;
      _blooming = {for (var i = 0; i < slots.length; i++) if ((states[i].learned > 0 && !seen.contains(slots[i].id)) || (states[i].golden && !seen.contains('${slots[i].id}*'))) i};
      final ids = [for (final i in _blooming!) ...[slots[i].id, if (states[i].golden) '${slots[i].id}*']];
      final store = ref.read(progressProvider.notifier);
      if (ids.isNotEmpty) {
        Future.microtask(() => store.markBloomed(ids));
        Future.delayed(const Duration(milliseconds: 400), () => mounted ? Feel.play(Sfx.bloom) : null);
      }
    }
    return TreeView(
      surah: s.n, slots: slots, states: states, night: widget.night, simple: widget.simple, sway: widget.sway, blooming: _blooming ?? const {},
      onOlive: widget.onOlive == null ? null : (i) => widget.onOlive!(slots[i]),
    );
  }
}

class GardenScreen extends ConsumerWidget {
  const GardenScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final q = ref.watch(quranProvider);
    final learned = ref.watch(learnedCountsProvider);
    final mastered = ref.watch(masteredCountsProvider);
    final known = ref.watch(progressProvider.select((p) => p.understood)).keys.map((r) => r.surah).toSet();
    final started = learned.where((x) => x > 0).length;
    // the tree being tended: where the last work happened, else the next lesson
    final next = ref.watch(nextStepProvider.select((n) => n.ref?.surah)) ?? 1;
    final focus = learned[next - 1] > 0 || started == 0 ? next : courseOrder.lastWhere((s) => learned[s - 1] > 0);
    final sky = ref.watch(prayerProvider.select((p) => p.sky));
    final colors = SkyColors.at(sky.phase);
    final light = colors.ink.computeLuminance() > .5;
    final name = q.surah(focus).name(context.isArabic);
    final h = MediaQuery.sizeOf(context).height;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: light ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: SizedBox(
                height: (h * .58).clamp(320, 560),
                child: SkyView(
                  moment: sky, moonAge: ref.watch(hijriProvider).hDay, horizon: .82, textSide: true,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Positioned(
                        left: 20, right: 20, bottom: 6, top: MediaQuery.paddingOf(context).top + 86,
                        child: Pressable(
                          label: '$name. ${l.masteredOf(mastered[focus - 1], q.surah(focus).count)}', onTap: () => context.push('/garden/$focus'), scale: .985,
                          child: Hero(tag: 'tree-$focus', child: SurahTree(focus, night: light ? 1 : 0)),
                        ),
                      ),
                      PositionedDirectional(
                        start: 20, end: 90, top: MediaQuery.paddingOf(context).top + 14,
                        child: IgnorePointer(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(started == 0 ? l.gardenEmptyTitle : name, style: context.t.displayMedium!.copyWith(color: colors.ink)),
                              Text(started == 0 ? l.gardenEmptyBody : l.learnedOf(learned[focus - 1], q.surah(focus).count), style: context.t.titleMedium!.copyWith(color: colors.ink, fontWeight: FontWeight.w600)),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
              sliver: SliverToBoxAdapter(
                child: SectionTitle(l.orchardTitle, trailing: Text(l.orchardCount(started), style: context.t.bodySmall)),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 28),
              sliver: SliverGrid.builder(
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 124, mainAxisExtent: 128 + MediaQuery.textScalerOf(context).scale(38), crossAxisSpacing: 6, mainAxisSpacing: 6),
                itemCount: 114,
                itemBuilder: (_, i) {
                  final s = courseOrder[i];
                  final x = q.surah(s);
                  final has = learned[s - 1] > 0 || known.contains(s);
                  return Pressable(
                    label: '${x.name(context.isArabic)}. ${l.learnedOf(learned[s - 1], x.count)}', onTap: () => context.push('/garden/$s'),
                    child: Column(
                      children: [
                        Expanded(child: AnimatedOpacity(duration: context.motion(Motion.base), opacity: has ? 1 : .32, child: SurahTree(s, simple: true, sway: false, night: context.isDark ? .6 : 0))),
                        const SizedBox(height: 2),
                        Text(x.name(context.isArabic), maxLines: 1, overflow: TextOverflow.ellipsis, style: context.t.bodySmall!.copyWith(color: has ? context.c.ink : null, fontWeight: FontWeight.w600)),
                        Text(context.d('${learned[s - 1]}/${x.count}'), style: context.t.bodySmall!.copyWith(fontSize: 12)),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// One tree, full screen. Tap an olive for its ayah.
class TreeScreen extends ConsumerWidget {
  const TreeScreen({super.key, required this.surah});
  final int surah;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final s = ref.watch(quranProvider).surah(surah);
    final learned = ref.watch(learnedCountsProvider)[surah - 1], mastered = ref.watch(masteredCountsProvider)[surah - 1];
    final slots = slotsFor(s.n, s.count, s.units);
    return Scaffold(
      appBar: BayanAppBar(title: s.name(context.isArabic)),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
              child: Hero(tag: 'tree-$surah', child: SurahTree(surah, bloomNew: true, night: context.isDark ? .6 : 0, onOlive: (x) => showOliveSheet(context, surah, x))),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      for (final (n, t, c) in [(ref.watch(progressProvider.select((p) => p.understoodIn(surah))), l.understoodLabel, context.c.ink), (learned, l.oliveLearned, context.c.progress), (mastered, l.oliveMastered, context.c.goldInk)])
                        Flexible(child: Column(children: [Text.rich(TextSpan(children: [TextSpan(text: '$n', style: TextStyle(color: c)), TextSpan(text: ' / ${s.count}', style: context.t.bodyLarge!.copyWith(color: context.c.inkSoft))]), textDirection: TextDirection.ltr, style: context.t.titleLarge), Text(t, textAlign: TextAlign.center, style: context.t.bodySmall)])),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Pressable(onTap: () => _list(context, slots), child: Padding(padding: const EdgeInsets.symmetric(vertical: 14), child: Text(l.treeHint, textAlign: TextAlign.center, style: context.t.bodySmall))),
                  BayanButton(l.growTree, onTap: () => context.push('/surah/$surah')),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// The same olives as a list, for anyone who cannot tap small targets.
  void _list(BuildContext context, List<OliveSlot> slots) => showBayanSheet<void>(
    context,
    builder: (sheet) => Consumer(
      builder: (_, ref, _) {
        final p = ref.watch(progressProvider);
        return RowGroup(
          children: [
            for (final x in slots)
              RowItem(
                title: x.isGroup ? context.l.ayahRange(x.from, x.to) : context.l.ayahN(x.from), subtitle: oliveLabel(context, p.slot(surah, x)), chevron: true,
                onTap: () {
                  Navigator.pop(sheet);
                  showOliveSheet(context, surah, x);
                },
              ),
          ],
        );
      },
    ),
  );
}

String oliveLabel(BuildContext context, SlotState s) => s.golden
    ? context.l.oliveMastered
    : (s.learned == 0 ? (s.understood > 0 ? context.l.understoodLabel : context.l.oliveEmpty) : (s.total == 1 ? context.l.oliveLearned : context.l.learnedOf(s.learned, s.total)));

