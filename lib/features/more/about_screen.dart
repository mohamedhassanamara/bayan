import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../services/content_pack.dart';

import '../../design/tokens.dart';
import '../../design/widgets.dart';
import '../../l10n/app_localizations.dart';

final versionProvider = FutureProvider<String>((_) async {
  final i = await PackageInfo.fromPlatform();
  return '${i.version} (${i.buildNumber})';
});

/// What each source gives, its name and where it lives.
List<(String, String, String)> sources(AppLocalizations l) => [
  (l.srcText, 'Tanzil', 'https://tanzil.net'),
  (l.srcTajweed, 'alquran.cloud', 'https://alquran.cloud'),
  (l.srcRoots, 'Quranic Arabic Corpus', 'https://corpus.quran.com'),
  (l.srcTranslation, 'Quran Foundation, Saheeh International', 'https://quran.foundation'),
  (l.srcTafsir, 'Tafsir Center for Quranic Studies, CC BY 4.0', 'https://tafsir.net'),
  (l.srcAudio, 'EveryAyah', 'https://everyayah.com'),
  (l.srcDuas, 'Hisn al-Muslim, hisnmuslim.com', 'https://www.hisnmuslim.com'),
  (l.srcHadith, 'hadith-api', 'https://github.com/fawazahmed0/hadith-api'),
  (l.srcMagnet, 'NOAA, World Magnetic Model', 'https://www.ncei.noaa.gov/products/world-magnetic-model'),
  (l.srcCities, 'GeoNames, CC BY 4.0', 'https://www.geonames.org'),
  (l.srcFonts, 'Amiri, IBM Plex Sans Arabic, Plus Jakarta Sans, SIL OFL', 'https://openfontlicense.org'),
];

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
          SectionTitle(l.aboutSources),
          RowGroup(
            children: [
              for (final (what, who, url) in sources(l))
                RowItem(title: who, subtitle: what, trailing: Icon(Icons.open_in_new_rounded, size: 18, color: context.c.inkSoft), onTap: () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication)),
            ],
          ),
          const SizedBox(height: 14),
          BayanButton(l.aboutLicences, kind: ButtonKind.soft, onTap: () => showLicensePage(context: context, applicationName: 'Bayan')),
          const SizedBox(height: 18),
          Center(child: Text('${l.versionLabel(ref.watch(versionProvider).value ?? '')} · ${l.contentLabel(context.d('${ref.watch(contentVersionProvider)}'))}', style: context.t.bodySmall)),
        ],
      ),
    );
  }
}
