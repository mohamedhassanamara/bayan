/// The works the app shows, and what is known about each. Nothing here
/// describes the meaning of an ayah.
library;

const dbSha256 = '10e61f615ab5e6a3440e8ecc8ba1dc2273d12cd9048752760fe53a44d191cc27';
const _rev = 'dbbfa775', _cc = 'CC BY 4.0', _ccUrl = 'https://creativecommons.org/licenses/by/4.0/', _db = 'https://huggingface.co/datasets/tafsircenter/tafsir-mcp-data';
const _center = {'en': 'Tafsir Center for Quranic Studies', 'ar': 'مركز تفسير للدراسات القرآنية'};

Map<String, Object> _center4(String id, String lang, String en, String ar, {String? byEn, String? byAr}) => {
  'id': id, 'lang': lang, 'work': {'en': en, 'ar': ar}, if (byEn != null) 'author': {'en': byEn, 'ar': byAr!},
  'publisher': _center, 'version': _rev, 'licence': _cc, 'licence_url': _ccUrl, 'url': _db,
};

final sourceRecords = <Map<String, Object>>[
  _center4('mukhtasar-ar', 'ar', 'Al-Mukhtasar fi Tafsir al-Quran al-Karim', 'المختصر في تفسير القرآن الكريم', byEn: 'A group of tafsir scholars, supervised by the Tafsir Center', byAr: 'جماعة من علماء التفسير، بإشراف مركز تفسير'),
  _center4('mukhtasar-en', 'en', 'Al-Mukhtasar in Interpreting the Noble Quran (English)', 'المختصر في تفسير القرآن الكريم (بالإنجليزية)', byEn: 'A group of tafsir scholars, supervised by the Tafsir Center', byAr: 'جماعة من علماء التفسير، بإشراف مركز تفسير'),
  _center4('word-meanings', 'ar', 'Meanings of the words of the Quran', 'معاني كلمات القرآن'),
  _center4('word-roots', 'ar', 'Roots and counts of the words of the Quran', 'جذور كلمات القرآن وعدد مرات ورودها'),
  _center4('surah-info', 'ar', 'About the surahs: aims, names, revelation, virtues', 'معلومات السور: المقاصد والأسماء والنزول والفضائل'),
  _center4('page-benefits', 'ar', 'Benefits of each page, from Al-Mukhtasar', 'فوائد الصفحات من المختصر في التفسير'),
  _center4('reasons', 'ar', 'Reasons of revelation', 'أسباب النزول'),
  {
    'id': 'tafsir-moyassar', 'lang': 'ar', 'work': {'en': 'Al-Tafsir al-Muyassar', 'ar': 'التفسير الميسر'},
    'publisher': {'en': 'King Fahd Glorious Quran Printing Complex, through QuranEnc.com', 'ar': 'مجمع الملك فهد لطباعة المصحف الشريف، عبر موسوعة القرآن الكريم QuranEnc.com'},
    'version': '1.0.1', 'licence': 'QuranEnc.com', 'licence_url': 'https://quranenc.com/en/home', 'url': 'https://quranenc.com/ar/browse/arabic_moyassar',
  },
  _center4('tafsir-saadi', 'ar', 'Tafsir al-Sa‘di', 'تفسير السعدي', byEn: 'Abd al-Rahman al-Sa‘di', byAr: 'عبد الرحمن السعدي'),
  _center4('tafsir-katheer', 'ar', 'Tafsir Ibn Kathir', 'تفسير ابن كثير', byEn: 'Ibn Kathir', byAr: 'ابن كثير'),
  _center4('tafsir-baghawy', 'ar', 'Tafsir al-Baghawi', 'تفسير البغوي', byEn: 'Al-Baghawi', byAr: 'البغوي'),
  _center4('tafsir-tabary', 'ar', 'Tafsir al-Tabari', 'تفسير الطبري', byEn: 'Al-Tabari', byAr: 'الطبري'),
];

const _cell = 'cut off in the database at about 32,700 characters, the most a spreadsheet cell can hold';
final cutOff = {
  for (final s in [6, 8, 9, 16, 17, 22]) 'surah-info $s/revelation': _cell,
  for (final a in ['4:43', '17:4', '18:10', '33:9']) 'tafsir-baghawy $a': _cell,
};

/// Table, key columns, text columns.
const inspected = [
  ('QuranTafseer', 'surahNo', 'ayahNo', ['Mukhtasarar', 'Mukhtasaren']),
  ('word_content_meaning', 'surahNo', 'ayahNo', ['wordNo', 'meaning']),
  ('word_statistics', 'surahNo', 'ayahNo', ['wordNo', 'wordText', 'repeatitionCount', 'root', 'rootRepeatitionCount']),
  ('mokhtasar_fawaed', 'page', null, ['content']),
  ('surah_content', 'surahNo', null, ['surahGoals', 'surahNameInfo', 'surahNujoolInfo', 'surahFadael']),
  ('surah_stats', 'surahNo', null, ['surahName', 'revelationSeq', 'makkiMadani']),
  ('ayah_content_nozool', 'surahNo', 'ayahNo', ['nozoolInfo']),
  ('tafsir_saadi', 'sura', 'aya', ['tafsir']),
  ('tafsir_katheer', 'sura', 'aya', ['tafsir']),
  ('tafsir_baghawy', 'sura', 'aya', ['tafsir']),
  ('tafsir_tabary', 'sura', 'aya', ['tafsir']),
  ('tafsir_moyassar', 'sura', 'aya', ['tafsir']),
];

const inspectionNotes = '''
## Compared with the plan
- Every table of the plan exists, with the expected rows: 6236 ayahs, 77,432 words, 201 reasons of revelation, 604 pages of benefits, 114 surahs.
- Only Al-Mukhtasar has English. Everything else is Arabic only.
- **Cut texts:** the "revelation" text of six surahs and four ayahs of al-Baghawi stop in the middle of a sentence. They are left out, not repaired.
- **Empty texts:** some ayahs of al-Tabari hold only a line break, because the book explains them with a neighbouring ayah. They are left out.
- **Markup:** `_word_` around words of the ayah in the Arabic Al-Mukhtasar, `*line*` for headings, `¬note¥` for footnotes, `<br>` in al-Tabari and Ibn Kathir. The app shows them as styles and prints none of these signs.
- **Al-Mukhtasar in English** sometimes ends without a full stop, because the sentence goes on in the next ayah. It is shown as it is.
- `word_statistics.rootRepeatitionCount` is a number, or a list such as "مِن: 3226، ما: 2591" for a word made of two parts.
- `2:1` has one word, but its number in the word tables is 5. It is taken as the first word. Every other ayah is numbered from 1.
- The database also has tables the plan did not name, such as grammar (`ayah_content_irab`, `word_content_sarf`) and tajweed notes. They are not used.
- **Al-Muyassar** differs from the newer edition on QuranEnc.com, so it is taken from there.''';
