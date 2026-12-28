import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../../services/content_pack.dart';

import '../../design/tokens.dart';
import '../../design/widgets.dart';

final versionProvider = FutureProvider<String>((_) async {
  final i = await PackageInfo.fromPlatform();
  return '${i.version} (${i.buildNumber})';
});

void registerLicences() => LicenseRegistry.addLicense(() async* {
  yield LicenseEntryWithLineBreaks(const ['Amiri Quran', 'IBM Plex Sans Arabic', 'Plus Jakarta Sans'], await rootBundle.loadString('assets/fonts/OFL.txt'));
});

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final steps = [l.aboutStep1, l.aboutStep2, l.aboutStep3, l.aboutStep4, l.aboutStep5];
    return Scaffold(
      appBar: BayanAppBar(title: l.aboutBayan),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 36),
        children: [
          Text(l.aboutIntro, style: context.t.titleLarge),
          SectionTitle(l.aboutMethod),
          for (var i = 0; i < 5; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 30, child: Text('${i + 1}', style: context.t.titleMedium!.copyWith(color: context.c.progress))), Expanded(child: Text(steps[i], style: context.t.bodyLarge))]),
            ),
          Text(l.aboutReview, style: context.t.bodyLarge),
          const SizedBox(height: 10),
          Text(l.aboutTeacher, style: context.t.bodyLarge!.copyWith(fontWeight: FontWeight.w600)),
          SectionTitle(l.aboutTextsTitle),
          Text(l.aboutTexts, style: context.t.bodyLarge),
          SectionTitle(l.aboutPrivacy),
          Text(l.aboutPrivacyBody, style: context.t.bodyLarge),
          const SizedBox(height: 20),
          RowGroup(children: [RowItem(title: l.aboutSources, subtitle: l.sourcesRow, leading: Icon(Icons.menu_book_rounded, color: context.c.progress), chevron: true, onTap: () => context.push('/sources'))]),
          const SizedBox(height: 14),
          BayanButton(l.aboutLicences, kind: ButtonKind.soft, onTap: () => showLicensePage(context: context, applicationName: 'Bayan')),
          const SizedBox(height: 18),
          Center(child: Text('${l.versionLabel(ref.watch(versionProvider).value ?? '')} · ${l.contentLabel(context.d('${ref.watch(contentVersionProvider)}'))}', style: context.t.bodySmall)),
        ],
      ),
    );
  }
}
