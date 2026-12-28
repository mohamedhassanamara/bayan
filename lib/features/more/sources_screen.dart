import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/published.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../understand/source_text.dart';

/// Every work in the app: who made it, which version, its licence and what we changed.
class SourcesScreen extends ConsumerWidget {
  const SourcesScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, ar = context.isArabic;
    final published = ref.watch(sourcesProvider).value, others = ref.watch(creditsProvider).value ?? const <SourceInfo>[];
    Widget group(Iterable<SourceInfo> list) => RowGroup(
      children: [
        for (final s in list)
          RowItem(
            title: s.work(ar), chevron: true, onTap: () => showCredit(context, s),
            subtitle: context.d([s.publisher(ar), if (s.version case final v?) '${l.creditVersion}\u00A0\u2068$v\u2069', if (s.licence.startsWith('CC')) '\u2068${s.licence.replaceAll(' ', '\u00A0')}\u2069', if (s.lang == 'ar' && !ar) l.arabicOnly].join(' · ')),
          ),
      ],
    );
    return Scaffold(
      appBar: BayanAppBar(title: l.aboutSources),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        children: [
          Text(l.sourcesIntro, style: context.t.bodyLarge),
          SectionTitle(l.sourcesPublished),
          if (published != null) group(published.all.values),
          const SizedBox(height: 12),
          Text(l.sourcesNotEndorsed, style: context.t.bodySmall),
          SectionTitle(l.sourcesOther),
          if (others.isNotEmpty) group(others),
        ],
      ),
    );
  }
}
