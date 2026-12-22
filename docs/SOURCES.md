# Data sources

Terms marked "to confirm" have not been read by me in this project yet and must be settled before public release.

| What | Source | Bundled or streamed | Terms | Restriction |
|---|---|---|---|---|
| Quran text | Tanzil Uthmani 1.1, tanzil.net/download | Bundled | Verbatim copies allowed, no changes to the text, credit and link required | None if unmodified and credited |
| Page, juz, quarter, sajdah metadata | Tanzil quran-data.js | Bundled | CC BY | Credit |
| Tajweed tags | alquran.cloud `quran-tajweed` | Bundled (indexes only) | To confirm | To confirm |
| Roots and lemmas | Quranic Arabic Corpus 0.4, corpus.quran.com | Bundled | GPL; the annotation may not be changed, credit required | GPL reach into an app needs a decision |
| Word glosses | Quran Foundation API | Bundled | Developer terms: caching up to 7 days | **Conflicts with bundling** |
| Translation (Saheeh International) | Quran Foundation API | Bundled | Same, plus the publisher's rights | **Conflicts with bundling** |
| Word timings | Quran Foundation API | Bundled | Same | **Conflicts with bundling** |
| Tafsir passages (al-Tabari, al-Baghawi, Ibn Kathir, al-Sa'di, al-Muyassar, al-Mukhtasar AR/EN) | Tafsir Center for Quranic Studies, huggingface.co/datasets/tafsircenter/tafsir-mcp-data (revision dbbfa775, `quran.db` sha256 10e61f61…) | Not shipped; read while writing, kept in the ignored cache | CC BY 4.0 for the dataset, credit required | Printed editions behind it are not named; al-Sa'di and al-Muyassar may carry their publishers' rights. The app ships our own commentary, not their text |
| Recitations | everyayah.com | Streamed, user downloads | To confirm | To confirm |
| Fonts: Amiri Quran, IBM Plex Sans Arabic, Plus Jakarta Sans | Google Fonts | Bundled | SIL OFL 1.1 | Ship the licence text |
| City list for prayer times | GeoNames cities15000 | Bundled (reduced) | CC BY 4.0 | Credit |
| Duaa and adhkar | hisnmuslim.com (Hisn al-Muslim), each item compared with the hadith it cites | Bundled | None stated for the text and translation | **Needs permission or a replacement** |
| Hadith numbers and text used for that comparison | github.com/fawazahmed0/hadith-api | Bundled where a phrase is cut from the hadith | Unlicense for the dataset; rights in the translations unclear | To confirm |
| Occasions and footnotes | github.com/rn0x/hisn_almuslim_json | Build input | No licence stated | To confirm |
| Magnetic declination (qibla) | NOAA World Magnetic Model 2025 | Bundled (coefficients) | Public domain | Valid until the end of 2029 |
| Prayer calculation | adhan_dart (Batoul Apps algorithm) | Bundled | MIT | Ship the licence text |

Prayer times are tested against published timetables for seven cities; each source is named in `test/prayer_timetables_test.dart`. Tunisia's 18°/18° was confirmed from third-party sources only.

The landing page republishes the Quran text, the translation and the commentary for its report form, so every restriction above applies to the site too.
