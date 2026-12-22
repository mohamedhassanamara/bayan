import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
  ];

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'Bayan'**
  String get appName;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get navLearn;

  /// No description provided for @navRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get navRead;

  /// No description provided for @navGarden.
  ///
  /// In en, this message translates to:
  /// **'Garden'**
  String get navGarden;

  /// No description provided for @navMore.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get navMore;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @close.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get retry;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @continueLabel.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueLabel;

  /// No description provided for @start.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get start;

  /// No description provided for @ayah.
  ///
  /// In en, this message translates to:
  /// **'Ayah'**
  String get ayah;

  /// No description provided for @ayahN.
  ///
  /// In en, this message translates to:
  /// **'Ayah {n}'**
  String ayahN(int n);

  /// No description provided for @ayahRange.
  ///
  /// In en, this message translates to:
  /// **'Ayahs {n} to {m}'**
  String ayahRange(int n, int m);

  /// No description provided for @ayahCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 ayah} other{{n} ayahs}}'**
  String ayahCount(int n);

  /// No description provided for @surah.
  ///
  /// In en, this message translates to:
  /// **'Surah'**
  String get surah;

  /// No description provided for @juzN.
  ///
  /// In en, this message translates to:
  /// **'Juz\' {n}'**
  String juzN(int n);

  /// No description provided for @juzAmma.
  ///
  /// In en, this message translates to:
  /// **'Juz\' \'Amma'**
  String get juzAmma;

  /// No description provided for @pageN.
  ///
  /// In en, this message translates to:
  /// **'Page {n}'**
  String pageN(int n);

  /// No description provided for @unitN.
  ///
  /// In en, this message translates to:
  /// **'Part {n}'**
  String unitN(int n);

  /// No description provided for @meccan.
  ///
  /// In en, this message translates to:
  /// **'Meccan'**
  String get meccan;

  /// No description provided for @medinan.
  ///
  /// In en, this message translates to:
  /// **'Medinan'**
  String get medinan;

  /// No description provided for @hintLongPressWord.
  ///
  /// In en, this message translates to:
  /// **'Long press to hear this word'**
  String get hintLongPressWord;

  /// No description provided for @fajr.
  ///
  /// In en, this message translates to:
  /// **'Fajr'**
  String get fajr;

  /// No description provided for @sunrise.
  ///
  /// In en, this message translates to:
  /// **'Sunrise'**
  String get sunrise;

  /// No description provided for @dhuhr.
  ///
  /// In en, this message translates to:
  /// **'Dhuhr'**
  String get dhuhr;

  /// No description provided for @asr.
  ///
  /// In en, this message translates to:
  /// **'Asr'**
  String get asr;

  /// No description provided for @maghrib.
  ///
  /// In en, this message translates to:
  /// **'Maghrib'**
  String get maghrib;

  /// No description provided for @isha.
  ///
  /// In en, this message translates to:
  /// **'Isha'**
  String get isha;

  /// No description provided for @inHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'in {n} h {m} min'**
  String inHoursMinutes(int n, int m);

  /// No description provided for @inMinutes.
  ///
  /// In en, this message translates to:
  /// **'in {n} min'**
  String inMinutes(int n);

  /// No description provided for @nowLabel.
  ///
  /// In en, this message translates to:
  /// **'now'**
  String get nowLabel;

  /// No description provided for @setCityTitle.
  ///
  /// In en, this message translates to:
  /// **'Set your city'**
  String get setCityTitle;

  /// No description provided for @setCityBody.
  ///
  /// In en, this message translates to:
  /// **'for prayer times and the real sky'**
  String get setCityBody;

  /// No description provided for @homeReviewTitle.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 review is ready} other{{n} reviews are ready}}'**
  String homeReviewTitle(int n);

  /// No description provided for @homeReviewBody.
  ///
  /// In en, this message translates to:
  /// **'A few minutes keeps them fresh.'**
  String get homeReviewBody;

  /// No description provided for @homeReviewAction.
  ///
  /// In en, this message translates to:
  /// **'Start review'**
  String get homeReviewAction;

  /// No description provided for @homeLessonEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Next lesson'**
  String get homeLessonEyebrow;

  /// No description provided for @homeResumeEyebrow.
  ///
  /// In en, this message translates to:
  /// **'Pick up where you left off'**
  String get homeResumeEyebrow;

  /// No description provided for @homeLessonAction.
  ///
  /// In en, this message translates to:
  /// **'Start lesson'**
  String get homeLessonAction;

  /// No description provided for @homeResumeAction.
  ///
  /// In en, this message translates to:
  /// **'Resume lesson'**
  String get homeResumeAction;

  /// No description provided for @homeAllDone.
  ///
  /// In en, this message translates to:
  /// **'You have learned every ayah'**
  String get homeAllDone;

  /// No description provided for @homeAllDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Keep them close with a page of reading.'**
  String get homeAllDoneBody;

  /// No description provided for @homeOpenReader.
  ///
  /// In en, this message translates to:
  /// **'Open the Quran'**
  String get homeOpenReader;

  /// No description provided for @homeOrLearn.
  ///
  /// In en, this message translates to:
  /// **'or learn a new ayah'**
  String get homeOrLearn;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @goalProgress.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m}'**
  String goalProgress(int n, int m);

  /// No description provided for @goalDone.
  ///
  /// In en, this message translates to:
  /// **'Goal reached'**
  String get goalDone;

  /// No description provided for @goalLabel.
  ///
  /// In en, this message translates to:
  /// **'today\'s goal'**
  String get goalLabel;

  /// No description provided for @streakDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String streakDays(int n);

  /// No description provided for @streakLabel.
  ///
  /// In en, this message translates to:
  /// **'in a row'**
  String get streakLabel;

  /// No description provided for @streakStart.
  ///
  /// In en, this message translates to:
  /// **'Your first day starts here'**
  String get streakStart;

  /// No description provided for @restDaysLeft.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{No rest days left for now} =1{1 rest day in hand} other{{n} rest days in hand}}'**
  String restDaysLeft(int n);

  /// No description provided for @continueReading.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get continueReading;

  /// No description provided for @readingFrom.
  ///
  /// In en, this message translates to:
  /// **'{name}, ayah {n}'**
  String readingFrom(String name, int n);

  /// No description provided for @morningAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Morning adhkar'**
  String get morningAdhkar;

  /// No description provided for @eveningAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Evening adhkar'**
  String get eveningAdhkar;

  /// No description provided for @adhkarNow.
  ///
  /// In en, this message translates to:
  /// **'Good now, until {time}'**
  String adhkarNow(String time);

  /// No description provided for @tasbih.
  ///
  /// In en, this message translates to:
  /// **'Tasbih'**
  String get tasbih;

  /// No description provided for @qibla.
  ///
  /// In en, this message translates to:
  /// **'Qibla'**
  String get qibla;

  /// No description provided for @prayerTimes.
  ///
  /// In en, this message translates to:
  /// **'Prayer times'**
  String get prayerTimes;

  /// No description provided for @duaAdhkar.
  ///
  /// In en, this message translates to:
  /// **'Duaa and adhkar'**
  String get duaAdhkar;

  /// No description provided for @learnTitle.
  ///
  /// In en, this message translates to:
  /// **'Your path'**
  String get learnTitle;

  /// No description provided for @chooseSurah.
  ///
  /// In en, this message translates to:
  /// **'Choose a surah'**
  String get chooseSurah;

  /// No description provided for @searchSurah.
  ///
  /// In en, this message translates to:
  /// **'Search by name or number'**
  String get searchSurah;

  /// No description provided for @statusDone.
  ///
  /// In en, this message translates to:
  /// **'Learned'**
  String get statusDone;

  /// No description provided for @statusActive.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get statusActive;

  /// No description provided for @statusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get statusReady;

  /// No description provided for @statusLater.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get statusLater;

  /// No description provided for @statusMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get statusMastered;

  /// No description provided for @learnedOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} learned'**
  String learnedOf(int n, int m);

  /// No description provided for @reviewNode.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 review} other{{n} reviews}}'**
  String reviewNode(int n);

  /// No description provided for @lockTitle.
  ///
  /// In en, this message translates to:
  /// **'This one comes later'**
  String get lockTitle;

  /// No description provided for @lockBody.
  ///
  /// In en, this message translates to:
  /// **'The path works best in order, but it is yours. Start here if you want to.'**
  String get lockBody;

  /// No description provided for @lockStart.
  ///
  /// In en, this message translates to:
  /// **'Start anyway'**
  String get lockStart;

  /// No description provided for @iKnowThis.
  ///
  /// In en, this message translates to:
  /// **'I know this'**
  String get iKnowThis;

  /// No description provided for @partsTitle.
  ///
  /// In en, this message translates to:
  /// **'Parts'**
  String get partsTitle;

  /// No description provided for @startLesson.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get startLesson;

  /// No description provided for @resumeLesson.
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resumeLesson;

  /// No description provided for @relearn.
  ///
  /// In en, this message translates to:
  /// **'Repeat the lesson'**
  String get relearn;

  /// No description provided for @continueAyah.
  ///
  /// In en, this message translates to:
  /// **'Continue with ayah {n}'**
  String continueAyah(int n);

  /// No description provided for @surahDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Every ayah here is learned'**
  String get surahDoneTitle;

  /// No description provided for @notFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing here'**
  String get notFoundTitle;

  /// No description provided for @notFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This page does not exist. Your path is still where you left it.'**
  String get notFoundBody;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get goHome;

  /// No description provided for @testMe.
  ///
  /// In en, this message translates to:
  /// **'Test this part'**
  String get testMe;

  /// No description provided for @lastTest.
  ///
  /// In en, this message translates to:
  /// **'Last test {n} of {m}'**
  String lastTest(int n, int m);

  /// No description provided for @known.
  ///
  /// In en, this message translates to:
  /// **'Known'**
  String get known;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
