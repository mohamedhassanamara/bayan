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
  String get themeLabel => 'What this ayah says';

  @override
  String get languageNote => 'In the language';

  @override
  String get similarNote => 'Alike elsewhere';

  @override
  String get reflectionLabel => 'A thought to carry';

  @override
  String get suggestionTag => 'Suggestion';

  @override
  String get aiLabel =>
      'Written with AI from the tafsirs below. Found a mistake?';

  @override
  String get aiReport => 'Report it';

  @override
  String get sourcesLabel => 'Sources';

  @override
  String get noCardNote =>
      'There is no commentary for this ayah yet. The lesson is complete without it.';

  @override
  String get genericQ1 => 'Which word stays with you, and why?';

  @override
  String get genericQ2 => 'How would you put this ayah in your own words?';

  @override
  String get genericQ3 => 'What does this ayah ask you to notice today?';

  @override
  String get genericQ4 => 'When in your day could you remember this ayah?';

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
  String get prayerAnchorHelp => 'We can remind you at that prayer.';

  @override
  String get actionsTitle => 'One small act';

  @override
  String get actionDefault1 => 'Recite this ayah to someone at home';

  @override
  String get actionDefault2 => 'Say it slowly once before sleep';

  @override
  String get actionDefault3 => 'Think about one word from it on the way out';

  @override
  String get journalTitle => 'A note for yourself';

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
  String get ruleHowTo => 'How to say it';

  @override
  String get ruleMistake => 'Common slip';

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
  String get khatmaFinished => 'Khatma complete. May it be accepted.';

  @override
  String get khatmaStop => 'End this plan';

  @override
  String get khatmaStopBody => 'Your place in the Quran stays saved.';

  @override
  String get readOptions => 'Reading options';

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
  String get commentary => 'Commentary';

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
  String get qalLetters => 'The five echo letters';

  @override
  String get qalLettersBody =>
      'Qaf, Ta (the heavy one), Ba, Jim and Dal. Remember them as “qutbu jad”.';

  @override
  String get qalLevels => 'Three strengths';

  @override
  String get qalLevelsBody =>
      'Minor: inside a word or phrase, a light echo. Middle: when you stop on the letter with no shaddah, a clear echo. Major: when you stop on a letter that has a shaddah, the strongest echo.';

  @override
  String get qalHow => 'How to do it';

  @override
  String get qalHowBody =>
      'Close the letter fully, then release it with a small bounce of sound. Do not add a vowel; the echo is a spring, not an “a” or “e”.';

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
      'Understand: read the meaning and meet each word with its root.';

  @override
  String get aboutStep2 => 'Order: rebuild the ayah word by word.';

  @override
  String get aboutStep3 =>
      'Remember: recite as more and more of it disappears.';

  @override
  String get aboutStep4 => 'Listen: repeat after a reciter at your own speed.';

  @override
  String get aboutStep5 =>
      'Live it: choose a prayer to recite it in and one small act.';

  @override
  String get aboutReview =>
      'An ayah returns after 2, 7, 14 and 30 days, then at longer gaps. You recite and judge yourself; the app never scores your voice.';

  @override
  String get aboutAiTitle => 'About the commentary';

  @override
  String get aboutAi =>
      'Commentary is written with AI from published tafsirs, which each card names. It has not been reviewed by scholars. Take questions of belief and practice to a qualified teacher.';

  @override
  String get aboutPrivacy => 'Privacy';

  @override
  String get aboutPrivacyBody =>
      'No account, no ads, no tracking. Your progress and your location stay on this phone. The app goes online only to play or download recitation, to check for new commentary, and to send a report you write.';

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
}
