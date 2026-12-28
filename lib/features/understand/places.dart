import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/published.dart';
import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/verse.dart';
import '../../design/widgets.dart';
import '../../domain/quran/text.dart';
import '../../domain/srs.dart';
import '../reader/ayah_sheet.dart';

void openPlaces(BuildContext context, String title, ({bool root, int id}) k) =>
    Navigator.of(context, rootNavigator: true).push(MaterialPageRoute<void>(builder: (_) => PlacesPage(title: title, group: k)));

/// Every ayah where a word or a root stands, with its words marked.
class PlacesPage extends ConsumerWidget {
  const PlacesPage({super.key, required this.title, required this.group});
  final String title;
  final ({bool root, int id}) group;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = ref.watch(quranProvider), l = context.l;
    final places = ref.watch(placesProvider(group)).value;
    final ayahs = <AyahRef, Set<int>>{};
    for (final p in places ?? const <Place>[]) {
      (ayahs[p.r] ??= {}).addAll([?p.word]);
    }
    final list = ayahs.entries.toList();
    return Scaffold(
      appBar: BayanAppBar(title: title),
      body: places == null
          ? const SizedBox()
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 40),
              itemCount: list.length + 1,
              separatorBuilder: (_, i) => i == 0 ? const SizedBox() : Divider(height: 1, color: context.c.line),
              itemBuilder: (_, i) {
                if (i == 0) return Padding(padding: const EdgeInsets.only(bottom: 10), child: Text(context.d(l.placesCount(places.length, list.length)), style: context.t.bodySmall));
                final r = list[i - 1].key, words = list[i - 1].value;
                return Pressable(
                  onTap: () => showAyahSheet(context, r),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [Text(context.d('${q.surah(r.surah).name(context.isArabic)} ${r.surah}:${r.ayah}'), style: context.t.bodySmall), _Around(q.text(r), words)],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

/// The verse in full when short, else the words around each match.
class _Around extends StatelessWidget {
  const _Around(this.text, this.words);
  final String text;
  final Set<int> words;
  @override
  Widget build(BuildContext context) {
    final w = splitWords(text);
    if (w.length <= 24 || words.isEmpty) return VerseText(text, size: 24, marks: words, align: TextAlign.start);
    final from = (words.reduce((a, b) => a < b ? a : b) - 6).clamp(0, w.length - 1), to = (words.reduce((a, b) => a > b ? a : b) + 6).clamp(0, w.length - 1);
    return VerseText(sliceWords(w, from, to)!, size: 24, marks: {for (final x in words) x - from}, align: TextAlign.start);
  }
}
