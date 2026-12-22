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

  /// No description provided for @stageMeaning.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get stageMeaning;

  /// No description provided for @stageOrder.
  ///
  /// In en, this message translates to:
  /// **'Order'**
  String get stageOrder;

  /// No description provided for @stageMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get stageMemory;

  /// No description provided for @stageListen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get stageListen;

  /// No description provided for @stageLive.
  ///
  /// In en, this message translates to:
  /// **'Live it'**
  String get stageLive;

  /// No description provided for @stageOf.
  ///
  /// In en, this message translates to:
  /// **'Step {n} of {m}: {name}'**
  String stageOf(int n, int m, String name);

  /// No description provided for @listenAyah.
  ///
  /// In en, this message translates to:
  /// **'Listen to this ayah'**
  String get listenAyah;

  /// No description provided for @stopListening.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stopListening;

  /// No description provided for @tajweedColours.
  ///
  /// In en, this message translates to:
  /// **'Tajweed colours'**
  String get tajweedColours;

  /// No description provided for @wordByWord.
  ///
  /// In en, this message translates to:
  /// **'Word by word'**
  String get wordByWord;

  /// No description provided for @root.
  ///
  /// In en, this message translates to:
  /// **'Root'**
  String get root;

  /// No description provided for @lemma.
  ///
  /// In en, this message translates to:
  /// **'Base form'**
  String get lemma;

  /// No description provided for @meaningLabel.
  ///
  /// In en, this message translates to:
  /// **'Meaning'**
  String get meaningLabel;

  /// No description provided for @noRoot.
  ///
  /// In en, this message translates to:
  /// **'No root recorded'**
  String get noRoot;

  /// No description provided for @themeLabel.
  ///
  /// In en, this message translates to:
  /// **'What this ayah says'**
  String get themeLabel;

  /// No description provided for @languageNote.
  ///
  /// In en, this message translates to:
  /// **'In the language'**
  String get languageNote;

  /// No description provided for @similarNote.
  ///
  /// In en, this message translates to:
  /// **'Alike elsewhere'**
  String get similarNote;

  /// No description provided for @reflectionLabel.
  ///
  /// In en, this message translates to:
  /// **'A thought to carry'**
  String get reflectionLabel;

  /// No description provided for @suggestionTag.
  ///
  /// In en, this message translates to:
  /// **'Suggestion'**
  String get suggestionTag;

  /// No description provided for @aiLabel.
  ///
  /// In en, this message translates to:
  /// **'Written with AI from the tafsirs below. Found a mistake?'**
  String get aiLabel;

  /// No description provided for @aiReport.
  ///
  /// In en, this message translates to:
  /// **'Report it'**
  String get aiReport;

  /// No description provided for @sourcesLabel.
  ///
  /// In en, this message translates to:
  /// **'Sources'**
  String get sourcesLabel;

  /// No description provided for @noCardNote.
  ///
  /// In en, this message translates to:
  /// **'There is no commentary for this ayah yet. The lesson is complete without it.'**
  String get noCardNote;

  /// No description provided for @genericQ1.
  ///
  /// In en, this message translates to:
  /// **'Which word stays with you, and why?'**
  String get genericQ1;

  /// No description provided for @genericQ2.
  ///
  /// In en, this message translates to:
  /// **'How would you put this ayah in your own words?'**
  String get genericQ2;

  /// No description provided for @genericQ3.
  ///
  /// In en, this message translates to:
  /// **'What does this ayah ask you to notice today?'**
  String get genericQ3;

  /// No description provided for @genericQ4.
  ///
  /// In en, this message translates to:
  /// **'When in your day could you remember this ayah?'**
  String get genericQ4;

  /// No description provided for @toOrder.
  ///
  /// In en, this message translates to:
  /// **'Put it in order'**
  String get toOrder;

  /// No description provided for @toMemory.
  ///
  /// In en, this message translates to:
  /// **'On to memory'**
  String get toMemory;

  /// No description provided for @toListen.
  ///
  /// In en, this message translates to:
  /// **'On to listening'**
  String get toListen;

  /// No description provided for @toLive.
  ///
  /// In en, this message translates to:
  /// **'Last step'**
  String get toLive;

  /// No description provided for @finishLesson.
  ///
  /// In en, this message translates to:
  /// **'Finish the lesson'**
  String get finishLesson;

  /// No description provided for @scrambleTitle.
  ///
  /// In en, this message translates to:
  /// **'Build the ayah'**
  String get scrambleTitle;

  /// No description provided for @scrambleHelp.
  ///
  /// In en, this message translates to:
  /// **'Tap the words in order, or drag them.'**
  String get scrambleHelp;

  /// No description provided for @roundOf.
  ///
  /// In en, this message translates to:
  /// **'Section {n} of {m}'**
  String roundOf(int n, int m);

  /// No description provided for @hint.
  ///
  /// In en, this message translates to:
  /// **'Hint'**
  String get hint;

  /// No description provided for @clear.
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// No description provided for @notThatOne.
  ///
  /// In en, this message translates to:
  /// **'Not that one yet'**
  String get notThatOne;

  /// No description provided for @wellOrdered.
  ///
  /// In en, this message translates to:
  /// **'In order'**
  String get wellOrdered;

  /// No description provided for @nextSection.
  ///
  /// In en, this message translates to:
  /// **'Next section'**
  String get nextSection;

  /// No description provided for @fadingTitle.
  ///
  /// In en, this message translates to:
  /// **'Fill what is missing'**
  String get fadingTitle;

  /// No description provided for @fadingHelp.
  ///
  /// In en, this message translates to:
  /// **'Tap a word to fill the marked space.'**
  String get fadingHelp;

  /// No description provided for @fadingAll.
  ///
  /// In en, this message translates to:
  /// **'Recite it from memory'**
  String get fadingAll;

  /// No description provided for @fadingAllHelp.
  ///
  /// In en, this message translates to:
  /// **'Say the whole ayah aloud, then look.'**
  String get fadingAllHelp;

  /// No description provided for @hiddenPercent.
  ///
  /// In en, this message translates to:
  /// **'{n}% hidden'**
  String hiddenPercent(int n);

  /// No description provided for @showAyah.
  ///
  /// In en, this message translates to:
  /// **'Show the ayah'**
  String get showAyah;

  /// No description provided for @howWasIt.
  ///
  /// In en, this message translates to:
  /// **'How did it go?'**
  String get howWasIt;

  /// No description provided for @rateGood.
  ///
  /// In en, this message translates to:
  /// **'Smooth'**
  String get rateGood;

  /// No description provided for @rateHesitant.
  ///
  /// In en, this message translates to:
  /// **'Hesitant'**
  String get rateHesitant;

  /// No description provided for @rateMissed.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get rateMissed;

  /// No description provided for @levelAgain.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get levelAgain;

  /// No description provided for @levelNext.
  ///
  /// In en, this message translates to:
  /// **'Hide more'**
  String get levelNext;

  /// No description provided for @levelBack.
  ///
  /// In en, this message translates to:
  /// **'One step back'**
  String get levelBack;

  /// No description provided for @listenTitle.
  ///
  /// In en, this message translates to:
  /// **'Listen and repeat'**
  String get listenTitle;

  /// No description provided for @speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speed;

  /// No description provided for @repeats.
  ///
  /// In en, this message translates to:
  /// **'Repeats'**
  String get repeats;

  /// No description provided for @pauseBetween.
  ///
  /// In en, this message translates to:
  /// **'Pause to repeat after'**
  String get pauseBetween;

  /// No description provided for @pauseNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get pauseNone;

  /// No description provided for @endless.
  ///
  /// In en, this message translates to:
  /// **'Endless'**
  String get endless;

  /// No description provided for @reciter.
  ///
  /// In en, this message translates to:
  /// **'Reciter'**
  String get reciter;

  /// No description provided for @loopWords.
  ///
  /// In en, this message translates to:
  /// **'Loop some words'**
  String get loopWords;

  /// No description provided for @loopPickFirst.
  ///
  /// In en, this message translates to:
  /// **'Tap the first word'**
  String get loopPickFirst;

  /// No description provided for @loopPickLast.
  ///
  /// In en, this message translates to:
  /// **'Now the last word'**
  String get loopPickLast;

  /// No description provided for @loopOn.
  ///
  /// In en, this message translates to:
  /// **'Looping'**
  String get loopOn;

  /// No description provided for @loopStop.
  ///
  /// In en, this message translates to:
  /// **'Stop loop'**
  String get loopStop;

  /// No description provided for @noTimings.
  ///
  /// In en, this message translates to:
  /// **'This reciter has no word timing here, so words are not followed.'**
  String get noTimings;

  /// No description provided for @audioFailed.
  ///
  /// In en, this message translates to:
  /// **'The recitation could not load. Check your connection.'**
  String get audioFailed;

  /// No description provided for @repeatCount.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m}'**
  String repeatCount(int n, int m);

  /// No description provided for @yourTurn.
  ///
  /// In en, this message translates to:
  /// **'Your turn'**
  String get yourTurn;

  /// No description provided for @recordTitle.
  ///
  /// In en, this message translates to:
  /// **'Hear yourself'**
  String get recordTitle;

  /// No description provided for @recordHelp.
  ///
  /// In en, this message translates to:
  /// **'Record, then compare by ear. Nothing is scored or kept.'**
  String get recordHelp;

  /// No description provided for @recordStart.
  ///
  /// In en, this message translates to:
  /// **'Record'**
  String get recordStart;

  /// No description provided for @recordStop.
  ///
  /// In en, this message translates to:
  /// **'Stop recording'**
  String get recordStop;

  /// No description provided for @recordPlay.
  ///
  /// In en, this message translates to:
  /// **'Play mine'**
  String get recordPlay;

  /// No description provided for @micDenied.
  ///
  /// In en, this message translates to:
  /// **'The microphone is off for Bayan. You can allow it in the phone\'s settings.'**
  String get micDenied;

  /// No description provided for @liveTitle.
  ///
  /// In en, this message translates to:
  /// **'Take it with you'**
  String get liveTitle;

  /// No description provided for @prayerAnchorTitle.
  ///
  /// In en, this message translates to:
  /// **'Recite it in a prayer'**
  String get prayerAnchorTitle;

  /// No description provided for @prayerAnchorHelp.
  ///
  /// In en, this message translates to:
  /// **'We can remind you at that prayer.'**
  String get prayerAnchorHelp;

  /// No description provided for @actionsTitle.
  ///
  /// In en, this message translates to:
  /// **'One small act'**
  String get actionsTitle;

  /// No description provided for @actionDefault1.
  ///
  /// In en, this message translates to:
  /// **'Recite this ayah to someone at home'**
  String get actionDefault1;

  /// No description provided for @actionDefault2.
  ///
  /// In en, this message translates to:
  /// **'Say it slowly once before sleep'**
  String get actionDefault2;

  /// No description provided for @actionDefault3.
  ///
  /// In en, this message translates to:
  /// **'Think about one word from it on the way out'**
  String get actionDefault3;

  /// No description provided for @journalTitle.
  ///
  /// In en, this message translates to:
  /// **'A note for yourself'**
  String get journalTitle;

  /// No description provided for @journalHint.
  ///
  /// In en, this message translates to:
  /// **'What do you want to remember?'**
  String get journalHint;

  /// No description provided for @leaveTitle.
  ///
  /// In en, this message translates to:
  /// **'Leave the lesson?'**
  String get leaveTitle;

  /// No description provided for @leaveBody.
  ///
  /// In en, this message translates to:
  /// **'Your place is saved. You can pick up right here.'**
  String get leaveBody;

  /// No description provided for @leaveAction.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leaveAction;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Stay'**
  String get stay;

  /// No description provided for @completeTitle.
  ///
  /// In en, this message translates to:
  /// **'Ayah {n} is with you'**
  String completeTitle(int n);

  /// No description provided for @completeAgain.
  ///
  /// In en, this message translates to:
  /// **'Refreshed'**
  String get completeAgain;

  /// No description provided for @nurGained.
  ///
  /// In en, this message translates to:
  /// **'Nur'**
  String get nurGained;

  /// No description provided for @firstReview.
  ///
  /// In en, this message translates to:
  /// **'First review {date}'**
  String firstReview(String date);

  /// No description provided for @nextReview.
  ///
  /// In en, this message translates to:
  /// **'Next review {date}'**
  String nextReview(String date);

  /// No description provided for @inDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{today} =1{tomorrow} other{in {n} days}}'**
  String inDays(int n);

  /// No description provided for @levelUp.
  ///
  /// In en, this message translates to:
  /// **'Level {n}'**
  String levelUp(int n);

  /// No description provided for @nextAyah.
  ///
  /// In en, this message translates to:
  /// **'Next ayah'**
  String get nextAyah;

  /// No description provided for @backToPath.
  ///
  /// In en, this message translates to:
  /// **'Back to the path'**
  String get backToPath;

  /// No description provided for @ruleHowTo.
  ///
  /// In en, this message translates to:
  /// **'How to say it'**
  String get ruleHowTo;

  /// No description provided for @ruleMistake.
  ///
  /// In en, this message translates to:
  /// **'Common slip'**
  String get ruleMistake;

  /// No description provided for @ruleLength.
  ///
  /// In en, this message translates to:
  /// **'Length'**
  String get ruleLength;

  /// No description provided for @ruleInAyah.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} in this ayah'**
  String ruleInAyah(int n, int m);

  /// No description provided for @ruleMore.
  ///
  /// In en, this message translates to:
  /// **'More about this colour'**
  String get ruleMore;

  /// No description provided for @badgeEarned.
  ///
  /// In en, this message translates to:
  /// **'New badge'**
  String get badgeEarned;

  /// No description provided for @navLearnHear.
  ///
  /// In en, this message translates to:
  /// **'Hear this word'**
  String get navLearnHear;

  /// No description provided for @badgeFirstAyah.
  ///
  /// In en, this message translates to:
  /// **'First ayah'**
  String get badgeFirstAyah;

  /// No description provided for @badgeFirstSurah.
  ///
  /// In en, this message translates to:
  /// **'First surah'**
  String get badgeFirstSurah;

  /// No description provided for @badgeStreak7.
  ///
  /// In en, this message translates to:
  /// **'7 days in a row'**
  String get badgeStreak7;

  /// No description provided for @badgeStreak30.
  ///
  /// In en, this message translates to:
  /// **'30 days in a row'**
  String get badgeStreak30;

  /// No description provided for @badgeAyahs100.
  ///
  /// In en, this message translates to:
  /// **'100 ayahs'**
  String get badgeAyahs100;

  /// No description provided for @badgeJuzAmma.
  ///
  /// In en, this message translates to:
  /// **'Juz\' \'Amma'**
  String get badgeJuzAmma;

  /// No description provided for @badgeFirstTest.
  ///
  /// In en, this message translates to:
  /// **'First test passed'**
  String get badgeFirstTest;

  /// No description provided for @reviewTitle.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get reviewTitle;

  /// No description provided for @reviewOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m}'**
  String reviewOf(int n, int m);

  /// No description provided for @reviewEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing to review today'**
  String get reviewEmptyTitle;

  /// No description provided for @reviewEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'What you have learned is resting. The next review is {date}.'**
  String reviewEmptyBody(String date);

  /// No description provided for @reviewEmptyNew.
  ///
  /// In en, this message translates to:
  /// **'When you learn an ayah, it comes back here just before you would forget it.'**
  String get reviewEmptyNew;

  /// No description provided for @reviewAfter.
  ///
  /// In en, this message translates to:
  /// **'After ayah {n}'**
  String reviewAfter(int n);

  /// No description provided for @reviewStart.
  ///
  /// In en, this message translates to:
  /// **'The opening of the surah'**
  String get reviewStart;

  /// No description provided for @reviewNextIn.
  ///
  /// In en, this message translates to:
  /// **'Back {date}'**
  String reviewNextIn(String date);

  /// No description provided for @reviewDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Review complete'**
  String get reviewDoneTitle;

  /// No description provided for @reviewDoneBody.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 ayah refreshed} other{{n} ayahs refreshed}}'**
  String reviewDoneBody(int n);

  /// No description provided for @reviewMore.
  ///
  /// In en, this message translates to:
  /// **'Review more'**
  String get reviewMore;

  /// No description provided for @knowTitle.
  ///
  /// In en, this message translates to:
  /// **'I know this'**
  String get knowTitle;

  /// No description provided for @knowIntro.
  ///
  /// In en, this message translates to:
  /// **'Up to ten questions. Pass, and these ayahs join your reviews as known.'**
  String get knowIntro;

  /// No description provided for @knowRule.
  ///
  /// In en, this message translates to:
  /// **'One slip in ten is fine. Only the first try counts.'**
  String get knowRule;

  /// No description provided for @knowPick.
  ///
  /// In en, this message translates to:
  /// **'Choose a part to test'**
  String get knowPick;

  /// No description provided for @knowStart.
  ///
  /// In en, this message translates to:
  /// **'Start the test'**
  String get knowStart;

  /// No description provided for @knowSkip.
  ///
  /// In en, this message translates to:
  /// **'Mark as known without a test'**
  String get knowSkip;

  /// No description provided for @knowSkipTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark without testing?'**
  String get knowSkipTitle;

  /// No description provided for @knowSkipBody.
  ///
  /// In en, this message translates to:
  /// **'These ayahs will come up for review in 3 days, so you will soon see how well they hold.'**
  String get knowSkipBody;

  /// No description provided for @knowSkipAction.
  ///
  /// In en, this message translates to:
  /// **'Mark as known'**
  String get knowSkipAction;

  /// No description provided for @qNext.
  ///
  /// In en, this message translates to:
  /// **'Which ayah comes next?'**
  String get qNext;

  /// No description provided for @qPrevious.
  ///
  /// In en, this message translates to:
  /// **'Which ayah comes before?'**
  String get qPrevious;

  /// No description provided for @qRebuild.
  ///
  /// In en, this message translates to:
  /// **'Build ayah {n}'**
  String qRebuild(int n);

  /// No description provided for @qFill.
  ///
  /// In en, this message translates to:
  /// **'Fill the gaps'**
  String get qFill;

  /// No description provided for @qOrder.
  ///
  /// In en, this message translates to:
  /// **'Put these ayahs in order'**
  String get qOrder;

  /// No description provided for @qCheck.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get qCheck;

  /// No description provided for @qRight.
  ///
  /// In en, this message translates to:
  /// **'Right'**
  String get qRight;

  /// No description provided for @qWrong.
  ///
  /// In en, this message translates to:
  /// **'Not this time'**
  String get qWrong;

  /// No description provided for @qSeeRight.
  ///
  /// In en, this message translates to:
  /// **'This is the ayah:'**
  String get qSeeRight;

  /// No description provided for @testPassed.
  ///
  /// In en, this message translates to:
  /// **'You know these'**
  String get testPassed;

  /// No description provided for @testPassedBody.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} right. Their first review is in 3 days.'**
  String testPassedBody(int n, int m);

  /// No description provided for @testMissed.
  ///
  /// In en, this message translates to:
  /// **'Almost there'**
  String get testMissed;

  /// No description provided for @testMissedBody.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} right. Nothing has changed. These are worth another look:'**
  String testMissedBody(int n, int m);

  /// No description provided for @testAgain.
  ///
  /// In en, this message translates to:
  /// **'Try new questions'**
  String get testAgain;

  /// No description provided for @testNextPart.
  ///
  /// In en, this message translates to:
  /// **'Test the next part'**
  String get testNextPart;

  /// No description provided for @leaveTest.
  ///
  /// In en, this message translates to:
  /// **'Leave the test?'**
  String get leaveTest;

  /// No description provided for @leaveTestBody.
  ///
  /// In en, this message translates to:
  /// **'This attempt will not count.'**
  String get leaveTestBody;

  /// No description provided for @readTitle.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get readTitle;

  /// No description provided for @readNow.
  ///
  /// In en, this message translates to:
  /// **'Continue reading'**
  String get readNow;

  /// No description provided for @readStartHere.
  ///
  /// In en, this message translates to:
  /// **'Begin reading'**
  String get readStartHere;

  /// No description provided for @readSearch.
  ///
  /// In en, this message translates to:
  /// **'Search the Quran'**
  String get readSearch;

  /// No description provided for @readSearchHint.
  ///
  /// In en, this message translates to:
  /// **'A word, a phrase, or 2:255'**
  String get readSearchHint;

  /// No description provided for @tabSurahs.
  ///
  /// In en, this message translates to:
  /// **'Surahs'**
  String get tabSurahs;

  /// No description provided for @tabJuz.
  ///
  /// In en, this message translates to:
  /// **'Juz\''**
  String get tabJuz;

  /// No description provided for @tabSaved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get tabSaved;

  /// No description provided for @savedEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Nothing saved yet'**
  String get savedEmptyTitle;

  /// No description provided for @savedEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Tap an ayah while reading to bookmark it or write a note.'**
  String get savedEmptyBody;

  /// No description provided for @goToPage.
  ///
  /// In en, this message translates to:
  /// **'Go to page'**
  String get goToPage;

  /// No description provided for @searchResults.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{Nothing found} =1{1 ayah} other{{n} ayahs}}'**
  String searchResults(int n);

  /// No description provided for @khatmaTitle.
  ///
  /// In en, this message translates to:
  /// **'Khatma plan'**
  String get khatmaTitle;

  /// No description provided for @khatmaStart.
  ///
  /// In en, this message translates to:
  /// **'Plan a khatma'**
  String get khatmaStart;

  /// No description provided for @khatmaBody.
  ///
  /// In en, this message translates to:
  /// **'Read the whole Quran at your own pace. Pages spread out again if a day is missed.'**
  String get khatmaBody;

  /// No description provided for @khatmaDays.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{1 day} other{{n} days}}'**
  String khatmaDays(int n);

  /// No description provided for @khatmaPerDay.
  ///
  /// In en, this message translates to:
  /// **'About {n} pages a day'**
  String khatmaPerDay(int n);

  /// No description provided for @khatmaToday.
  ///
  /// In en, this message translates to:
  /// **'Today: pages {n} to {m}'**
  String khatmaToday(int n, int m);

  /// No description provided for @khatmaTodayDone.
  ///
  /// In en, this message translates to:
  /// **'Today\'s portion is done'**
  String get khatmaTodayDone;

  /// No description provided for @khatmaProgress.
  ///
  /// In en, this message translates to:
  /// **'Page {n} of 604'**
  String khatmaProgress(int n);

  /// No description provided for @khatmaFinished.
  ///
  /// In en, this message translates to:
  /// **'Khatma complete. May it be accepted.'**
  String get khatmaFinished;

  /// No description provided for @khatmaStop.
  ///
  /// In en, this message translates to:
  /// **'End this plan'**
  String get khatmaStop;

  /// No description provided for @khatmaStopBody.
  ///
  /// In en, this message translates to:
  /// **'Your place in the Quran stays saved.'**
  String get khatmaStopBody;

  /// No description provided for @readOptions.
  ///
  /// In en, this message translates to:
  /// **'Reading options'**
  String get readOptions;

  /// No description provided for @layoutPages.
  ///
  /// In en, this message translates to:
  /// **'Pages'**
  String get layoutPages;

  /// No description provided for @layoutScroll.
  ///
  /// In en, this message translates to:
  /// **'Scroll'**
  String get layoutScroll;

  /// No description provided for @readingTheme.
  ///
  /// In en, this message translates to:
  /// **'Paper'**
  String get readingTheme;

  /// No description provided for @themeApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get themeApp;

  /// No description provided for @themeSepia.
  ///
  /// In en, this message translates to:
  /// **'Sepia'**
  String get themeSepia;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get themeSystem;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @translation.
  ///
  /// In en, this message translates to:
  /// **'Translation'**
  String get translation;

  /// No description provided for @keepAwake.
  ///
  /// In en, this message translates to:
  /// **'Keep the screen on'**
  String get keepAwake;

  /// No description provided for @playFromHere.
  ///
  /// In en, this message translates to:
  /// **'Play from here'**
  String get playFromHere;

  /// No description provided for @bookmark.
  ///
  /// In en, this message translates to:
  /// **'Bookmark'**
  String get bookmark;

  /// No description provided for @bookmarked.
  ///
  /// In en, this message translates to:
  /// **'Bookmarked'**
  String get bookmarked;

  /// No description provided for @noteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get noteLabel;

  /// No description provided for @noteHint.
  ///
  /// In en, this message translates to:
  /// **'Write something to remember'**
  String get noteHint;

  /// No description provided for @memorizeThis.
  ///
  /// In en, this message translates to:
  /// **'Memorize this'**
  String get memorizeThis;

  /// No description provided for @shareImage.
  ///
  /// In en, this message translates to:
  /// **'Share as image'**
  String get shareImage;

  /// No description provided for @reportIssue.
  ///
  /// In en, this message translates to:
  /// **'Report an issue'**
  String get reportIssue;

  /// No description provided for @commentary.
  ///
  /// In en, this message translates to:
  /// **'Commentary'**
  String get commentary;

  /// No description provided for @sleepTimer.
  ///
  /// In en, this message translates to:
  /// **'Sleep timer'**
  String get sleepTimer;

  /// No description provided for @sleepOff.
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get sleepOff;

  /// No description provided for @sleepMinutes.
  ///
  /// In en, this message translates to:
  /// **'{n} minutes'**
  String sleepMinutes(int n);

  /// No description provided for @sleepSurah.
  ///
  /// In en, this message translates to:
  /// **'End of the surah'**
  String get sleepSurah;

  /// No description provided for @sleepingIn.
  ///
  /// In en, this message translates to:
  /// **'Stops {time}'**
  String sleepingIn(String time);

  /// No description provided for @downloadSurah.
  ///
  /// In en, this message translates to:
  /// **'Download this surah'**
  String get downloadSurah;

  /// No description provided for @downloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded, plays offline'**
  String get downloaded;

  /// No description provided for @downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading {n}%'**
  String downloading(int n);

  /// No description provided for @downloadFailed.
  ///
  /// In en, this message translates to:
  /// **'The download stopped. Tap to continue.'**
  String get downloadFailed;

  /// No description provided for @removeDownload.
  ///
  /// In en, this message translates to:
  /// **'Remove the download'**
  String get removeDownload;

  /// No description provided for @chooseReciter.
  ///
  /// In en, this message translates to:
  /// **'Reciter'**
  String get chooseReciter;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @pause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// No description provided for @previousAyah.
  ///
  /// In en, this message translates to:
  /// **'Previous ayah'**
  String get previousAyah;

  /// No description provided for @nextAyahPlay.
  ///
  /// In en, this message translates to:
  /// **'Next ayah'**
  String get nextAyahPlay;

  /// No description provided for @sajdaHere.
  ///
  /// In en, this message translates to:
  /// **'Prostration ayah'**
  String get sajdaHere;

  /// No description provided for @credits.
  ///
  /// In en, this message translates to:
  /// **'Tanzil · Bayan'**
  String get credits;

  /// No description provided for @gardenTitle.
  ///
  /// In en, this message translates to:
  /// **'Garden'**
  String get gardenTitle;

  /// No description provided for @gardenEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your first tree is waiting'**
  String get gardenEmptyTitle;

  /// No description provided for @gardenEmptyBody.
  ///
  /// In en, this message translates to:
  /// **'Every ayah you learn becomes an olive on its surah\'s tree.'**
  String get gardenEmptyBody;

  /// No description provided for @orchardTitle.
  ///
  /// In en, this message translates to:
  /// **'The orchard'**
  String get orchardTitle;

  /// No description provided for @orchardCount.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =0{114 trees to grow} =1{1 tree growing} other{{n} trees growing}}'**
  String orchardCount(int n);

  /// No description provided for @masteredOf.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} mastered'**
  String masteredOf(int n, int m);

  /// No description provided for @treeHint.
  ///
  /// In en, this message translates to:
  /// **'Tap an olive to see its ayah.'**
  String get treeHint;

  /// No description provided for @growTree.
  ///
  /// In en, this message translates to:
  /// **'Tend this tree'**
  String get growTree;

  /// No description provided for @oliveEmpty.
  ///
  /// In en, this message translates to:
  /// **'Not learned yet'**
  String get oliveEmpty;

  /// No description provided for @oliveLearned.
  ///
  /// In en, this message translates to:
  /// **'Learned'**
  String get oliveLearned;

  /// No description provided for @oliveMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get oliveMastered;

  /// No description provided for @oliveNext.
  ///
  /// In en, this message translates to:
  /// **'Review {date}'**
  String oliveNext(String date);

  /// No description provided for @oliveLast.
  ///
  /// In en, this message translates to:
  /// **'Last reviewed {date}'**
  String oliveLast(String date);

  /// No description provided for @learnThis.
  ///
  /// In en, this message translates to:
  /// **'Learn this ayah'**
  String get learnThis;

  /// No description provided for @statsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your journey'**
  String get statsTitle;

  /// No description provided for @statsStreakBest.
  ///
  /// In en, this message translates to:
  /// **'Longest: {n}'**
  String statsStreakBest(int n);

  /// No description provided for @statsRest.
  ///
  /// In en, this message translates to:
  /// **'A missed day is a rest day. You have {n} left in these two weeks.'**
  String statsRest(int n);

  /// No description provided for @statsLast4.
  ///
  /// In en, this message translates to:
  /// **'The last 4 weeks'**
  String get statsLast4;

  /// No description provided for @legendDone.
  ///
  /// In en, this message translates to:
  /// **'Practised'**
  String get legendDone;

  /// No description provided for @legendRest.
  ///
  /// In en, this message translates to:
  /// **'Rest'**
  String get legendRest;

  /// No description provided for @legendExcused.
  ///
  /// In en, this message translates to:
  /// **'Excused'**
  String get legendExcused;

  /// No description provided for @excusedTitle.
  ///
  /// In en, this message translates to:
  /// **'Excused days'**
  String get excusedTitle;

  /// No description provided for @excusedBody.
  ///
  /// In en, this message translates to:
  /// **'Tap a day to excuse it. Your streak waits for you, and you never need to say why.'**
  String get excusedBody;

  /// No description provided for @excusedToday.
  ///
  /// In en, this message translates to:
  /// **'Excuse today'**
  String get excusedToday;

  /// No description provided for @statsLevel.
  ///
  /// In en, this message translates to:
  /// **'Level {n}'**
  String statsLevel(int n);

  /// No description provided for @statsToNext.
  ///
  /// In en, this message translates to:
  /// **'{n} Nur to the next level'**
  String statsToNext(int n);

  /// No description provided for @statsAyahs.
  ///
  /// In en, this message translates to:
  /// **'Ayahs learned'**
  String get statsAyahs;

  /// No description provided for @statsMastered.
  ///
  /// In en, this message translates to:
  /// **'Mastered'**
  String get statsMastered;

  /// No description provided for @statsSurahs.
  ///
  /// In en, this message translates to:
  /// **'Surahs complete'**
  String get statsSurahs;

  /// No description provided for @statsPages.
  ///
  /// In en, this message translates to:
  /// **'Pages read'**
  String get statsPages;

  /// No description provided for @badgesTitle.
  ///
  /// In en, this message translates to:
  /// **'Milestones'**
  String get badgesTitle;

  /// No description provided for @badgeOn.
  ///
  /// In en, this message translates to:
  /// **'{date}'**
  String badgeOn(String date);

  /// No description provided for @academyTitle.
  ///
  /// In en, this message translates to:
  /// **'Tajweed'**
  String get academyTitle;

  /// No description provided for @academyIntro.
  ///
  /// In en, this message translates to:
  /// **'Eight colours show how to recite. Choose one to learn it and try a short quiz.'**
  String get academyIntro;

  /// No description provided for @academyNote.
  ///
  /// In en, this message translates to:
  /// **'Colours follow the Madinah tajweed mushaf legend.'**
  String get academyNote;

  /// No description provided for @academyExamples.
  ///
  /// In en, this message translates to:
  /// **'In the Quran'**
  String get academyExamples;

  /// No description provided for @academyNoExamples.
  ///
  /// In en, this message translates to:
  /// **'The source text marks no verse with this rule, so there are no examples to show.'**
  String get academyNoExamples;

  /// No description provided for @academyQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quick quiz'**
  String get academyQuiz;

  /// No description provided for @academyQuestion.
  ///
  /// In en, this message translates to:
  /// **'Which rule applies to the highlighted letters?'**
  String get academyQuestion;

  /// No description provided for @academyWrong.
  ///
  /// In en, this message translates to:
  /// **'It is: {name}'**
  String academyWrong(String name);

  /// No description provided for @academyScore.
  ///
  /// In en, this message translates to:
  /// **'{n} of {m} right'**
  String academyScore(int n, int m);

  /// No description provided for @academyAgain.
  ///
  /// In en, this message translates to:
  /// **'Another round'**
  String get academyAgain;

  /// No description provided for @qalLetters.
  ///
  /// In en, this message translates to:
  /// **'The five echo letters'**
  String get qalLetters;

  /// No description provided for @qalLettersBody.
  ///
  /// In en, this message translates to:
  /// **'Qaf, Ta (the heavy one), Ba, Jim and Dal. Remember them as “qutbu jad”.'**
  String get qalLettersBody;

  /// No description provided for @qalLevels.
  ///
  /// In en, this message translates to:
  /// **'Three strengths'**
  String get qalLevels;

  /// No description provided for @qalLevelsBody.
  ///
  /// In en, this message translates to:
  /// **'Minor: inside a word or phrase, a light echo. Middle: when you stop on the letter with no shaddah, a clear echo. Major: when you stop on a letter that has a shaddah, the strongest echo.'**
  String get qalLevelsBody;

  /// No description provided for @qalHow.
  ///
  /// In en, this message translates to:
  /// **'How to do it'**
  String get qalHow;

  /// No description provided for @qalHowBody.
  ///
  /// In en, this message translates to:
  /// **'Close the letter fully, then release it with a small bounce of sound. Do not add a vowel; the echo is a spring, not an “a” or “e”.'**
  String get qalHowBody;

  /// No description provided for @qalQuiz.
  ///
  /// In en, this message translates to:
  /// **'Does this letter echo?'**
  String get qalQuiz;

  /// No description provided for @qalYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, it echoes'**
  String get qalYes;

  /// No description provided for @qalNo.
  ///
  /// In en, this message translates to:
  /// **'No, it has a vowel'**
  String get qalNo;

  /// No description provided for @qalNote.
  ///
  /// In en, this message translates to:
  /// **'Only echoes marked in the source text are counted as qalqalah here.'**
  String get qalNote;

  /// No description provided for @moreTitle.
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get moreTitle;

  /// No description provided for @moreWorship.
  ///
  /// In en, this message translates to:
  /// **'Every day'**
  String get moreWorship;

  /// No description provided for @moreLearn.
  ///
  /// In en, this message translates to:
  /// **'Your learning'**
  String get moreLearn;

  /// No description provided for @moreApp.
  ///
  /// In en, this message translates to:
  /// **'The app'**
  String get moreApp;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @aboutBayan.
  ///
  /// In en, this message translates to:
  /// **'About Bayan'**
  String get aboutBayan;

  /// No description provided for @reminders.
  ///
  /// In en, this message translates to:
  /// **'Reminders'**
  String get reminders;

  /// No description provided for @prayerSettings.
  ///
  /// In en, this message translates to:
  /// **'Prayer times and place'**
  String get prayerSettings;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @dailyGoalSetting.
  ///
  /// In en, this message translates to:
  /// **'Daily goal'**
  String get dailyGoalSetting;

  /// No description provided for @dailyGoalHelp.
  ///
  /// In en, this message translates to:
  /// **'Lessons, reviews or pages read'**
  String get dailyGoalHelp;

  /// No description provided for @recitation.
  ///
  /// In en, this message translates to:
  /// **'Recitation'**
  String get recitation;

  /// No description provided for @tajweedUnderline.
  ///
  /// In en, this message translates to:
  /// **'Underline as well as colour'**
  String get tajweedUnderline;

  /// No description provided for @soundsTitle.
  ///
  /// In en, this message translates to:
  /// **'Sounds and touch'**
  String get soundsTitle;

  /// No description provided for @soundsOn.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get soundsOn;

  /// No description provided for @soundsNote.
  ///
  /// In en, this message translates to:
  /// **'Always silent while a recitation plays.'**
  String get soundsNote;

  /// No description provided for @volume.
  ///
  /// In en, this message translates to:
  /// **'Volume'**
  String get volume;

  /// No description provided for @hapticsOn.
  ///
  /// In en, this message translates to:
  /// **'Vibration'**
  String get hapticsOn;

  /// No description provided for @dataTitle.
  ///
  /// In en, this message translates to:
  /// **'Your data'**
  String get dataTitle;

  /// No description provided for @dataNote.
  ///
  /// In en, this message translates to:
  /// **'Everything stays on this device.'**
  String get dataNote;

  /// No description provided for @exportData.
  ///
  /// In en, this message translates to:
  /// **'Save a copy'**
  String get exportData;

  /// No description provided for @exportNote.
  ///
  /// In en, this message translates to:
  /// **'A file with your progress. Your place is not included.'**
  String get exportNote;

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Restore a copy'**
  String get importData;

  /// No description provided for @importNote.
  ///
  /// In en, this message translates to:
  /// **'From this app or the Bayan website.'**
  String get importNote;

  /// No description provided for @importTitle.
  ///
  /// In en, this message translates to:
  /// **'Replace what is here?'**
  String get importTitle;

  /// No description provided for @importBody.
  ///
  /// In en, this message translates to:
  /// **'The file has {n} ayahs. Your current progress on this device will be replaced.'**
  String importBody(int n);

  /// No description provided for @importAction.
  ///
  /// In en, this message translates to:
  /// **'Replace'**
  String get importAction;

  /// No description provided for @importDone.
  ///
  /// In en, this message translates to:
  /// **'Your progress is restored'**
  String get importDone;

  /// No description provided for @importNotBayan.
  ///
  /// In en, this message translates to:
  /// **'This is not a Bayan file. Nothing was changed.'**
  String get importNotBayan;

  /// No description provided for @importNewer.
  ///
  /// In en, this message translates to:
  /// **'This file comes from a newer version of Bayan. Update the app, then try again. Nothing was changed.'**
  String get importNewer;

  /// No description provided for @importDamaged.
  ///
  /// In en, this message translates to:
  /// **'This file is damaged. Nothing was changed.'**
  String get importDamaged;

  /// No description provided for @resetData.
  ///
  /// In en, this message translates to:
  /// **'Erase my progress'**
  String get resetData;

  /// No description provided for @resetTitle.
  ///
  /// In en, this message translates to:
  /// **'Erase everything you have learned here?'**
  String get resetTitle;

  /// No description provided for @resetBody.
  ///
  /// In en, this message translates to:
  /// **'Lessons, reviews, notes and history are removed from this device. This cannot be undone. Save a copy first if you may want it back.'**
  String get resetBody;

  /// No description provided for @resetDone.
  ///
  /// In en, this message translates to:
  /// **'Progress erased'**
  String get resetDone;

  /// No description provided for @damagedNotice.
  ///
  /// In en, this message translates to:
  /// **'Your saved data could not be read. It was set aside safely, and the app started fresh.'**
  String get damagedNotice;

  /// No description provided for @versionLabel.
  ///
  /// In en, this message translates to:
  /// **'Version {v}'**
  String versionLabel(String v);

  /// No description provided for @aboutIntro.
  ///
  /// In en, this message translates to:
  /// **'Bayan helps you memorize the Quran through meaning, listening and gentle repetition.'**
  String get aboutIntro;

  /// No description provided for @aboutMethod.
  ///
  /// In en, this message translates to:
  /// **'The method'**
  String get aboutMethod;

  /// No description provided for @aboutStep1.
  ///
  /// In en, this message translates to:
  /// **'Understand: read the meaning and meet each word with its root.'**
  String get aboutStep1;

  /// No description provided for @aboutStep2.
  ///
  /// In en, this message translates to:
  /// **'Order: rebuild the ayah word by word.'**
  String get aboutStep2;

  /// No description provided for @aboutStep3.
  ///
  /// In en, this message translates to:
  /// **'Remember: recite as more and more of it disappears.'**
  String get aboutStep3;

  /// No description provided for @aboutStep4.
  ///
  /// In en, this message translates to:
  /// **'Listen: repeat after a reciter at your own speed.'**
  String get aboutStep4;

  /// No description provided for @aboutStep5.
  ///
  /// In en, this message translates to:
  /// **'Live it: choose a prayer to recite it in and one small act.'**
  String get aboutStep5;

  /// No description provided for @aboutReview.
  ///
  /// In en, this message translates to:
  /// **'An ayah returns after 2, 7, 14 and 30 days, then at longer gaps. You recite and judge yourself; the app never scores your voice.'**
  String get aboutReview;

  /// No description provided for @aboutAiTitle.
  ///
  /// In en, this message translates to:
  /// **'About the commentary'**
  String get aboutAiTitle;

  /// No description provided for @aboutAi.
  ///
  /// In en, this message translates to:
  /// **'Commentary is written with AI from published tafsirs, which each card names. It has not been reviewed by scholars. Take questions of belief and practice to a qualified teacher.'**
  String get aboutAi;

  /// No description provided for @aboutPrivacy.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get aboutPrivacy;

  /// No description provided for @aboutPrivacyBody.
  ///
  /// In en, this message translates to:
  /// **'No account, no ads, no tracking. Your progress and your location stay on this phone. The app goes online only to play or download recitation, to check for new commentary, and to send a report you write.'**
  String get aboutPrivacyBody;

  /// No description provided for @aboutSources.
  ///
  /// In en, this message translates to:
  /// **'Sources and thanks'**
  String get aboutSources;

  /// No description provided for @aboutLicences.
  ///
  /// In en, this message translates to:
  /// **'Open source licences'**
  String get aboutLicences;

  /// No description provided for @aboutTeacher.
  ///
  /// In en, this message translates to:
  /// **'Ask a qualified teacher to hear your recitation.'**
  String get aboutTeacher;

  /// No description provided for @srcText.
  ///
  /// In en, this message translates to:
  /// **'Quran text (Uthmani), unmodified'**
  String get srcText;

  /// No description provided for @srcTajweed.
  ///
  /// In en, this message translates to:
  /// **'Tajweed marks'**
  String get srcTajweed;

  /// No description provided for @srcRoots.
  ///
  /// In en, this message translates to:
  /// **'Roots and base forms'**
  String get srcRoots;

  /// No description provided for @srcTranslation.
  ///
  /// In en, this message translates to:
  /// **'Translation, word meanings, word timings'**
  String get srcTranslation;

  /// No description provided for @srcAudio.
  ///
  /// In en, this message translates to:
  /// **'Recitations'**
  String get srcAudio;

  /// No description provided for @srcCities.
  ///
  /// In en, this message translates to:
  /// **'Cities'**
  String get srcCities;

  /// No description provided for @srcFonts.
  ///
  /// In en, this message translates to:
  /// **'Typefaces'**
  String get srcFonts;

  /// No description provided for @placeTitle.
  ///
  /// In en, this message translates to:
  /// **'Your place'**
  String get placeTitle;

  /// No description provided for @placeWhy.
  ///
  /// In en, this message translates to:
  /// **'Prayer times are worked out on your phone. Your location never leaves it.'**
  String get placeWhy;

  /// No description provided for @placeUse.
  ///
  /// In en, this message translates to:
  /// **'Use my location'**
  String get placeUse;

  /// No description provided for @placeSearch.
  ///
  /// In en, this message translates to:
  /// **'Search for a city'**
  String get placeSearch;

  /// No description provided for @placeNone.
  ///
  /// In en, this message translates to:
  /// **'No city found. Try a larger one nearby.'**
  String get placeNone;

  /// No description provided for @placeDenied.
  ///
  /// In en, this message translates to:
  /// **'Location is off for Bayan. You can search for your city instead.'**
  String get placeDenied;

  /// No description provided for @placeOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open settings'**
  String get placeOpenSettings;

  /// No description provided for @placeFailed.
  ///
  /// In en, this message translates to:
  /// **'Your location could not be found. Search for your city instead.'**
  String get placeFailed;

  /// No description provided for @placeSet.
  ///
  /// In en, this message translates to:
  /// **'Prayer times are set for {place}'**
  String placeSet(String place);

  /// No description provided for @wMemTitle.
  ///
  /// In en, this message translates to:
  /// **'Assalamu alaikum'**
  String get wMemTitle;

  /// No description provided for @wMemBody.
  ///
  /// In en, this message translates to:
  /// **'Bayan is a quiet place to memorize the Quran, understand it and live with it.'**
  String get wMemBody;

  /// No description provided for @wBegin.
  ///
  /// In en, this message translates to:
  /// **'Begin'**
  String get wBegin;

  /// No description provided for @wGoalTitle.
  ///
  /// In en, this message translates to:
  /// **'What brings you here?'**
  String get wGoalTitle;

  /// No description provided for @wGoalMem.
  ///
  /// In en, this message translates to:
  /// **'Memorize'**
  String get wGoalMem;

  /// No description provided for @wGoalMemBody.
  ///
  /// In en, this message translates to:
  /// **'A few words at a time, kept with gentle reviews'**
  String get wGoalMemBody;

  /// No description provided for @wGoalRead.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get wGoalRead;

  /// No description provided for @wGoalReadBody.
  ///
  /// In en, this message translates to:
  /// **'A daily portion, at your own pace'**
  String get wGoalReadBody;

  /// No description provided for @wGoalBoth.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get wGoalBoth;

  /// No description provided for @wGoalBothBody.
  ///
  /// In en, this message translates to:
  /// **'Learn a little, read a little'**
  String get wGoalBothBody;

  /// No description provided for @wDailyTitle.
  ///
  /// In en, this message translates to:
  /// **'How much each day?'**
  String get wDailyTitle;

  /// No description provided for @wDailyBody.
  ///
  /// In en, this message translates to:
  /// **'Small and steady lasts. You can change this at any time.'**
  String get wDailyBody;

  /// No description provided for @wDailyUnit.
  ///
  /// In en, this message translates to:
  /// **'{n, plural, =1{lesson, review or page} other{lessons, reviews or pages}}'**
  String wDailyUnit(int n);

  /// No description provided for @wPlaceTitle.
  ///
  /// In en, this message translates to:
  /// **'Where do you pray?'**
  String get wPlaceTitle;

  /// No description provided for @wMethod.
  ///
  /// In en, this message translates to:
  /// **'Method: {name}'**
  String wMethod(String name);

  /// No description provided for @wChange.
  ///
  /// In en, this message translates to:
  /// **'Change'**
  String get wChange;

  /// No description provided for @wReadyTitle.
  ///
  /// In en, this message translates to:
  /// **'Your grove is ready'**
  String get wReadyTitle;

  /// No description provided for @wReadyBody.
  ///
  /// In en, this message translates to:
  /// **'Every ayah you learn grows as an olive on its surah\'s tree.'**
  String get wReadyBody;

  /// No description provided for @wFirst.
  ///
  /// In en, this message translates to:
  /// **'Start with Al-Fatihah'**
  String get wFirst;

  /// No description provided for @wLook.
  ///
  /// In en, this message translates to:
  /// **'Look around first'**
  String get wLook;

  /// No description provided for @wRead.
  ///
  /// In en, this message translates to:
  /// **'Open the Quran'**
  String get wRead;

  /// No description provided for @calcMethod.
  ///
  /// In en, this message translates to:
  /// **'Calculation method'**
  String get calcMethod;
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
