import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/quran.dart';
import '../../design/sky.dart';
import '../../design/tokens.dart';
import '../../design/tree.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/orchard.dart';
import '../../domain/prayer/times.dart';

/// Developer-only: every component in every state on one page.
class GalleryScreen extends ConsumerStatefulWidget {
  const GalleryScreen({super.key});
  @override
  ConsumerState<GalleryScreen> createState() => _GalleryState();
}

class _GalleryState extends ConsumerState<GalleryScreen> {
  var seg = 'a', on = true, value = .4, count = 120;
  @override
  Widget build(BuildContext context) {
    final q = ref.watch(quranProvider);
    final spans = ref.watch(spansProvider(112)).value;
    return Scaffold(
      appBar: const BayanAppBar(title: 'Gallery'),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          GridView.count(
            crossAxisCount: 3, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), mainAxisSpacing: 8, crossAxisSpacing: 8, childAspectRatio: .8,
            children: [
              for (final p in [0.0, 1.0, 2.0, 2.6, 3.4, 4.6, 5.0, 5.6, 6.5])
                ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: SkyView(
                    moment: SkyMoment(p, p >= 2 && p < 5 ? (p - 2) / 3 : null, p < 2 || p >= 5 ? (p < 2 ? .6 + p * .2 : (p - 5) * .25) : null),
                    moonAge: 10,
                    child: Padding(padding: const EdgeInsets.all(8), child: Text('$p', style: TextStyle(color: SkyColors.at(p).ink))),
                  ),
                ),
            ],
          ),
          const SectionTitle('Trees'),
          SizedBox(
            height: 190,
            child: Row(
              children: [
                for (final (s, m) in [(112, 0), (108, 2), (107, 7), (114, 6)])
                  Expanded(
                    child: Builder(builder: (_) {
                      final x = q.surah(s), slots = slotsFor(s, x.count, x.units);
                      return TreeView(surah: s, slots: slots, sway: false, states: [for (var i = 0; i < slots.length; i++) SlotState(i < m ? 1 : 0, s == 114 || i < m - 2 ? 1 : 0, 1)]);
                    }),
                  ),
              ],
            ),
          ),
          const SectionTitle('Verse'),
          VerseText(q.surah(112).text(1), ayah: 1, spans: spans?[0] ?? const [], underline: true, highlightWord: 2),
          VerseText(q.surah(2).text(2), size: 26, ayah: 2, highlightRange: (1, 3)),
          const SectionTitle('Buttons'),
          BayanButton('Continue', onTap: () => setState(() => count += 23), icon: Icons.play_arrow_rounded),
          const SizedBox(height: 10),
          BayanButton('Listen', kind: ButtonKind.soft, onTap: () {}),
          const SizedBox(height: 10),
          const BayanButton('Unavailable', onTap: null),
          const SizedBox(height: 16),
          Segmented(values: const {'a': 'Light', 'b': 'Dark', 'c': 'Auto'}, value: seg, onChanged: (v) => setState(() => seg = v)),
          const SizedBox(height: 16),
          Wrap(spacing: 8, runSpacing: 8, children: [
            Pill('12 days', icon: Icons.wb_sunny_rounded, color: context.c.goldInk, background: context.c.goldSoft),
            Pill('Ready', color: context.c.progress, background: context.c.progressSoft),
            Pill('Selected', selected: true, onTap: () {}),
            Pill('Choice', onTap: () {}),
          ]),
          const SizedBox(height: 16),
          Row(children: [Ring(value, child: CountUp(count, style: context.t.labelLarge)), const SizedBox(width: 20), Expanded(child: ProgressBar(value))]),
          const SizedBox(height: 16),
          RowGroup(children: [
            RowItem(title: 'Reciter', subtitle: 'Mahmoud Khalil Al-Husary', chevron: true, onTap: () {}),
            SwitchRow(title: 'Tajweed colours', value: on, onChanged: (v) => setState(() => on = v)),
          ]),
          const SizedBox(height: 40),
        ],
      ),
    );
  }
}
