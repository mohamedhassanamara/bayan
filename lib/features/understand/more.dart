import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/published.dart';
import '../../data/quran.dart';
import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../domain/report.dart';
import '../../domain/srs.dart';
import 'similar.dart';
import 'source_text.dart';
import 'tafsir_page.dart';

/// Similar ayahs, reason of revelation, benefits of the page, longer tafsirs.
class MoreView extends ConsumerWidget {
  const MoreView({super.key, required this.r});
  final AyahRef r;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l, q = ref.watch(quranProvider), page = q.pageOf(r);
    final similar = ref.watch(similarProvider(r.surah)).value?[r.ayah - 1] ?? const [];
    final reason = ref.watch(reasonsProvider).value?[r];
    final benefits = ref.watch(benefitsProvider).value?[page - 1] ?? const <SourceText>[];
    final first = q.page(page);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        RowGroup(
          children: [
            if (similar.isNotEmpty) RowItem(title: l.similarTitle, subtitle: context.d(l.similarCount(similar.length)), leading: Icon(Icons.compare_rounded, color: context.c.progress), chevron: true, onTap: () => openSimilar(context, r)),
            RowItem(title: l.introTitle(q.surah(r.surah).name(context.isArabic)), leading: Icon(Icons.info_outline_rounded, color: context.c.progress), chevron: true, onTap: () {
              final router = GoRouter.of(context);
              Navigator.of(context, rootNavigator: true).popUntil((x) => x.settings is Page || x.isFirst);
              router.push('/intro/${r.surah}');
            }),
          ],
        ),
        if (reason != null) ...[SectionTitle(l.reasonTitle), SourceTextView(reason, r: r, field: ReportField.meaning, title: l.reasonTitle)],
        if (benefits.isNotEmpty) ...[
          SectionTitle(context.d(l.benefitsTitle(page))),
          Text(context.d(l.benefitsNote('${first.first.surah}:${first.first.ayah}', '${first.last.surah}:${first.last.ayah}')), style: context.t.bodySmall),
          const SizedBox(height: 10),
          for (final (i, b) in benefits.indexed) SourceTextView(b, r: r, field: ReportField.benefits, part: 'benefit:${b.key.split('/').last}', collapse: false, credit: i == benefits.length - 1),
        ],
        SectionTitle(l.tafsirsTitle),
        TafsirList(r: r),
      ],
    );
  }
}
