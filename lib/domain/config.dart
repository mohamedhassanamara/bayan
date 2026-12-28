/// Every tunable number of the learning engine.
abstract final class Srs {
  static const intervals = [2, 7, 14, 30];
  static const growth = 2;
  static const capDays = 180;
  static const missedDueDays = 1;
  static const missedStageDrop = 2;
  static const masteredStage = 4;
  static const weakSuggestThreshold = 3;
  static const sessionSize = 5;
  static const testedFirstReviewDays = 3;
}

abstract final class Nur {
  static const lessonComplete = 20;
  static const fadingLevelPassed = 3;
  static const reviewGood = 10;
  static const reviewHesitant = 5;
  static const reviewMissed = 2;
  static const firstActivityOfDay = 5;
}

abstract final class ReadRules {
  /// Seconds a mushaf page must stay open before it counts as read.
  static const pageSeconds = 20;

  /// Seconds an ayah must stay open before it counts: longer for longer ayahs.
  static const ayahMinSeconds = 3;
  static const ayahMaxSeconds = 20;
  static const wordsPerSecond = 3;
  static int ayahSeconds(int words) => (words / wordsPerSecond).ceil().clamp(ayahMinSeconds, ayahMaxSeconds);

  /// Pages read ayah by ayah and not finished yet that are remembered.
  static const openPages = 10;
}

abstract final class StreakRules {
  static const graceDays = 2;
  static const windowDays = 14;
}

class Reciter {
  const Reciter(this.id, this.nameEn, this.nameAr);
  final String id;
  final String nameEn;
  final String nameAr;
}

abstract final class AudioRules {
  static const speeds = [0.75, 1.0, 1.25];
  static const repeatCounts = [1, 3, 5, 10, 0]; // 0 = endless
  static const reciters = [
    Reciter('Husary_128kbps', 'Mahmoud Khalil Al-Husary', 'محمود خليل الحصري'),
    Reciter('Alafasy_128kbps', 'Mishary Rashid Alafasy', 'مشاري راشد العفاسي'),
    Reciter('Minshawy_Murattal_128kbps', 'Mohamed Siddiq Al-Minshawi', 'محمد صديق المنشاوي'),
  ];
  static const defaultReciter = 'Husary_128kbps';
}

abstract final class UnitRules {
  /// Surahs from this number up have one unit.
  static const cutoffSurah = 78;
  static const minFragment = 8;

  /// Surahs longer than this are always tested unit by unit, never as a whole.
  static const wholeSurahTestMax = 15;
}

const ayahTotal = 6236;

abstract final class ReminderRules {
  /// iOS keeps 64 pending notifications. Everything here stays under 60.
  static const capacity = 59;
  static const horizonDays = 30;

  /// Reminders a day other than prayers.
  static const dailyMax = 4;
}

/// Updates of the published texts, and reports. The addresses are given at build
/// time; while they are empty the app uses its bundled texts and keeps reports on
/// the phone.
abstract final class ContentConfig {
  static const site = String.fromEnvironment('BAYAN_SITE');
  static const packBase = site == '' ? '' : '$site/content';
  static const manifest = 'texts.json';

  /// 1 was the old commentary. Files with another number are refused.
  static const schema = 2;
  static const timeout = Duration(seconds: 20);
  static const maxBytes = 12 * 1024 * 1024;
}

/// Where reports go. Public identifiers, not secrets: the Firestore rules allow
/// creating a valid report and nothing else.
abstract final class ReportConfig {
  static const project = String.fromEnvironment('BAYAN_FIREBASE_PROJECT');
  static const apiKey = String.fromEnvironment('BAYAN_FIREBASE_API_KEY');
  static const appId = String.fromEnvironment('BAYAN_FIREBASE_APP_ID');
  static const sender = String.fromEnvironment('BAYAN_FIREBASE_SENDER');

  /// host:port of the local emulator, for tests.
  static const emulator = String.fromEnvironment('BAYAN_REPORT_EMULATOR');
  static const ready = project != '';
  static const url = emulator != '' ? 'http://$emulator/v1' : 'https://firestore.googleapis.com/v1';
}
