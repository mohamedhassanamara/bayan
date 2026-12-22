// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Bayan';

  @override
  String get navHome => 'Home';

  @override
  String get navLearn => 'Learn';

  @override
  String get navRead => 'Read';

  @override
  String get navGarden => 'Garden';

  @override
  String get navMore => 'More';

  @override
  String get cancel => 'Cancel';

  @override
  String get close => 'Close';

  @override
  String get done => 'Done';

  @override
  String get next => 'Next';

  @override
  String get back => 'Back';

  @override
  String get retry => 'Try again';

  @override
  String get save => 'Save';

  @override
  String get delete => 'Delete';

  @override
  String get undo => 'Undo';

  @override
  String get skip => 'Skip';

  @override
  String get continueLabel => 'Continue';

  @override
  String get start => 'Start';

  @override
  String get ayah => 'Ayah';

  @override
  String ayahN(int n) {
    return 'Ayah $n';
  }

  @override
  String ayahRange(int n, int m) {
    return 'Ayahs $n to $m';
  }

  @override
  String ayahCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ayahs',
      one: '1 ayah',
    );
    return '$_temp0';
  }

  @override
  String get surah => 'Surah';

  @override
  String juzN(int n) {
    return 'Juz\' $n';
  }

  @override
  String get juzAmma => 'Juz\' \'Amma';

  @override
  String pageN(int n) {
    return 'Page $n';
  }

  @override
  String unitN(int n) {
    return 'Part $n';
  }

  @override
  String get meccan => 'Meccan';

  @override
  String get medinan => 'Medinan';

  @override
  String get hintLongPressWord => 'Long press to hear this word';

  @override
  String get fajr => 'Fajr';

  @override
  String get sunrise => 'Sunrise';

  @override
  String get dhuhr => 'Dhuhr';

  @override
  String get asr => 'Asr';

  @override
  String get maghrib => 'Maghrib';

  @override
  String get isha => 'Isha';

  @override
  String inHoursMinutes(int n, int m) {
    return 'in $n h $m min';
  }

  @override
  String inMinutes(int n) {
    return 'in $n min';
  }

  @override
  String get nowLabel => 'now';

  @override
  String get setCityTitle => 'Set your city';

  @override
  String get setCityBody => 'for prayer times and the real sky';

  @override
  String homeReviewTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n reviews are ready',
      one: '1 review is ready',
    );
    return '$_temp0';
  }

  @override
  String get homeReviewBody => 'A few minutes keeps them fresh.';

  @override
  String get homeReviewAction => 'Start review';

  @override
  String get homeLessonEyebrow => 'Next lesson';

  @override
  String get homeResumeEyebrow => 'Pick up where you left off';

  @override
  String get homeLessonAction => 'Start lesson';

  @override
  String get homeResumeAction => 'Resume lesson';

  @override
  String get homeAllDone => 'You have learned every ayah';

  @override
  String get homeAllDoneBody => 'Keep them close with a page of reading.';

  @override
  String get homeOpenReader => 'Open the Quran';

  @override
  String get homeOrLearn => 'or learn a new ayah';

  @override
  String get today => 'Today';

  @override
  String goalProgress(int n, int m) {
    return '$n of $m';
  }

  @override
  String get goalDone => 'Goal reached';

  @override
  String get goalLabel => 'today\'s goal';

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String get streakLabel => 'in a row';

  @override
  String get streakStart => 'Your first day starts here';

  @override
  String restDaysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n rest days in hand',
      one: '1 rest day in hand',
      zero: 'No rest days left for now',
    );
    return '$_temp0';
  }

  @override
  String get continueReading => 'Continue reading';

  @override
  String readingFrom(String name, int n) {
    return '$name, ayah $n';
  }

  @override
  String get morningAdhkar => 'Morning adhkar';

  @override
  String get eveningAdhkar => 'Evening adhkar';

  @override
  String adhkarNow(String time) {
    return 'Good now, until $time';
  }

  @override
  String get tasbih => 'Tasbih';

  @override
  String get qibla => 'Qibla';

  @override
  String get prayerTimes => 'Prayer times';

  @override
  String get duaAdhkar => 'Duaa and adhkar';

  @override
  String get learnTitle => 'Your path';

  @override
  String get chooseSurah => 'Choose a surah';

  @override
  String get searchSurah => 'Search by name or number';

  @override
  String get statusDone => 'Learned';

  @override
  String get statusActive => 'In progress';

  @override
  String get statusReady => 'Ready';

  @override
  String get statusLater => 'Later';

  @override
  String get statusMastered => 'Mastered';

  @override
  String learnedOf(int n, int m) {
    return '$n of $m learned';
  }

  @override
  String reviewNode(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n reviews',
      one: '1 review',
    );
    return '$_temp0';
  }

  @override
  String get lockTitle => 'This one comes later';

  @override
  String get lockBody =>
      'The path works best in order, but it is yours. Start here if you want to.';

  @override
  String get lockStart => 'Start anyway';

  @override
  String get iKnowThis => 'I know this';

  @override
  String get partsTitle => 'Parts';

  @override
  String get startLesson => 'Start';

  @override
  String get resumeLesson => 'Resume';

  @override
  String get relearn => 'Repeat the lesson';

  @override
  String continueAyah(int n) {
    return 'Continue with ayah $n';
  }

  @override
  String get surahDoneTitle => 'Every ayah here is learned';

  @override
  String get notFoundTitle => 'Nothing here';

  @override
  String get notFoundBody =>
      'This page does not exist. Your path is still where you left it.';

  @override
  String get goHome => 'Go to Home';

  @override
  String get testMe => 'Test this part';

  @override
  String lastTest(int n, int m) {
    return 'Last test $n of $m';
  }

  @override
  String get known => 'Known';
}
