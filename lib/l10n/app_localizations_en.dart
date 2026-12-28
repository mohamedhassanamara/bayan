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
  String get goalLabel => 'Today\'s goal';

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

  @override
  String get stageMeaning => 'Meaning';

  @override
  String get stageOrder => 'Order';

  @override
  String get stageMemory => 'Memory';

  @override
  String get stageListen => 'Listen';

  @override
  String get stageLive => 'Live it';

  @override
  String stageOf(int n, int m, String name) {
    return 'Step $n of $m: $name';
  }

  @override
  String get listenAyah => 'Listen to this ayah';

  @override
  String get stopListening => 'Stop';

  @override
  String get tajweedColours => 'Tajweed colours';

  @override
  String get wordByWord => 'Word by word';

  @override
  String get root => 'Root';

  @override
  String get lemma => 'Base form';

  @override
  String get meaningLabel => 'Meaning';

  @override
  String get noRoot => 'No root recorded';

  @override
  String get reportIt => 'Report it';

  @override
  String get sourcesLabel => 'Sources';

  @override
  String get toOrder => 'Put it in order';

  @override
  String get toMemory => 'On to memory';

  @override
  String get toListen => 'On to listening';

  @override
  String get toLive => 'Last step';

  @override
  String get finishLesson => 'Finish the lesson';

  @override
  String get scrambleTitle => 'Build the ayah';

  @override
  String get scrambleHelp => 'Tap the words in order, or drag them.';

  @override
  String roundOf(int n, int m) {
    return 'Section $n of $m';
  }

  @override
  String get hint => 'Hint';

  @override
  String get clear => 'Clear';

  @override
  String get notThatOne => 'Not that one yet';

  @override
  String get wellOrdered => 'In order';

  @override
  String get nextSection => 'Next section';

  @override
  String get fadingTitle => 'Fill what is missing';

  @override
  String get fadingHelp => 'Tap a word to fill the marked space.';

  @override
  String get fadingAll => 'Recite it from memory';

  @override
  String get fadingAllHelp => 'Say the whole ayah aloud, then look.';

  @override
  String hiddenPercent(int n) {
    return '$n% hidden';
  }

  @override
  String get showAyah => 'Show the ayah';

  @override
  String get howWasIt => 'How did it go?';

  @override
  String get rateGood => 'Smooth';

  @override
  String get rateHesitant => 'Hesitant';

  @override
  String get rateMissed => 'Not yet';

  @override
  String get levelAgain => 'Again';

  @override
  String get levelNext => 'Hide more';

  @override
  String get levelBack => 'One step back';

  @override
  String get listenTitle => 'Listen and repeat';

  @override
  String get speed => 'Speed';

  @override
  String get repeats => 'Repeats';

  @override
  String get pauseBetween => 'Pause to repeat after';

  @override
  String get pauseNone => 'None';

  @override
  String get endless => 'Endless';

  @override
  String get reciter => 'Reciter';

  @override
  String get loopWords => 'Loop some words';

  @override
  String get loopPickFirst => 'Tap the first word';

  @override
  String get loopPickLast => 'Now the last word';

  @override
  String get loopOn => 'Looping';

  @override
  String get loopStop => 'Stop loop';

  @override
  String get noTimings =>
      'This reciter has no word timing here, so words are not followed.';

  @override
  String get audioFailed =>
      'The recitation could not load. Check your connection.';

  @override
  String repeatCount(int n, int m) {
    return '$n of $m';
  }

  @override
  String get yourTurn => 'Your turn';

  @override
  String get recordTitle => 'Hear yourself';

  @override
  String get recordHelp =>
      'Record, then compare by ear. Nothing is scored or kept.';

  @override
  String get recordStart => 'Record';

  @override
  String get recordStop => 'Stop recording';

  @override
  String get recordPlay => 'Play mine';

  @override
  String get micDenied =>
      'The microphone is off for Bayan. You can allow it in the phone\'s settings.';

  @override
  String get liveTitle => 'Take it with you';

  @override
  String get prayerAnchorTitle => 'Recite it in a prayer';

  @override
  String get prayerAnchorHelp => 'Choose the prayer you will recite it in.';

  @override
  String get journalTitle => 'A note for yourself (optional)';

  @override
  String get journalHint => 'What do you want to remember?';

  @override
  String get leaveTitle => 'Leave the lesson?';

  @override
  String get leaveBody => 'Your place is saved. You can pick up right here.';

  @override
  String get leaveAction => 'Leave';

  @override
  String get stay => 'Stay';

  @override
  String completeTitle(int n) {
    return 'Ayah $n is with you';
  }

  @override
  String get completeAgain => 'Refreshed';

  @override
  String get nurGained => 'Nur';

  @override
  String firstReview(String date) {
    return 'First review $date';
  }

  @override
  String nextReview(String date) {
    return 'Next review $date';
  }

  @override
  String inDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'in $n days',
      one: 'tomorrow',
      zero: 'today',
    );
    return '$_temp0';
  }

  @override
  String levelUp(int n) {
    return 'Level $n';
  }

  @override
  String get nextAyah => 'Next ayah';

  @override
  String get backToPath => 'Back to the path';

  @override
  String get ruleLength => 'Length';

  @override
  String ruleInAyah(int n, int m) {
    return '$n of $m in this ayah';
  }

  @override
  String get ruleMore => 'More about this colour';

  @override
  String get badgeEarned => 'New badge';

  @override
  String get navLearnHear => 'Hear this word';

  @override
  String get badgeFirstAyah => 'First ayah';

  @override
  String get badgeFirstSurah => 'First surah';

  @override
  String get badgeStreak7 => '7 days in a row';

  @override
  String get badgeStreak30 => '30 days in a row';

  @override
  String get badgeAyahs100 => '100 ayahs';

  @override
  String get badgeJuzAmma => 'Juz\' \'Amma';

  @override
  String get badgeFirstTest => 'First test passed';

  @override
  String get reviewTitle => 'Review';

  @override
  String reviewOf(int n, int m) {
    return '$n of $m';
  }

  @override
  String get reviewEmptyTitle => 'Nothing to review today';

  @override
  String reviewEmptyBody(String date) {
    return 'What you have learned is resting. The next review is $date.';
  }

  @override
  String get reviewEmptyNew =>
      'When you learn an ayah, it comes back here just before you would forget it.';

  @override
  String reviewAfter(int n) {
    return 'After ayah $n';
  }

  @override
  String get reviewStart => 'The opening of the surah';

  @override
  String reviewNextIn(String date) {
    return 'Back $date';
  }

  @override
  String get reviewDoneTitle => 'Review complete';

  @override
  String reviewDoneBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ayahs refreshed',
      one: '1 ayah refreshed',
    );
    return '$_temp0';
  }

  @override
  String get reviewMore => 'Review more';

  @override
  String get knowTitle => 'I know this';

  @override
  String get knowIntro =>
      'Up to ten questions. Pass, and these ayahs join your reviews as known.';

  @override
  String get knowRule => 'One slip in ten is fine. Only the first try counts.';

  @override
  String get knowPick => 'Choose a part to test';

  @override
  String get knowStart => 'Start the test';

  @override
  String get knowSkip => 'Mark as known without a test';

  @override
  String get knowSkipTitle => 'Mark without testing?';

  @override
  String get knowSkipBody =>
      'These ayahs will come up for review in 3 days, so you will soon see how well they hold.';

  @override
  String get knowSkipAction => 'Mark as known';

  @override
  String get qNext => 'Which ayah comes next?';

  @override
  String get qPrevious => 'Which ayah comes before?';

  @override
  String qRebuild(int n) {
    return 'Build ayah $n';
  }

  @override
  String get qFill => 'Fill the gaps';

  @override
  String get qOrder => 'Put these ayahs in order';

  @override
  String get qCheck => 'Check';

  @override
  String get qRight => 'Right';

  @override
  String get qWrong => 'Not this time';

  @override
  String get qSeeRight => 'This is the ayah:';

  @override
  String get testPassed => 'You know these';

  @override
  String testPassedBody(int n, int m) {
    return '$n of $m right. Their first review is in 3 days.';
  }

  @override
  String get testMissed => 'Almost there';

  @override
  String testMissedBody(int n, int m) {
    return '$n of $m right. Nothing has changed. These are worth another look:';
  }

  @override
  String get testAgain => 'Try new questions';

  @override
  String get testNextPart => 'Test the next part';

  @override
  String get leaveTest => 'Leave the test?';

  @override
  String get leaveTestBody => 'This attempt will not count.';

  @override
  String get readTitle => 'Read';

  @override
  String get readNow => 'Continue reading';

  @override
  String get readStartHere => 'Begin reading';

  @override
  String get readSearch => 'Search the Quran';

  @override
  String get readSearchHint => 'A word, a phrase, or 2:255';

  @override
  String get tabSurahs => 'Surahs';

  @override
  String get tabJuz => 'Juz\'';

  @override
  String get tabSaved => 'Saved';

  @override
  String get savedEmptyTitle => 'Nothing saved yet';

  @override
  String get savedEmptyBody =>
      'Tap an ayah while reading to bookmark it or write a note.';

  @override
  String get goToPage => 'Go to page';

  @override
  String searchResults(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ayahs',
      one: '1 ayah',
      zero: 'Nothing found',
    );
    return '$_temp0';
  }

  @override
  String get khatmaTitle => 'Khatma plan';

  @override
  String get khatmaStart => 'Plan a khatma';

  @override
  String get khatmaBody =>
      'Read the whole Quran at your own pace. Pages spread out again if a day is missed.';

  @override
  String khatmaDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String khatmaPerDay(int n) {
    return 'About $n pages a day';
  }

  @override
  String khatmaToday(int n, int m) {
    return 'Today: pages $n to $m';
  }

  @override
  String get khatmaTodayDone => 'Today\'s portion is done';

  @override
  String khatmaProgress(int n) {
    return 'Page $n of 604';
  }

  @override
  String get khatmaFinished => 'Khatma complete.';

  @override
  String get khatmaStop => 'End this plan';

  @override
  String get khatmaStopBody => 'Your place in the Quran stays saved.';

  @override
  String get readOptions => 'Reading options';

  @override
  String get layoutAyah => 'Ayah by ayah';

  @override
  String get ayahActions => 'Bookmark, note or share';

  @override
  String ayahOf(int n, int m) {
    return '$n of $m';
  }

  @override
  String get layoutPages => 'Pages';

  @override
  String get layoutScroll => 'Scroll';

  @override
  String get readingTheme => 'Paper';

  @override
  String get themeApp => 'App';

  @override
  String get themeSepia => 'Sepia';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeLight => 'Light';

  @override
  String get themeSystem => 'Phone';

  @override
  String get textSize => 'Text size';

  @override
  String get translation => 'Translation';

  @override
  String get keepAwake => 'Keep the screen on';

  @override
  String get playFromHere => 'Play from here';

  @override
  String get bookmark => 'Bookmark';

  @override
  String get bookmarked => 'Bookmarked';

  @override
  String get noteLabel => 'Note';

  @override
  String get noteHint => 'Write something to remember';

  @override
  String get memorizeThis => 'Memorize this';

  @override
  String get shareImage => 'Share as image';

  @override
  String get reportIssue => 'Report an issue';

  @override
  String get sleepTimer => 'Sleep timer';

  @override
  String get sleepOff => 'Off';

  @override
  String sleepMinutes(int n) {
    return '$n minutes';
  }

  @override
  String get sleepSurah => 'End of the surah';

  @override
  String sleepingIn(String time) {
    return 'Stops $time';
  }

  @override
  String get downloadSurah => 'Download this surah';

  @override
  String get downloaded => 'Downloaded, plays offline';

  @override
  String downloading(int n) {
    return 'Downloading $n%';
  }

  @override
  String get downloadFailed => 'The download stopped. Tap to continue.';

  @override
  String get removeDownload => 'Remove the download';

  @override
  String get chooseReciter => 'Reciter';

  @override
  String get play => 'Play';

  @override
  String get pause => 'Pause';

  @override
  String get previousAyah => 'Previous ayah';

  @override
  String get nextAyahPlay => 'Next ayah';

  @override
  String get sajdaHere => 'Prostration ayah';

  @override
  String get credits => 'Tanzil · Bayan';

  @override
  String get gardenTitle => 'Garden';

  @override
  String get gardenEmptyTitle => 'Your first tree is waiting';

  @override
  String get gardenEmptyBody =>
      'Every ayah you learn becomes an olive on its surah\'s tree.';

  @override
  String get orchardTitle => 'The orchard';

  @override
  String orchardCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n trees growing',
      one: '1 tree growing',
      zero: '114 trees to grow',
    );
    return '$_temp0';
  }

  @override
  String masteredOf(int n, int m) {
    return '$n of $m mastered';
  }

  @override
  String get treeHint => 'Tap an olive to see its ayah.';

  @override
  String get growTree => 'Tend this tree';

  @override
  String get oliveEmpty => 'Not learned yet';

  @override
  String get oliveLearned => 'Learned';

  @override
  String get oliveMastered => 'Mastered';

  @override
  String oliveNext(String date) {
    return 'Review $date';
  }

  @override
  String oliveLast(String date) {
    return 'Last reviewed $date';
  }

  @override
  String get learnThis => 'Learn this ayah';

  @override
  String get statsTitle => 'Your journey';

  @override
  String statsStreakBest(int n) {
    return 'Longest: $n';
  }

  @override
  String statsRest(int n) {
    return 'A missed day is a rest day. You have $n left in these two weeks.';
  }

  @override
  String get statsLast4 => 'The last 4 weeks';

  @override
  String get legendDone => 'Practised';

  @override
  String get legendRest => 'Rest';

  @override
  String get legendExcused => 'Excused';

  @override
  String get excusedTitle => 'Excused days';

  @override
  String get excusedBody =>
      'Tap a day to excuse it. Your streak waits for you, and you never need to say why.';

  @override
  String get excusedToday => 'Excuse today';

  @override
  String statsLevel(int n) {
    return 'Level $n';
  }

  @override
  String statsToNext(int n) {
    return '$n Nur to the next level';
  }

  @override
  String get statsAyahs => 'Ayahs learned';

  @override
  String get statsMastered => 'Mastered';

  @override
  String get statsSurahs => 'Surahs complete';

  @override
  String get statsPages => 'Pages read';

  @override
  String get badgesTitle => 'Milestones';

  @override
  String badgeOn(String date) {
    return '$date';
  }

  @override
  String get academyTitle => 'Tajweed';

  @override
  String get academyIntro =>
      'Eight colours show how to recite. Choose one to learn it and try a short quiz.';

  @override
  String get academyNote => 'Colours follow the Madinah tajweed mushaf legend.';

  @override
  String get academyExamples => 'In the Quran';

  @override
  String get academyNoExamples =>
      'The source text marks no verse with this rule, so there are no examples to show.';

  @override
  String get academyQuiz => 'Quick quiz';

  @override
  String get academyQuestion =>
      'Which rule applies to the highlighted letters?';

  @override
  String academyWrong(String name) {
    return 'It is: $name';
  }

  @override
  String academyScore(int n, int m) {
    return '$n of $m right';
  }

  @override
  String get academyAgain => 'Another round';

  @override
  String get qalQuiz => 'Does this letter echo?';

  @override
  String get qalYes => 'Yes, it echoes';

  @override
  String get qalNo => 'No, it has a vowel';

  @override
  String get qalNote =>
      'Only echoes marked in the source text are counted as qalqalah here.';

  @override
  String get moreTitle => 'More';

  @override
  String get moreWorship => 'Every day';

  @override
  String get moreLearn => 'Your learning';

  @override
  String get moreApp => 'The app';

  @override
  String get settings => 'Settings';

  @override
  String get aboutBayan => 'About Bayan';

  @override
  String get reminders => 'Reminders';

  @override
  String get prayerSettings => 'Prayer times and place';

  @override
  String get language => 'Language';

  @override
  String get appearance => 'Appearance';

  @override
  String get dailyGoalSetting => 'Daily goal';

  @override
  String get dailyGoalHelp => 'Lessons, reviews or pages read';

  @override
  String get recitation => 'Recitation';

  @override
  String get tajweedUnderline => 'Underline as well as colour';

  @override
  String get soundsTitle => 'Sounds and touch';

  @override
  String get soundsOn => 'Sounds';

  @override
  String get soundsNote => 'Always silent while a recitation plays.';

  @override
  String get volume => 'Volume';

  @override
  String get hapticsOn => 'Vibration';

  @override
  String get dataTitle => 'Your data';

  @override
  String get dataNote => 'Everything stays on this device.';

  @override
  String get exportData => 'Save a copy';

  @override
  String get exportNote =>
      'A file with your progress. Your place is not included.';

  @override
  String get importData => 'Restore a copy';

  @override
  String get importNote => 'From this app or the Bayan website.';

  @override
  String get importTitle => 'Replace what is here?';

  @override
  String importBody(int n) {
    return 'The file has $n ayahs. Your current progress on this device will be replaced.';
  }

  @override
  String get importAction => 'Replace';

  @override
  String get importDone => 'Your progress is restored';

  @override
  String get importNotBayan => 'This is not a Bayan file. Nothing was changed.';

  @override
  String get importNewer =>
      'This file comes from a newer version of Bayan. Update the app, then try again. Nothing was changed.';

  @override
  String get importDamaged => 'This file is damaged. Nothing was changed.';

  @override
  String get resetData => 'Erase my progress';

  @override
  String get resetTitle => 'Erase everything you have learned here?';

  @override
  String get resetBody =>
      'Lessons, reviews, notes and history are removed from this device. This cannot be undone. Save a copy first if you may want it back.';

  @override
  String get resetDone => 'Progress erased';

  @override
  String get damagedNotice =>
      'Your saved data could not be read. It was set aside safely, and the app started fresh.';

  @override
  String versionLabel(String v) {
    return 'Version $v';
  }

  @override
  String get aboutIntro =>
      'Bayan helps you memorize the Quran through meaning, listening and gentle repetition.';

  @override
  String get aboutMethod => 'The method';

  @override
  String get aboutStep1 =>
      'Understand: listen, read the published meaning and meet each word.';

  @override
  String get aboutStep2 => 'Order: rebuild the ayah word by word.';

  @override
  String get aboutStep3 =>
      'Remember: recite as more and more of it disappears.';

  @override
  String get aboutStep4 => 'Listen: repeat after a reciter at your own speed.';

  @override
  String get aboutStep5 =>
      'Live it: choose a prayer to recite it in, and write a note if you like.';

  @override
  String get aboutReview =>
      'An ayah returns after 2, 7, 14 and 30 days, then at longer gaps. You recite and judge yourself; the app never scores your voice.';

  @override
  String get aboutPrivacy => 'Privacy';

  @override
  String get aboutPrivacyBody =>
      'No account, no ads, no tracking. Your progress and your location stay on this phone. The app goes online only to play or download recitation, to download a tafsir you choose, to check for updated texts, and to send a report you write.';

  @override
  String get aboutSources => 'Sources and thanks';

  @override
  String get aboutLicences => 'Open source licences';

  @override
  String get aboutTeacher => 'Ask a qualified teacher to hear your recitation.';

  @override
  String get srcText => 'Quran text (Uthmani), unmodified';

  @override
  String get srcTajweed => 'Tajweed marks';

  @override
  String get srcRoots => 'Roots and base forms';

  @override
  String get srcTranslation => 'Translation, word meanings, word timings';

  @override
  String get srcAudio => 'Recitations';

  @override
  String get srcCities => 'Cities';

  @override
  String get srcFonts => 'Typefaces';

  @override
  String get placeTitle => 'Your place';

  @override
  String get placeWhy =>
      'Prayer times are worked out on your phone. Your location never leaves it.';

  @override
  String get placeUse => 'Use my location';

  @override
  String get placeSearch => 'Search for a city';

  @override
  String get placeNone => 'No city found. Try a larger one nearby.';

  @override
  String get placeDenied =>
      'Location is off for Bayan. You can search for your city instead.';

  @override
  String get placeOpenSettings => 'Open settings';

  @override
  String get placeFailed =>
      'Your location could not be found. Search for your city instead.';

  @override
  String placeSet(String place) {
    return 'Prayer times are set for $place';
  }

  @override
  String get wMemTitle => 'Assalamu alaikum';

  @override
  String get wMemBody =>
      'Bayan is a quiet place to memorize the Quran, understand it and live with it.';

  @override
  String get wBegin => 'Begin';

  @override
  String get wGoalTitle => 'What brings you here?';

  @override
  String get wGoalMem => 'Memorize';

  @override
  String get wGoalMemBody => 'A few words at a time, kept with gentle reviews';

  @override
  String get wGoalRead => 'Read';

  @override
  String get wGoalReadBody => 'A daily portion, at your own pace';

  @override
  String get wGoalBoth => 'Both';

  @override
  String get wGoalBothBody => 'Learn a little, read a little';

  @override
  String get wDailyTitle => 'How much each day?';

  @override
  String get wDailyBody =>
      'Small and steady lasts. You can change this at any time.';

  @override
  String wDailyUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'lessons, reviews or pages',
      one: 'lesson, review or page',
    );
    return '$_temp0';
  }

  @override
  String get wPlaceTitle => 'Where do you pray?';

  @override
  String wMethod(String name) {
    return 'Method: $name';
  }

  @override
  String get wChange => 'Change';

  @override
  String get wReadyTitle => 'Your grove is ready';

  @override
  String get wReadyBody =>
      'Every ayah you learn grows as an olive on its surah\'s tree.';

  @override
  String get wFirst => 'Start with Al-Fatihah';

  @override
  String get wLook => 'Look around first';

  @override
  String get wRead => 'Open the Quran';

  @override
  String get calcMethod => 'Calculation method';

  @override
  String get prNow => 'Now';

  @override
  String prNextIn(String a, String b) {
    return '$a in $b';
  }

  @override
  String prMark(String a) {
    return 'Mark $a as prayed';
  }

  @override
  String prMarked(String a) {
    return '$a, prayed';
  }

  @override
  String prUnmark(String a) {
    return '$a is marked as prayed. Tap to undo.';
  }

  @override
  String prNotYet(String a) {
    return '$a has not begun yet';
  }

  @override
  String prCount(int n) {
    return '$n of 5 prayed today';
  }

  @override
  String get prAllFive => 'All five today';

  @override
  String get prLastThird => 'Last third of the night';

  @override
  String get prMonth => 'Month';

  @override
  String get prMonthTitle => 'Month view';

  @override
  String get prPrevMonth => 'Previous month';

  @override
  String get prNextMonth => 'Next month';

  @override
  String get prDay => 'Day';

  @override
  String prMethodNote(String a) {
    return 'Worked out on your phone with $a. Your mosque may differ by a few minutes.';
  }

  @override
  String get prAdjust => 'Method, offsets and place';

  @override
  String get prsPlace => 'Place';

  @override
  String get prsMethod => 'Calculation method';

  @override
  String get prsAsr => 'Asr';

  @override
  String get prsAsrShafi => 'Earlier (Shafi\'i, Maliki, Hanbali)';

  @override
  String get prsAsrHanafi => 'Later (Hanafi)';

  @override
  String get prsHighLat => 'Far from the equator';

  @override
  String get prsHighLatHelp =>
      'Used on nights when the sky never gets fully dark.';

  @override
  String get prsAuto => 'Automatic';

  @override
  String get prsMiddle => 'Middle of the night';

  @override
  String get prsSeventh => 'One seventh of the night';

  @override
  String get prsAngle => 'Twilight angle';

  @override
  String get prsOffsets => 'Match your mosque';

  @override
  String get prsOffsetsHelp => 'Add or take away minutes for each prayer.';

  @override
  String prsMinutes(String a) {
    return '$a min';
  }

  @override
  String get prsHijri => 'Hijri date';

  @override
  String get prsHijriHelp =>
      'Shift it if your country began the month on another day.';

  @override
  String get prsEarlier => 'Earlier';

  @override
  String get prsLater => 'Later';

  @override
  String get qbTitle => 'Qibla';

  @override
  String get qbTurnRight => 'Turn right';

  @override
  String get qbTurnLeft => 'Turn left';

  @override
  String get qbFacing => 'You are facing the qibla';

  @override
  String qbDegrees(int n) {
    return '$n° from north';
  }

  @override
  String qbDistance(String a) {
    return '$a km to the Kaaba';
  }

  @override
  String get qbWeak => 'The compass is not sure right now';

  @override
  String get qbWeakBody =>
      'Move away from metal and magnets, then draw a figure of eight in the air with your phone.';

  @override
  String get qbNone => 'This phone gives no compass reading';

  @override
  String get qbNoneBody =>
      'Use this drawing: north is at the top. Find north from the sun or a map, then face the arrow.';

  @override
  String get qbNeedPlace => 'Choose your place first';

  @override
  String get qbNeedPlaceBody => 'The direction depends on where you are.';

  @override
  String get qbFlat => 'Hold the phone flat';

  @override
  String get north => 'N';

  @override
  String get tsTap => 'Tap anywhere to count';

  @override
  String tsOf(int n) {
    return 'of $n';
  }

  @override
  String get tsReached => 'Target reached';

  @override
  String tsRounds(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n rounds',
      one: '1 round',
    );
    return '$_temp0';
  }

  @override
  String get tsReset => 'Start again';

  @override
  String get tsResetHold => 'Hold to start again';

  @override
  String get tsUndo => 'Take one back';

  @override
  String get tsTarget => 'Target';

  @override
  String get tsNoTarget => 'No target';

  @override
  String get tsCustom => 'Other';

  @override
  String get tsCustomTitle => 'Choose a number';

  @override
  String get tsChoose => 'Choose a dhikr';

  @override
  String get tsAddOwn => 'Add your own';

  @override
  String get tsOwnHint => 'Write it as you say it';

  @override
  String get tsOwnNote => 'Yours only, without a reference';

  @override
  String get tsHistory => 'History';

  @override
  String get tsHistoryEmpty => 'Your finished counts will be here';

  @override
  String get tsHistoryEmptyBody =>
      'Start again or change the dhikr, and what you counted is kept here.';

  @override
  String tsTotal(int n) {
    return '$n today';
  }

  @override
  String get tsKept => 'Count kept';

  @override
  String get tsNoLook =>
      'A light tap each time, a stronger one every 11, and a long one at the target.';

  @override
  String get adNow => 'For now';

  @override
  String get adDaily => 'Every day';

  @override
  String get adSituations => 'When you need it';

  @override
  String get adFavourites => 'Favourites';

  @override
  String get adFavEmpty => 'Nothing here yet';

  @override
  String get adFavEmptyBody => 'Tap the heart on a duaa to keep it close.';

  @override
  String get adSearch => 'Search in Arabic or English';

  @override
  String adCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n duaas',
      one: '1 duaa',
    );
    return '$_temp0';
  }

  @override
  String adTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times',
      one: 'Once',
    );
    return '$_temp0';
  }

  @override
  String get adDoneAll => 'Done for now';

  @override
  String get adDoneAllBody => 'You have gone through all of them.';

  @override
  String get adAgain => 'Go through again';

  @override
  String get adSaveFav => 'Add to favourites';

  @override
  String get adDropFav => 'Remove from favourites';

  @override
  String adHadith(String a, String b) {
    return '$a $b';
  }

  @override
  String adQuran(String a) {
    return 'Quran $a';
  }

  @override
  String adLeft(int n) {
    return '$n left';
  }

  @override
  String get cat_morning => 'Morning';

  @override
  String get cat_evening => 'Evening';

  @override
  String get cat_prayer => 'After prayer';

  @override
  String get cat_sleep => 'Before sleep';

  @override
  String get cat_wake => 'Waking up';

  @override
  String get cat_home => 'Home';

  @override
  String get cat_mosque => 'Mosque';

  @override
  String get cat_food => 'Food and drink';

  @override
  String get cat_travel => 'Travel';

  @override
  String get cat_distress => 'Worry and distress';

  @override
  String get cat_choice => 'Making a choice';

  @override
  String get cat_illness => 'Illness';

  @override
  String get cat_loss => 'Loss and grief';

  @override
  String get cat_weather => 'Rain and wind';

  @override
  String get cat_people => 'With people';

  @override
  String get cat_forgive => 'Forgiveness';

  @override
  String get cat_hajj => 'Hajj and Umrah';

  @override
  String get rmIntro =>
      'Everything is off until you turn it on. Reminders are made on your phone and work offline.';

  @override
  String get rmPrayers => 'Prayer times';

  @override
  String get rmBefore => 'Also before';

  @override
  String get rmBeforeNone => 'Not before';

  @override
  String rmBeforeN(int n) {
    return '$n min before';
  }

  @override
  String get rmAtTime => 'At prayer time';

  @override
  String get rmLesson => 'Reviews and lesson';

  @override
  String get rmAnchor => 'What to recite in prayer';

  @override
  String get rmAnchorBody => 'From the prayers you chose in your lessons';

  @override
  String get rmMorning => 'Morning adhkar';

  @override
  String get rmEvening => 'Evening adhkar';

  @override
  String get rmKhatma => 'Khatma portion';

  @override
  String get rmKhatmaNone => 'Starts once you have a khatma plan';

  @override
  String get rmKahf => 'Al-Kahf on Friday';

  @override
  String get rmStreak => 'Keep the streak';

  @override
  String get rmStreakBody => 'Only on a day without a lesson yet';

  @override
  String get rmYours => 'Your day';

  @override
  String get rmQuiet => 'Quiet hours';

  @override
  String get rmQuietBody => 'Only prayer reminders come through';

  @override
  String get rmQuietLimits => 'Keep it calm';

  @override
  String get rmFrom => 'From';

  @override
  String get rmTo => 'To';

  @override
  String get rmMax => 'At most a day';

  @override
  String get rmMaxBody => 'Prayers are not counted';

  @override
  String get rmTime => 'At a set time';

  @override
  String get rmAfterPrayer => 'After a prayer';

  @override
  String rmAfterN(int n, String a) {
    return '$n min after $a';
  }

  @override
  String rmAfter0(String a) {
    return 'At $a';
  }

  @override
  String get rmTest => 'Test my reminders';

  @override
  String get rmTestBody => 'See exactly what is planned next';

  @override
  String get rmNeedPlace => 'Prayer reminders need your place';

  @override
  String get rmAllow => 'Allow notifications';

  @override
  String get rmAllowBody => 'Bayan has no permission to notify you yet.';

  @override
  String get rmDenied =>
      'Notifications are off for Bayan. You can turn them on in your phone settings.';

  @override
  String get rmOpenSettings => 'Open settings';

  @override
  String get rmExact => 'Allow exact times';

  @override
  String get rmExactBody =>
      'Without this, Android may deliver reminders several minutes late.';

  @override
  String get rmBattery => 'Reminders arriving late?';

  @override
  String get rmBatteryBody =>
      'Some phones stop apps to save battery. Set Bayan to \"Unrestricted\" in its battery settings.';

  @override
  String get rmSendNow => 'Send one now';

  @override
  String get rmSendSoon => 'Send one in 10 seconds';

  @override
  String get rmSent => 'Sent. It should arrive in a moment.';

  @override
  String get rmSoon => 'Lock the phone and wait 10 seconds.';

  @override
  String rmPlanned(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n planned',
      one: '1 planned',
      zero: 'Nothing planned',
    );
    return '$_temp0';
  }

  @override
  String rmPlannedUntil(String a) {
    return 'The phone holds them until $a. Opening Bayan plans further.';
  }

  @override
  String rmMismatch(int n, int m) {
    return 'The phone holds $n of $m. Tap to plan again.';
  }

  @override
  String get rmNothing => 'Turn on a reminder to see it here';

  @override
  String get rmNothingBody =>
      'You will see the exact time and words of each one.';

  @override
  String get rmHeld => 'Held back';

  @override
  String get rmHeldBody => 'By quiet hours or your daily limit';

  @override
  String get rmStatusOk => 'Notifications are allowed';

  @override
  String get rmStatusExactOk => 'Exact times are allowed';

  @override
  String ntPrayer(String a) {
    return '$a';
  }

  @override
  String ntPrayerBody(String a) {
    return 'It is time for $a';
  }

  @override
  String ntRecite(String a, String b) {
    return 'Recite $a in $b';
  }

  @override
  String ntBefore(String a, int n) {
    return '$a in $n min';
  }

  @override
  String ntBeforeBody(String a) {
    return 'At $a';
  }

  @override
  String get ntLesson => 'A few quiet minutes';

  @override
  String get ntLessonBody => 'Your next lesson is ready';

  @override
  String ntReviews(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n reviews are ready',
      one: '1 review is ready',
    );
    return '$_temp0';
  }

  @override
  String get ntMorningBody => 'Your morning adhkar are here when you want them';

  @override
  String get ntEveningBody => 'Your evening adhkar are here when you want them';

  @override
  String get ntKhatma => 'Your khatma portion';

  @override
  String get ntKhatmaBody => 'Today\'s pages are waiting in the reader';

  @override
  String get ntKahf => 'Al-Kahf on Friday';

  @override
  String get ntKahfBody => 'Open it where you like and read';

  @override
  String get ntStreak => 'There is still time today';

  @override
  String ntStreakBody(int n) {
    return 'One short review keeps your $n days going';
  }

  @override
  String get ntRenew => 'Open Bayan to keep reminders going';

  @override
  String get ntRenewBody => 'The phone only holds a limited number at a time';

  @override
  String get ntChPrayer => 'Prayer times';

  @override
  String get ntChDaily => 'Daily reminders';

  @override
  String get wReminders => 'Would you like reminders?';

  @override
  String get wRemindersBody =>
      'Pick what helps. Your phone will then ask you to allow notifications.';

  @override
  String get wRemPrayers => 'The five prayers';

  @override
  String get wRemLesson => 'A short lesson each day';

  @override
  String get wRemAdhkar => 'Morning and evening adhkar';

  @override
  String get on => 'On';

  @override
  String get off => 'Off';

  @override
  String get qbHere => 'Kaaba';

  @override
  String get adUndo => 'Take one back';

  @override
  String get adTapCount => 'Tap to count';

  @override
  String get adRead => 'Read';

  @override
  String get searchNone => 'Nothing found';

  @override
  String get nextToday => 'Today';

  @override
  String get tomorrow => 'Tomorrow';

  @override
  String get wgNext => 'Next prayer';

  @override
  String get wgGoal => 'Today\'s goal';

  @override
  String get wgNextDesc => 'The next prayer and its time';

  @override
  String get wgGoalDesc => 'Your lessons and reviews today';

  @override
  String get wgNoPlace => 'Open Bayan and choose your place';

  @override
  String get wgDone => 'Done for today';

  @override
  String wgGo(int n, int m) {
    return '$n of $m';
  }

  @override
  String wgStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n days',
      one: '1 day',
    );
    return '$_temp0';
  }

  @override
  String rmAnchorAsk(String a) {
    return 'Remind me at $a';
  }

  @override
  String get prPrevDay => 'Previous day';

  @override
  String get prNextDay => 'Next day';

  @override
  String get less => 'Less';

  @override
  String get more => 'More';

  @override
  String get softWrong => 'Not that one yet. Which word comes next?';

  @override
  String get listenHelp => 'Listen, then say it in the pause.';

  @override
  String get notNow => 'Not now';

  @override
  String get srcDuas => 'Duaa and adhkar';

  @override
  String get srcHadith => 'Hadith texts and numbers';

  @override
  String get srcMagnet => 'Magnetic north for the qibla';

  @override
  String contentLabel(String v) {
    return 'Texts $v';
  }

  @override
  String get srcTafsir => 'Tafsirs';

  @override
  String get reportAboutAyah => 'An ayah';

  @override
  String get reportAboutApp => 'The app';

  @override
  String get reportChooseAyah => 'Choose the ayah';

  @override
  String get reportChange => 'Change';

  @override
  String get reportWhat => 'What looks wrong?';

  @override
  String get reportFText => 'Quran text display';

  @override
  String get reportFTajweed => 'Tajweed colour';

  @override
  String get reportFTranslation => 'Translation';

  @override
  String get reportFWords => 'Word meaning';

  @override
  String get reportFAudio => 'Audio';

  @override
  String get reportFOther => 'Something else';

  @override
  String get reportPickWord => 'Which word? (optional)';

  @override
  String get reportDescribe => 'What did you notice?';

  @override
  String get reportDescribeHint => 'Write in Arabic or English.';

  @override
  String get reportAppHint => 'What happened, and what did you expect?';

  @override
  String get reportMore => 'Add a correction, source or contact';

  @override
  String get reportFix => 'Suggested correction';

  @override
  String get reportSource => 'Source, for example a book and page';

  @override
  String get reportContact => 'Email, only if you want an answer';

  @override
  String get reportSend => 'Send report';

  @override
  String get reportTooShort => 'A few more words will help us find it.';

  @override
  String get reportAlready => 'You already reported exactly this. Thank you.';

  @override
  String get reportThanks => 'Thank you for looking closely';

  @override
  String get reportSentBody =>
      'Your report arrived. Each one is checked against the sources before anything changes.';

  @override
  String get reportSavedBody =>
      'Your report is saved on this phone and will be sent when a connection is available.';

  @override
  String get reportClosedBody =>
      'Your report is saved on this phone. This version of the app is not connected to our report inbox yet; it will be sent once it is.';

  @override
  String get reportNumber => 'Reference';

  @override
  String get reportCopied => 'Reference copied';

  @override
  String get reportPrivacy =>
      'We receive only what is on this page, with the app version and the version of the text.';

  @override
  String reportAyahOf(int n) {
    return 'Ayah (1-$n)';
  }

  @override
  String emptyPlace(int n) {
    return 'Empty place $n';
  }

  @override
  String get reflectAsk => 'What does this ayah ask of me today?';

  @override
  String get reflectNotice => 'What did I notice while reciting it?';

  @override
  String get reflectOwnWords => 'What do I want to remember about it?';

  @override
  String get reflectCarry => 'Where in my day can I return to it?';

  @override
  String get reflectOther => 'Another question';

  @override
  String get aboutTextsTitle => 'Where the explanations come from';

  @override
  String get aboutTexts =>
      'Bayan does not write its own explanations of the Quran. Every explanation is copied unchanged from a named published work. Where a work has nothing for an ayah, nothing is shown. Take questions of belief and practice to a qualified teacher.';

  @override
  String get reportFMeaning => 'Meaning or tafsir';

  @override
  String get reportFBenefits => 'Page benefits';

  @override
  String get reportFSurah => 'About the surah';

  @override
  String get reportFSimilar => 'Similar ayahs';

  @override
  String get reportFExercise => 'An exercise';

  @override
  String get readMore => 'Read more';

  @override
  String get readLess => 'Show less';

  @override
  String get explanationSize => 'Explanation text size';

  @override
  String get arabicOnly => 'Arabic only';

  @override
  String get sourceLabel => 'Source';

  @override
  String get textMissing => 'This text could not be opened.';

  @override
  String get creditAuthor => 'Author';

  @override
  String get creditPublisher => 'Publisher';

  @override
  String get creditVersion => 'Version';

  @override
  String get creditLicence => 'Licence';

  @override
  String get creditChanges => 'What Bayan changed';

  @override
  String get creditChangesBody =>
      'Display formatting only. The words are as published.';

  @override
  String get creditOpen => 'Open the source';

  @override
  String get wordNoMeaning =>
      'The words of this ayah could not be matched to the source with certainty, so no meaning is shown.';

  @override
  String wordTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times in the Quran',
      one: 'Once in the Quran',
    );
    return '$_temp0';
  }

  @override
  String rootTimes(String a, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n times',
      one: 'once',
    );
    return '$a root, $_temp0';
  }

  @override
  String wordPlaces(String a) {
    return 'Where $a appears';
  }

  @override
  String rootPlaces(String a) {
    return 'Root $a';
  }

  @override
  String placesCount(int n, int m) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n places',
      one: '1 place',
    );
    String _temp1 = intl.Intl.pluralLogic(
      m,
      locale: localeName,
      other: '$m ayahs',
      one: '1 ayah',
    );
    return '$_temp0 in $_temp1';
  }

  @override
  String get glossSource => 'English word meaning: Quran Foundation';

  @override
  String get previousWord => 'Previous word';

  @override
  String get nextWord => 'Next word';

  @override
  String wordOf(int n, int m) {
    return 'Word $n of $m';
  }

  @override
  String get openAyah => 'Open this ayah';

  @override
  String get similarTitle => 'Similar ayahs';

  @override
  String similarCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n to compare',
      one: '1 to compare',
    );
    return '$_temp0';
  }

  @override
  String get likeSame => 'The same words again';

  @override
  String get likeNear => 'Nearly the same';

  @override
  String get likeOpening => 'They begin alike';

  @override
  String get likeEnding => 'They end alike';

  @override
  String get likePhrase => 'They share a phrase';

  @override
  String get whatFollows => 'What comes next';

  @override
  String get sharedWords => 'Shared words';

  @override
  String get whereTheyPart => 'Where they part';

  @override
  String get differentWords => 'Different words';

  @override
  String get coverDifferences => 'Cover the differences';

  @override
  String get showDifferences => 'Show the differences';

  @override
  String get previousLabel => 'Previous';

  @override
  String get tafsirNoAddress =>
      'Downloads are not set up in this version of the app.';

  @override
  String downloadSize(String a) {
    return '$a MB';
  }

  @override
  String get tafsirNothing => 'This work has no separate text for this ayah.';

  @override
  String get tafsirsTitle => 'Longer tafsirs';

  @override
  String introTitle(String a) {
    return 'About $a';
  }

  @override
  String get introPlace => 'revealed';

  @override
  String get introOrder => 'in order of revelation';

  @override
  String get introAyahs => 'ayahs';

  @override
  String get introAims => 'Aims of the surah';

  @override
  String get introMore => 'More about the surah';

  @override
  String get introNames => 'Its names';

  @override
  String get introRevelation => 'Its revelation';

  @override
  String get introVirtues => 'Its virtues';

  @override
  String get introStart => 'Start the first ayah';

  @override
  String get reasonsTitle => 'Reasons of revelation';

  @override
  String get reasonTitle => 'Reason of revelation';

  @override
  String benefitsTitle(int n) {
    return 'Benefits of page $n';
  }

  @override
  String benefitsNote(String a, String b) {
    return 'These are for the whole page ($a to $b), not for this ayah alone.';
  }

  @override
  String get tabMeaning => 'Meaning';

  @override
  String get tabWords => 'Words';

  @override
  String get tabMore => 'More';

  @override
  String get tabNotes => 'My notes';

  @override
  String get notePrivate => 'Only on this phone.';

  @override
  String get understandSwitch => 'Understand';

  @override
  String get understandHelp =>
      'The meaning under each ayah. Tap a word for its meaning.';

  @override
  String nOfM(int n, int m) {
    return '$n of $m';
  }

  @override
  String get toMeaning => 'Read the meaning';

  @override
  String get toWords => 'Explore the words';

  @override
  String get toCheck => 'A short check';

  @override
  String get toChallenge => 'A similar ayah';

  @override
  String get hearTitle => 'Listen first';

  @override
  String get hearHelp => 'Follow the words as you hear them.';

  @override
  String get wordsTitle => 'Word by word';

  @override
  String get wordsHelp => 'Swipe or tap to move from word to word.';

  @override
  String get checkTitle => 'A short check';

  @override
  String get checkNone => 'This ayah has no fair question, so there is none.';

  @override
  String get matchTitle => 'Match the words';

  @override
  String get matchHelp => 'Tap a word, then its meaning.';

  @override
  String get pickTitle => 'Which meaning is it?';

  @override
  String get pickHelp =>
      'One belongs to this ayah. The others belong to other ayahs of the surah.';

  @override
  String belongsTo(int n) {
    return 'This is the meaning of ayah $n';
  }

  @override
  String get checkPassed => 'You understood this ayah';

  @override
  String get checkAgainBody =>
      'Read the meaning once more whenever you like. The lesson goes on.';

  @override
  String get checkAgain => 'Other questions';

  @override
  String get checkMe => 'Check my understanding';

  @override
  String get checkDone => 'Understood. Check again';

  @override
  String get challengeTitle => 'Ayahs like this one';

  @override
  String get challengeWords => 'Which words belong here?';

  @override
  String get challengeNext =>
      'These words come more than once in the Quran. What follows them here?';

  @override
  String get cueShow => 'Recite from the meaning';

  @override
  String get cueHide => 'Hide the meaning';

  @override
  String get understoodLabel => 'Understood';

  @override
  String understoodOf(int n, int m) {
    return '$n of $m understood';
  }

  @override
  String get statsUnderstood => 'Ayahs understood';

  @override
  String understoodCount(int n) {
    return '$n understood';
  }

  @override
  String get chooseMeaning => 'Choose this meaning';

  @override
  String get reportFApp => 'The app itself';

  @override
  String get creditTerms => 'Terms of the source';

  @override
  String get creditLine => 'Credit';

  @override
  String get sourcesRow => 'Every work, its publisher, version and licence';

  @override
  String get sourcesIntro =>
      'Every work in Bayan. Tap one for its version, its licence and what we changed.';

  @override
  String get sourcesPublished => 'Explanations of the Quran';

  @override
  String get sourcesOther => 'Everything else';

  @override
  String get sourcesNotEndorsed =>
      'These publishers have not reviewed Bayan and do not endorse it.';
}
