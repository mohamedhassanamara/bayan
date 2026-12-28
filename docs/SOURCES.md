# Data sources

The app and the site show the same list: explanations from `assets/published/sources.json`, everything else from `assets/credits.json`. "To confirm" means the terms have not been settled in this project.

## Explanations of the Quran

Copied unchanged by `dart run tool/import_sources.dart`. Checksums are in `tool/published/checksums/`. Only markup is turned into bold or paragraphs for display.

| Work | Language | From | Version | Terms |
|---|---|---|---|---|
| Al-Mukhtasar fi Tafsir al-Quran al-Karim | Arabic, English | Tafsir Center for Quranic Studies, `quran.db` | revision dbbfa775 | CC BY 4.0 as stated by the dataset, see below |
| Word meanings, word roots and counts, surah information, page benefits, reasons of revelation | Arabic | same | same | same |
| Al-Tabari, al-Baghawi, Ibn Kathir, al-Sa'di (optional downloads) | Arabic | same | same | same |
| Al-Tafsir al-Muyassar (optional download) | Arabic | King Fahd Complex, through QuranEnc.com | 1.0.1 | QuranEnc.com: no changes, credit to the publisher and QuranEnc.com, version shown, kept up to date, no unsuitable advertising |

**Who publishes Al-Mukhtasar.** The book card of the third edition (1436 AH, 617 pages, as recorded by al-Maktaba al-Shamela) reads: compiled by a group of scholars of tafsir, supervised by the Tafsir Center for Quranic Studies. QuranEnc.com also names the Tafsir Center. The database's own package text names the King Fahd Complex instead, which fits neither. The app credits the group of scholars and the Tafsir Center.

**Differences between the two sources** are in [source-differences.md](source-differences.md), what the database holds in [source-inspection.md](source-inspection.md).

## Everything else

| What | Source | Bundled or streamed | Terms | Restriction |
|---|---|---|---|---|
| Quran text | Tanzil Uthmani 1.1, tanzil.net | Bundled | CC BY 3.0, verbatim copies only, credit and link required | None if unmodified and credited |
| Page, juz, quarter, sajdah metadata | Tanzil quran-data.js | Bundled | CC BY 3.0 | Credit |
| Tajweed tags | alquran.cloud `quran-tajweed` | Bundled (positions only) | To confirm | To confirm |
| English word meanings | Quran Foundation API | Bundled | Developer terms: caching up to 7 days | **Conflicts with bundling** |
| Translation (Saheeh International) | Quran Foundation API | Bundled, footnote marks left out | Same, plus the publisher's rights | **Conflicts with bundling** |
| Word timings | Quran Foundation API | Bundled | Same | **Conflicts with bundling** |
| Recitations | everyayah.com | Streamed, user downloads | To confirm | To confirm |
| Fonts: Amiri Quran, IBM Plex Sans Arabic, Plus Jakarta Sans | Google Fonts | Bundled | SIL OFL 1.1 | Ship the licence text |
| City list for prayer times | GeoNames cities15000 | Bundled (reduced) | CC BY 4.0 | Credit |
| Duaa and adhkar | hisnmuslim.com (Hisn al-Muslim), each item compared with the hadith it cites | Bundled | None stated for the text and translation | **Needs permission or a replacement** |
| Hadith numbers and text used for that comparison | github.com/fawazahmed0/hadith-api | Bundled where a phrase is cut from the hadith | Unlicense for the dataset; rights in the translations unclear | To confirm |
| Occasions and footnotes | github.com/rn0x/hisn_almuslim_json | Build input | No licence stated | To confirm |
| Magnetic declination (qibla) | NOAA World Magnetic Model 2025 | Bundled (coefficients) | Public domain | Valid until the end of 2029 |
| Prayer calculation | adhan_dart (Batoul Apps algorithm) | Bundled | MIT | Ship the licence text |

Prayer times are tested against published timetables for seven cities; each source is named in `test/prayer_timetables_test.dart`. Tunisia's 18°/18° was confirmed from third-party sources only.

The site republishes the Quran text and the translation for its report form, and the published texts as a pack, so every restriction above applies to the site too.

## Before public release

1. **Rights in Al-Mukhtasar.** The dataset is offered under CC BY 4.0, but its own package text says that commercial redistribution needs the permission of the rights holders. The book's own site, mokhtasr.com, reserves all rights for Dar al-Mukhtasar and allows its material for personal, non-commercial use only. Ask the Tafsir Center in writing that CC BY 4.0 covers this text, Arabic and English, inside an app, and ask whether Dar al-Mukhtasar must agree too.
2. **The books behind the other tables are not named.** Word meanings and surah information name no book or edition. Reasons of revelation cite al-Wahidi and al-Suyuti inside the text. Ask the Tafsir Center which works they are, then add them to the credits.
3. **Printed editions of the longer tafsirs** are not named either. Al-Sa'di and recent editions of the older works may carry their publishers' rights.
4. **Quran Foundation data** (translation, English word meanings, timings) may only be cached for 7 days under the developer terms. Get permission to bundle it, or replace it.
5. **Hisn al-Muslim** text and translation: permission or a replacement.
6. **alquran.cloud tajweed and EveryAyah recitations**: confirm the terms.
7. **QuranEnc.com** asks for the latest version: run `dart run tool/import_sources.dart --fetch` before each release and compare the version of al-Muyassar.
8. **17 texts are left out** because the database cuts them off or has none (listed in [source-inspection.md](source-inspection.md)). Send the list to the Tafsir Center.
