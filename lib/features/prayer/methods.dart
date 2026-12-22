/// Names of the calculation methods, English and Arabic.
const _names = <String, (String, String)>{
  'tunisia': ('Tunisia, Ministry of Religious Affairs', 'تونس، وزارة الشؤون الدينية'),
  'algerian': ('Algeria, Ministry of Religious Affairs', 'الجزائر، وزارة الشؤون الدينية'),
  'morocco': ('Morocco', 'المغرب'),
  'egyptian': ('Egyptian General Authority of Survey', 'الهيئة المصرية العامة للمساحة'),
  'ummAlQura': ('Umm al-Qura, Mecca', 'أم القرى، مكة المكرمة'),
  'muslimWorldLeague': ('Muslim World League', 'رابطة العالم الإسلامي'),
  'northAmerica': ('ISNA, North America', 'الجمعية الإسلامية لأمريكا الشمالية'),
  'france': ('France, 12 degrees', 'فرنسا، 12 درجة'),
  'karachi': ('University of Islamic Sciences, Karachi', 'جامعة العلوم الإسلامية، كراتشي'),
  'turkiye': ('Diyanet, Turkey', 'رئاسة الشؤون الدينية، تركيا'),
  'dubai': ('Dubai', 'دبي'),
  'kuwait': ('Kuwait', 'الكويت'),
  'qatar': ('Qatar', 'قطر'),
  'gulfRegion': ('Gulf region', 'منطقة الخليج'),
  'jordan': ('Jordan', 'الأردن'),
  'indonesian': ('Indonesia, Kemenag', 'إندونيسيا، وزارة الشؤون الدينية'),
  'singapore': ('Singapore, MUIS', 'سنغافورة'),
  'moonsightingCommittee': ('Moonsighting Committee', 'لجنة تحري الهلال'),
  'russia': ('Russia', 'روسيا'),
  'portugal': ('Lisbon, Portugal', 'لشبونة، البرتغال'),
  'tehran': ('Tehran, Institute of Geophysics', 'طهران، معهد الجيوفيزياء'),
  'jafari': ('Shia Ithna-Ashari, Qum', 'الجعفري، قم'),
};

String methodName(String id, bool arabic) {
  final n = _names[id] ?? _names['muslimWorldLeague']!;
  return arabic ? n.$2 : n.$1;
}
