// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appName => 'بيان';

  @override
  String get navHome => 'الرئيسية';

  @override
  String get navLearn => 'الحفظ';

  @override
  String get navRead => 'القراءة';

  @override
  String get navGarden => 'البستان';

  @override
  String get navMore => 'المزيد';

  @override
  String get cancel => 'إلغاء';

  @override
  String get close => 'إغلاق';

  @override
  String get done => 'تم';

  @override
  String get next => 'التالي';

  @override
  String get back => 'رجوع';

  @override
  String get retry => 'إعادة المحاولة';

  @override
  String get save => 'حفظ';

  @override
  String get delete => 'حذف';

  @override
  String get undo => 'تراجع';

  @override
  String get skip => 'تخطي';

  @override
  String get continueLabel => 'متابعة';

  @override
  String get start => 'ابدأ';

  @override
  String get ayah => 'آية';

  @override
  String ayahN(int n) {
    return 'الآية $n';
  }

  @override
  String ayahRange(int n, int m) {
    return 'الآيات $n إلى $m';
  }

  @override
  String ayahCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n آية',
      many: '$n آية',
      few: '$n آيات',
      two: 'آيتان',
      one: 'آية واحدة',
    );
    return '$_temp0';
  }

  @override
  String get surah => 'سورة';

  @override
  String juzN(int n) {
    return 'الجزء $n';
  }

  @override
  String get juzAmma => 'جزء عمّ';

  @override
  String pageN(int n) {
    return 'الصفحة $n';
  }

  @override
  String unitN(int n) {
    return 'القسم $n';
  }

  @override
  String get meccan => 'مكية';

  @override
  String get medinan => 'مدنية';

  @override
  String get hintLongPressWord => 'اضغط مطولًا لسماع هذه الكلمة';

  @override
  String get fajr => 'الفجر';

  @override
  String get sunrise => 'الشروق';

  @override
  String get dhuhr => 'الظهر';

  @override
  String get asr => 'العصر';

  @override
  String get maghrib => 'المغرب';

  @override
  String get isha => 'العشاء';

  @override
  String inHoursMinutes(int n, int m) {
    return 'بعد $n س و$m د';
  }

  @override
  String inMinutes(int n) {
    return 'بعد $n دقيقة';
  }

  @override
  String get nowLabel => 'الآن';

  @override
  String get setCityTitle => 'حدّد مدينتك';

  @override
  String get setCityBody => 'لأوقات الصلاة وسماء تتبعها';

  @override
  String homeReviewTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مراجعة جاهزة',
      many: '$n مراجعة جاهزة',
      few: '$n مراجعات جاهزة',
      two: 'مراجعتان جاهزتان',
      one: 'مراجعة واحدة جاهزة',
    );
    return '$_temp0';
  }

  @override
  String get homeReviewBody => 'دقائق قليلة تُبقيها راسخة.';

  @override
  String get homeReviewAction => 'ابدأ المراجعة';

  @override
  String get homeLessonEyebrow => 'الدرس التالي';

  @override
  String get homeResumeEyebrow => 'أكمل من حيث توقفت';

  @override
  String get homeLessonAction => 'ابدأ الدرس';

  @override
  String get homeResumeAction => 'تابع الدرس';

  @override
  String get homeAllDone => 'لقد تعلّمت كل الآيات';

  @override
  String get homeAllDoneBody => 'أبقها قريبة بصفحة من القراءة.';

  @override
  String get homeOpenReader => 'افتح المصحف';

  @override
  String get homeOrLearn => 'أو تعلّم آية جديدة';

  @override
  String get today => 'اليوم';

  @override
  String goalProgress(int n, int m) {
    return '$n من $m';
  }

  @override
  String get goalDone => 'بلغت هدفك';

  @override
  String get goalLabel => 'هدف اليوم';

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوم',
      many: '$n يومًا',
      few: '$n أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String get streakLabel => 'على التوالي';

  @override
  String get streakStart => 'يومك الأول يبدأ من هنا';

  @override
  String restDaysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوم راحة',
      many: '$n يوم راحة',
      few: '$n أيام راحة',
      two: 'يوما راحة متاحان',
      one: 'يوم راحة واحد متاح',
      zero: 'لا أيام راحة متبقية الآن',
    );
    return '$_temp0';
  }

  @override
  String get continueReading => 'تابع القراءة';

  @override
  String readingFrom(String name, int n) {
    return '$name، الآية $n';
  }

  @override
  String get morningAdhkar => 'أذكار الصباح';

  @override
  String get eveningAdhkar => 'أذكار المساء';

  @override
  String adhkarNow(String time) {
    return 'وقتها الآن حتى $time';
  }

  @override
  String get tasbih => 'التسبيح';

  @override
  String get qibla => 'القبلة';

  @override
  String get prayerTimes => 'أوقات الصلاة';

  @override
  String get duaAdhkar => 'الأدعية والأذكار';

  @override
  String get learnTitle => 'مسارك';

  @override
  String get chooseSurah => 'اختر سورة';

  @override
  String get searchSurah => 'ابحث بالاسم أو الرقم';

  @override
  String get statusDone => 'محفوظة';

  @override
  String get statusActive => 'قيد الحفظ';

  @override
  String get statusReady => 'جاهزة';

  @override
  String get statusLater => 'لاحقًا';

  @override
  String get statusMastered => 'متقنة';

  @override
  String learnedOf(int n, int m) {
    return '$n من $m محفوظة';
  }

  @override
  String reviewNode(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مراجعة',
      many: '$n مراجعة',
      few: '$n مراجعات',
      two: 'مراجعتان',
      one: 'مراجعة',
    );
    return '$_temp0';
  }

  @override
  String get lockTitle => 'هذه تأتي لاحقًا';

  @override
  String get lockBody => 'المسار أنفع بالترتيب، لكنه لك. ابدأ من هنا إن شئت.';

  @override
  String get lockStart => 'ابدأ على أي حال';

  @override
  String get iKnowThis => 'أحفظ هذه';

  @override
  String get partsTitle => 'الأقسام';

  @override
  String get startLesson => 'ابدأ';

  @override
  String get resumeLesson => 'تابع';

  @override
  String get relearn => 'أعد الدرس';

  @override
  String continueAyah(int n) {
    return 'تابع مع الآية $n';
  }

  @override
  String get surahDoneTitle => 'كل آيات هذا الموضع محفوظة';

  @override
  String get notFoundTitle => 'لا شيء هنا';

  @override
  String get notFoundBody => 'هذه الصفحة غير موجودة. مسارك ما زال حيث تركته.';

  @override
  String get goHome => 'إلى الرئيسية';

  @override
  String get testMe => 'اختبر هذا القسم';

  @override
  String lastTest(int n, int m) {
    return 'آخر اختبار $n من $m';
  }

  @override
  String get known => 'معروفة';

  @override
  String get stageMeaning => 'المعنى';

  @override
  String get stageOrder => 'الترتيب';

  @override
  String get stageMemory => 'الحفظ';

  @override
  String get stageListen => 'الاستماع';

  @override
  String get stageLive => 'العمل';

  @override
  String stageOf(int n, int m, String name) {
    return 'الخطوة $n من $m: $name';
  }

  @override
  String get listenAyah => 'استمع إلى هذه الآية';

  @override
  String get stopListening => 'إيقاف';

  @override
  String get tajweedColours => 'ألوان التجويد';

  @override
  String get wordByWord => 'كلمة بكلمة';

  @override
  String get root => 'الجذر';

  @override
  String get lemma => 'الأصل';

  @override
  String get meaningLabel => 'المعنى';

  @override
  String get noRoot => 'لا جذر مسجّل';

  @override
  String get reportIt => 'أبلغ عنه';

  @override
  String get sourcesLabel => 'المصادر';

  @override
  String get toOrder => 'رتّب الكلمات';

  @override
  String get toMemory => 'إلى الحفظ';

  @override
  String get toListen => 'إلى الاستماع';

  @override
  String get toLive => 'الخطوة الأخيرة';

  @override
  String get finishLesson => 'أنهِ الدرس';

  @override
  String get scrambleTitle => 'ركّب الآية';

  @override
  String get scrambleHelp => 'اضغط الكلمات بالترتيب أو اسحبها.';

  @override
  String roundOf(int n, int m) {
    return 'المقطع $n من $m';
  }

  @override
  String get hint => 'تلميح';

  @override
  String get clear => 'مسح';

  @override
  String get notThatOne => 'ليست هذه بعد';

  @override
  String get wellOrdered => 'مرتّبة';

  @override
  String get nextSection => 'المقطع التالي';

  @override
  String get fadingTitle => 'أكمل ما غاب';

  @override
  String get fadingHelp => 'اضغط كلمة لتملأ الفراغ المحدد.';

  @override
  String get fadingAll => 'اتلُها من حفظك';

  @override
  String get fadingAllHelp => 'اتلُ الآية كاملة بصوتك، ثم انظر.';

  @override
  String hiddenPercent(int n) {
    return '$n% مخفية';
  }

  @override
  String get showAyah => 'أظهر الآية';

  @override
  String get howWasIt => 'كيف كانت؟';

  @override
  String get rateGood => 'بسلاسة';

  @override
  String get rateHesitant => 'بتردد';

  @override
  String get rateMissed => 'ليس بعد';

  @override
  String get levelAgain => 'مرة أخرى';

  @override
  String get levelNext => 'أخفِ المزيد';

  @override
  String get levelBack => 'خطوة إلى الوراء';

  @override
  String get listenTitle => 'استمع وردّد';

  @override
  String get speed => 'السرعة';

  @override
  String get repeats => 'التكرار';

  @override
  String get pauseBetween => 'سكتة للترديد';

  @override
  String get pauseNone => 'بلا';

  @override
  String get endless => 'بلا توقف';

  @override
  String get reciter => 'القارئ';

  @override
  String get loopWords => 'كرّر كلمات';

  @override
  String get loopPickFirst => 'اضغط الكلمة الأولى';

  @override
  String get loopPickLast => 'والآن الكلمة الأخيرة';

  @override
  String get loopOn => 'يتكرر';

  @override
  String get loopStop => 'أوقف التكرار';

  @override
  String get noTimings =>
      'لا يتوفر توقيت الكلمات لهذا القارئ هنا، فلن تُتابَع الكلمات.';

  @override
  String get audioFailed => 'تعذّر تحميل التلاوة. تحقق من الاتصال.';

  @override
  String repeatCount(int n, int m) {
    return '$n من $m';
  }

  @override
  String get yourTurn => 'دورك';

  @override
  String get recordTitle => 'اسمع نفسك';

  @override
  String get recordHelp => 'سجّل ثم قارن بأذنك. لا تقييم ولا حفظ للتسجيل.';

  @override
  String get recordStart => 'سجّل';

  @override
  String get recordStop => 'أوقف التسجيل';

  @override
  String get recordPlay => 'اسمع تسجيلي';

  @override
  String get micDenied =>
      'الميكروفون غير مسموح لبيان. يمكنك السماح به من إعدادات الهاتف.';

  @override
  String get liveTitle => 'خذها معك';

  @override
  String get prayerAnchorTitle => 'اتلُها في صلاة';

  @override
  String get prayerAnchorHelp => 'اختر الصلاة التي ستقرؤها فيها.';

  @override
  String get journalTitle => 'ملاحظة لنفسك (اختياري)';

  @override
  String get journalHint => 'ماذا تريد أن تتذكر؟';

  @override
  String get leaveTitle => 'تغادر الدرس؟';

  @override
  String get leaveBody => 'مكانك محفوظ. يمكنك المتابعة من هنا.';

  @override
  String get leaveAction => 'مغادرة';

  @override
  String get stay => 'البقاء';

  @override
  String completeTitle(int n) {
    return 'الآية $n معك الآن';
  }

  @override
  String get completeAgain => 'جدّدتها';

  @override
  String get nurGained => 'نور';

  @override
  String firstReview(String date) {
    return 'أول مراجعة $date';
  }

  @override
  String nextReview(String date) {
    return 'المراجعة التالية $date';
  }

  @override
  String inDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'بعد $n يوم',
      many: 'بعد $n يومًا',
      few: 'بعد $n أيام',
      two: 'بعد يومين',
      one: 'غدًا',
      zero: 'اليوم',
    );
    return '$_temp0';
  }

  @override
  String levelUp(int n) {
    return 'المستوى $n';
  }

  @override
  String get nextAyah => 'الآية التالية';

  @override
  String get backToPath => 'العودة إلى المسار';

  @override
  String get ruleLength => 'المقدار';

  @override
  String ruleInAyah(int n, int m) {
    return '$n من $m في هذه الآية';
  }

  @override
  String get ruleMore => 'المزيد عن هذا اللون';

  @override
  String get badgeEarned => 'وسام جديد';

  @override
  String get navLearnHear => 'اسمع هذه الكلمة';

  @override
  String get badgeFirstAyah => 'أول آية';

  @override
  String get badgeFirstSurah => 'أول سورة';

  @override
  String get badgeStreak7 => '7 أيام على التوالي';

  @override
  String get badgeStreak30 => '30 يومًا على التوالي';

  @override
  String get badgeAyahs100 => '100 آية';

  @override
  String get badgeJuzAmma => 'جزء عمّ';

  @override
  String get badgeFirstTest => 'أول اختبار ناجح';

  @override
  String get reviewTitle => 'مراجعة';

  @override
  String reviewOf(int n, int m) {
    return '$n من $m';
  }

  @override
  String get reviewEmptyTitle => 'لا مراجعات اليوم';

  @override
  String reviewEmptyBody(String date) {
    return 'ما حفظته مستقر. المراجعة التالية $date.';
  }

  @override
  String get reviewEmptyNew => 'حين تتعلم آية تعود إليك هنا قبيل أن تنساها.';

  @override
  String reviewAfter(int n) {
    return 'بعد الآية $n';
  }

  @override
  String get reviewStart => 'مطلع السورة';

  @override
  String reviewNextIn(String date) {
    return 'تعود $date';
  }

  @override
  String get reviewDoneTitle => 'تمت المراجعة';

  @override
  String reviewDoneBody(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'تجددت $n آية',
      many: 'تجددت $n آية',
      few: 'تجددت $n آيات',
      two: 'تجددت آيتان',
      one: 'تجددت آية واحدة',
    );
    return '$_temp0';
  }

  @override
  String get reviewMore => 'راجع المزيد';

  @override
  String get knowTitle => 'أحفظ هذه';

  @override
  String get knowIntro =>
      'حتى عشرة أسئلة. إن نجحت أُضيفت هذه الآيات إلى مراجعاتك كمعروفة.';

  @override
  String get knowRule =>
      'زلّة واحدة من عشر لا بأس بها. تُحتسب المحاولة الأولى فقط.';

  @override
  String get knowPick => 'اختر قسمًا للاختبار';

  @override
  String get knowStart => 'ابدأ الاختبار';

  @override
  String get knowSkip => 'اعتبرها معروفة بلا اختبار';

  @override
  String get knowSkipTitle => 'بلا اختبار؟';

  @override
  String get knowSkipBody =>
      'ستعود هذه الآيات للمراجعة بعد 3 أيام، فترى قريبًا مدى رسوخها.';

  @override
  String get knowSkipAction => 'اعتبرها معروفة';

  @override
  String get qNext => 'أي آية تأتي بعدها؟';

  @override
  String get qPrevious => 'أي آية تأتي قبلها؟';

  @override
  String qRebuild(int n) {
    return 'ركّب الآية $n';
  }

  @override
  String get qFill => 'أكمل الفراغات';

  @override
  String get qOrder => 'رتّب هذه الآيات';

  @override
  String get qCheck => 'تحقق';

  @override
  String get qRight => 'صحيح';

  @override
  String get qWrong => 'ليس هذه المرة';

  @override
  String get qSeeRight => 'هذه هي الآية:';

  @override
  String get testPassed => 'أنت تحفظها';

  @override
  String testPassedBody(int n, int m) {
    return '$n من $m صحيحة. أول مراجعة لها بعد 3 أيام.';
  }

  @override
  String get testMissed => 'اقتربت';

  @override
  String testMissedBody(int n, int m) {
    return '$n من $m صحيحة. لم يتغير شيء. هذه تستحق نظرة أخرى:';
  }

  @override
  String get testAgain => 'جرّب أسئلة جديدة';

  @override
  String get testNextPart => 'اختبر القسم التالي';

  @override
  String get leaveTest => 'تغادر الاختبار؟';

  @override
  String get leaveTestBody => 'لن تُحتسب هذه المحاولة.';

  @override
  String get readTitle => 'القراءة';

  @override
  String get readNow => 'تابع القراءة';

  @override
  String get readStartHere => 'ابدأ القراءة';

  @override
  String get readSearch => 'ابحث في القرآن';

  @override
  String get readSearchHint => 'كلمة أو عبارة أو 2:255';

  @override
  String get tabSurahs => 'السور';

  @override
  String get tabJuz => 'الأجزاء';

  @override
  String get tabSaved => 'المحفوظات';

  @override
  String get savedEmptyTitle => 'لا محفوظات بعد';

  @override
  String get savedEmptyBody => 'اضغط آية أثناء القراءة لحفظها أو كتابة ملاحظة.';

  @override
  String get goToPage => 'انتقل إلى صفحة';

  @override
  String searchResults(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n آية',
      many: '$n آية',
      few: '$n آيات',
      two: 'آيتان',
      one: 'آية واحدة',
      zero: 'لا نتائج',
    );
    return '$_temp0';
  }

  @override
  String get khatmaTitle => 'خطة الختمة';

  @override
  String get khatmaStart => 'خطّط لختمة';

  @override
  String get khatmaBody =>
      'اقرأ القرآن كاملًا بوتيرتك. تتوزع الصفحات من جديد إن فاتك يوم.';

  @override
  String khatmaDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوم',
      many: '$n يومًا',
      few: '$n أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String khatmaPerDay(int n) {
    return 'نحو $n صفحة في اليوم';
  }

  @override
  String khatmaToday(int n, int m) {
    return 'اليوم: الصفحات $n إلى $m';
  }

  @override
  String get khatmaTodayDone => 'أتممت ورد اليوم';

  @override
  String khatmaProgress(int n) {
    return 'الصفحة $n من 604';
  }

  @override
  String get khatmaFinished => 'تمّت الختمة.';

  @override
  String get khatmaStop => 'أنهِ هذه الخطة';

  @override
  String get khatmaStopBody => 'يبقى موضعك في القرآن محفوظًا.';

  @override
  String get readOptions => 'خيارات القراءة';

  @override
  String get layoutAyah => 'آية آية';

  @override
  String get ayahActions => 'علامة أو ملاحظة أو مشاركة';

  @override
  String ayahOf(int n, int m) {
    return '$n من $m';
  }

  @override
  String get layoutPages => 'صفحات';

  @override
  String get layoutScroll => 'تمرير';

  @override
  String get readingTheme => 'الورق';

  @override
  String get themeApp => 'التطبيق';

  @override
  String get themeSepia => 'دافئ';

  @override
  String get themeDark => 'داكن';

  @override
  String get themeLight => 'فاتح';

  @override
  String get themeSystem => 'الهاتف';

  @override
  String get textSize => 'حجم النص';

  @override
  String get translation => 'الترجمة';

  @override
  String get keepAwake => 'إبقاء الشاشة مضاءة';

  @override
  String get playFromHere => 'شغّل من هنا';

  @override
  String get bookmark => 'حفظ الموضع';

  @override
  String get bookmarked => 'محفوظة';

  @override
  String get noteLabel => 'ملاحظة';

  @override
  String get noteHint => 'اكتب ما تريد تذكّره';

  @override
  String get memorizeThis => 'احفظ هذه الآية';

  @override
  String get shareImage => 'مشاركة كصورة';

  @override
  String get reportIssue => 'الإبلاغ عن خطأ';

  @override
  String get sleepTimer => 'مؤقت النوم';

  @override
  String get sleepOff => 'إيقاف';

  @override
  String sleepMinutes(int n) {
    return '$n دقيقة';
  }

  @override
  String get sleepSurah => 'نهاية السورة';

  @override
  String sleepingIn(String time) {
    return 'يتوقف $time';
  }

  @override
  String get downloadSurah => 'نزّل هذه السورة';

  @override
  String get downloaded => 'منزّلة وتعمل بلا اتصال';

  @override
  String downloading(int n) {
    return 'جارٍ التنزيل $n%';
  }

  @override
  String get downloadFailed => 'توقف التنزيل. اضغط للمتابعة.';

  @override
  String get removeDownload => 'احذف التنزيل';

  @override
  String get chooseReciter => 'القارئ';

  @override
  String get play => 'تشغيل';

  @override
  String get pause => 'إيقاف مؤقت';

  @override
  String get previousAyah => 'الآية السابقة';

  @override
  String get nextAyahPlay => 'الآية التالية';

  @override
  String get sajdaHere => 'آية سجدة';

  @override
  String get credits => 'Tanzil · بيان';

  @override
  String get gardenTitle => 'البستان';

  @override
  String get gardenEmptyTitle => 'شجرتك الأولى تنتظر';

  @override
  String get gardenEmptyBody => 'كل آية تتعلمها تصير زيتونة على شجرة سورتها.';

  @override
  String get orchardTitle => 'البستان كله';

  @override
  String orchardCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n شجرة تنمو',
      many: '$n شجرة تنمو',
      few: '$n أشجار تنمو',
      two: 'شجرتان تنموان',
      one: 'شجرة واحدة تنمو',
      zero: '114 شجرة بانتظارك',
    );
    return '$_temp0';
  }

  @override
  String masteredOf(int n, int m) {
    return '$n من $m متقنة';
  }

  @override
  String get treeHint => 'اضغط زيتونة لترى آيتها.';

  @override
  String get growTree => 'اعتنِ بهذه الشجرة';

  @override
  String get oliveEmpty => 'لم تُحفظ بعد';

  @override
  String get oliveLearned => 'محفوظة';

  @override
  String get oliveMastered => 'متقنة';

  @override
  String oliveNext(String date) {
    return 'المراجعة $date';
  }

  @override
  String oliveLast(String date) {
    return 'آخر مراجعة $date';
  }

  @override
  String get learnThis => 'تعلّم هذه الآية';

  @override
  String get statsTitle => 'رحلتك';

  @override
  String statsStreakBest(int n) {
    return 'الأطول: $n';
  }

  @override
  String statsRest(int n) {
    return 'اليوم الفائت يوم راحة. بقي لك $n في هذين الأسبوعين.';
  }

  @override
  String get statsLast4 => 'آخر 4 أسابيع';

  @override
  String get legendDone => 'مارست';

  @override
  String get legendRest => 'راحة';

  @override
  String get legendExcused => 'عذر';

  @override
  String get excusedTitle => 'أيام العذر';

  @override
  String get excusedBody =>
      'اضغط يومًا لتعذر نفسك فيه. تتابعك ينتظرك، ولا تحتاج إلى ذكر السبب.';

  @override
  String get excusedToday => 'اعذرني اليوم';

  @override
  String statsLevel(int n) {
    return 'المستوى $n';
  }

  @override
  String statsToNext(int n) {
    return '$n نور للمستوى التالي';
  }

  @override
  String get statsAyahs => 'آيات محفوظة';

  @override
  String get statsMastered => 'متقنة';

  @override
  String get statsSurahs => 'سور مكتملة';

  @override
  String get statsPages => 'صفحات مقروءة';

  @override
  String get badgesTitle => 'محطات';

  @override
  String badgeOn(String date) {
    return '$date';
  }

  @override
  String get academyTitle => 'التجويد';

  @override
  String get academyIntro =>
      'ثمانية ألوان تبيّن كيفية التلاوة. اختر لونًا لتتعلمه وجرّب اختبارًا قصيرًا.';

  @override
  String get academyNote => 'الألوان وفق دليل مصحف المدينة للتجويد.';

  @override
  String get academyExamples => 'في القرآن';

  @override
  String get academyNoExamples =>
      'النص المصدر لا يوسم آية بهذا الحكم، لذا لا توجد أمثلة لعرضها.';

  @override
  String get academyQuiz => 'اختبار سريع';

  @override
  String get academyQuestion => 'أي حكم ينطبق على الحروف المظلّلة؟';

  @override
  String academyWrong(String name) {
    return 'الإجابة: $name';
  }

  @override
  String academyScore(int n, int m) {
    return '$n صحيحة من $m';
  }

  @override
  String get academyAgain => 'جولة أخرى';

  @override
  String get qalQuiz => 'هل يهتز هذا الحرف؟';

  @override
  String get qalYes => 'نعم، يهتز';

  @override
  String get qalNo => 'لا، عليه حركة';

  @override
  String get qalNote => 'لا تُحسب هنا إلا القلقلة الموسومة في النص المصدر.';

  @override
  String get moreTitle => 'المزيد';

  @override
  String get moreWorship => 'كل يوم';

  @override
  String get moreLearn => 'تعلّمك';

  @override
  String get moreApp => 'التطبيق';

  @override
  String get settings => 'الإعدادات';

  @override
  String get aboutBayan => 'عن بيان';

  @override
  String get reminders => 'التذكيرات';

  @override
  String get prayerSettings => 'المواقيت والمكان';

  @override
  String get language => 'اللغة';

  @override
  String get appearance => 'المظهر';

  @override
  String get dailyGoalSetting => 'الهدف اليومي';

  @override
  String get dailyGoalHelp => 'دروس أو مراجعات أو صفحات مقروءة';

  @override
  String get recitation => 'التلاوة';

  @override
  String get tajweedUnderline => 'خط تحت الحرف مع اللون';

  @override
  String get soundsTitle => 'الأصوات واللمس';

  @override
  String get soundsOn => 'الأصوات';

  @override
  String get soundsNote => 'صامتة دائمًا أثناء التلاوة.';

  @override
  String get volume => 'مستوى الصوت';

  @override
  String get hapticsOn => 'الاهتزاز';

  @override
  String get dataTitle => 'بياناتك';

  @override
  String get dataNote => 'كل شيء يبقى على هذا الجهاز.';

  @override
  String get exportData => 'حفظ نسخة';

  @override
  String get exportNote => 'ملف فيه تقدّمك. لا يتضمن مكانك.';

  @override
  String get importData => 'استعادة نسخة';

  @override
  String get importNote => 'من هذا التطبيق أو من موقع بيان.';

  @override
  String get importTitle => 'استبدال ما هنا؟';

  @override
  String importBody(int n) {
    return 'في الملف $n آية. سيُستبدل تقدّمك الحالي على هذا الجهاز.';
  }

  @override
  String get importAction => 'استبدال';

  @override
  String get importDone => 'استُعيد تقدّمك';

  @override
  String get importNotBayan => 'هذا ليس ملف بيان. لم يتغير شيء.';

  @override
  String get importNewer =>
      'هذا الملف من إصدار أحدث من بيان. حدّث التطبيق ثم أعد المحاولة. لم يتغير شيء.';

  @override
  String get importDamaged => 'هذا الملف تالف. لم يتغير شيء.';

  @override
  String get resetData => 'محو تقدّمي';

  @override
  String get resetTitle => 'محو كل ما حفظته هنا؟';

  @override
  String get resetBody =>
      'تُحذف الدروس والمراجعات والملاحظات والسجل من هذا الجهاز. لا يمكن التراجع. احفظ نسخة أولًا إن كنت قد تحتاجها.';

  @override
  String get resetDone => 'مُحي التقدّم';

  @override
  String get damagedNotice =>
      'تعذرت قراءة بياناتك المحفوظة. حُفظت جانبًا بأمان وبدأ التطبيق من جديد.';

  @override
  String versionLabel(String v) {
    return 'الإصدار $v';
  }

  @override
  String get aboutIntro =>
      'يعينك بيان على حفظ القرآن بالفهم والاستماع والتكرار اللطيف.';

  @override
  String get aboutMethod => 'الطريقة';

  @override
  String get aboutStep1 => 'افهم: استمع، واقرأ المعنى المنشور، وتعرّف كل كلمة.';

  @override
  String get aboutStep2 => 'رتّب: أعد بناء الآية كلمة كلمة.';

  @override
  String get aboutStep3 => 'تذكّر: اتلُ والكلمات تختفي شيئًا فشيئًا.';

  @override
  String get aboutStep4 => 'استمع: ردّد بعد القارئ بسرعتك.';

  @override
  String get aboutStep5 => 'عِشها: اختر صلاة تتلوها فيها، واكتب ملاحظة إن شئت.';

  @override
  String get aboutReview =>
      'تعود الآية بعد 2 و7 و14 و30 يومًا، ثم على فترات أطول. أنت تتلو وتحكم على نفسك، والتطبيق لا يقيّم صوتك أبدًا.';

  @override
  String get aboutPrivacy => 'الخصوصية';

  @override
  String get aboutPrivacyBody =>
      'لا حساب ولا إعلانات ولا تتبع. يبقى تقدّمك وموقعك على هذا الهاتف. لا يتصل التطبيق بالإنترنت إلا لتشغيل التلاوة أو تنزيلها، ولتنزيل تفسير تختاره، ولفحص تحديث النصوص، ولإرسال بلاغ تكتبه.';

  @override
  String get aboutSources => 'المصادر والشكر';

  @override
  String get aboutLicences => 'تراخيص البرمجيات المفتوحة';

  @override
  String get aboutTeacher => 'اطلب من معلّم مؤهل أن يستمع إلى تلاوتك.';

  @override
  String get srcText => 'نص القرآن (الرسم العثماني) دون تعديل';

  @override
  String get srcTajweed => 'علامات التجويد';

  @override
  String get srcRoots => 'الجذور والصيغ الأصلية';

  @override
  String get srcTranslation => 'الترجمة ومعاني الكلمات وتوقيتها';

  @override
  String get srcAudio => 'التلاوات';

  @override
  String get srcCities => 'المدن';

  @override
  String get srcFonts => 'الخطوط';

  @override
  String get placeTitle => 'مكانك';

  @override
  String get placeWhy => 'تُحسب المواقيت على هاتفك. موقعك لا يغادره أبدًا.';

  @override
  String get placeUse => 'استخدم موقعي';

  @override
  String get placeSearch => 'ابحث عن مدينة';

  @override
  String get placeNone => 'لم نجد المدينة. جرّب مدينة أكبر قريبة.';

  @override
  String get placeDenied => 'الموقع غير متاح لبيان. يمكنك البحث عن مدينتك.';

  @override
  String get placeOpenSettings => 'افتح الإعدادات';

  @override
  String get placeFailed => 'تعذر تحديد موقعك. ابحث عن مدينتك.';

  @override
  String placeSet(String place) {
    return 'ضُبطت المواقيت على $place';
  }

  @override
  String get wMemTitle => 'السلام عليكم';

  @override
  String get wMemBody => 'بيان مكان هادئ لحفظ القرآن وفهمه والعيش معه.';

  @override
  String get wBegin => 'لنبدأ';

  @override
  String get wGoalTitle => 'ما الذي أتى بك؟';

  @override
  String get wGoalMem => 'الحفظ';

  @override
  String get wGoalMemBody => 'كلمات قليلة كل مرة، تثبّتها مراجعات لطيفة';

  @override
  String get wGoalRead => 'القراءة';

  @override
  String get wGoalReadBody => 'ورد يومي على مهلك';

  @override
  String get wGoalBoth => 'كلاهما';

  @override
  String get wGoalBothBody => 'تعلّم قليلًا واقرأ قليلًا';

  @override
  String get wDailyTitle => 'كم في كل يوم؟';

  @override
  String get wDailyBody => 'القليل الدائم يبقى. يمكنك تغييره متى شئت.';

  @override
  String wDailyUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'دروس أو مراجعات أو صفحات',
      one: 'درس أو مراجعة أو صفحة',
    );
    return '$_temp0';
  }

  @override
  String get wPlaceTitle => 'أين تصلي؟';

  @override
  String wMethod(String name) {
    return 'طريقة الحساب: $name';
  }

  @override
  String get wChange => 'تغيير';

  @override
  String get wReadyTitle => 'بستانك جاهز';

  @override
  String get wReadyBody => 'كل آية تتعلمها تنمو زيتونة على شجرة سورتها.';

  @override
  String get wFirst => 'ابدأ بالفاتحة';

  @override
  String get wLook => 'سأتجول أولًا';

  @override
  String get wRead => 'افتح المصحف';

  @override
  String get calcMethod => 'طريقة الحساب';

  @override
  String get prNow => 'الآن';

  @override
  String prNextIn(String a, String b) {
    return '$a بعد $b';
  }

  @override
  String prMark(String a) {
    return 'سجّل أنك صليت $a';
  }

  @override
  String prMarked(String a) {
    return '$a، تمت الصلاة';
  }

  @override
  String prUnmark(String a) {
    return '$a مسجلة. اضغط للتراجع.';
  }

  @override
  String prNotYet(String a) {
    return 'لم يدخل وقت $a بعد';
  }

  @override
  String prCount(int n) {
    return '$n من 5 صلوات اليوم';
  }

  @override
  String get prAllFive => 'الصلوات الخمس اليوم';

  @override
  String get prLastThird => 'الثلث الأخير من الليل';

  @override
  String get prMonth => 'الشهر';

  @override
  String get prMonthTitle => 'مواقيت الشهر';

  @override
  String get prPrevMonth => 'الشهر السابق';

  @override
  String get prNextMonth => 'الشهر التالي';

  @override
  String get prDay => 'اليوم';

  @override
  String prMethodNote(String a) {
    return 'محسوبة على هاتفك بطريقة $a. قد يختلف مسجدك بدقائق قليلة.';
  }

  @override
  String get prAdjust => 'الطريقة والتعديل والمكان';

  @override
  String get prsPlace => 'المكان';

  @override
  String get prsMethod => 'طريقة الحساب';

  @override
  String get prsAsr => 'العصر';

  @override
  String get prsAsrShafi => 'المثل الأول (الجمهور)';

  @override
  String get prsAsrHanafi => 'المثل الثاني (الحنفية)';

  @override
  String get prsHighLat => 'المناطق البعيدة عن خط الاستواء';

  @override
  String get prsHighLatHelp => 'تستعمل في الليالي التي لا يغيب فيها الشفق.';

  @override
  String get prsAuto => 'تلقائي';

  @override
  String get prsMiddle => 'منتصف الليل';

  @override
  String get prsSeventh => 'سبع الليل';

  @override
  String get prsAngle => 'زاوية الشفق';

  @override
  String get prsOffsets => 'طابق مسجدك';

  @override
  String get prsOffsetsHelp => 'زد أو أنقص دقائق لكل صلاة.';

  @override
  String prsMinutes(String a) {
    return '$a د';
  }

  @override
  String get prsHijri => 'التاريخ الهجري';

  @override
  String get prsHijriHelp => 'عدّله إن بدأ الشهر في بلدك في يوم آخر.';

  @override
  String get prsEarlier => 'أبكر';

  @override
  String get prsLater => 'أبعد';

  @override
  String get qbTitle => 'القبلة';

  @override
  String get qbTurnRight => 'استدر يمينا';

  @override
  String get qbTurnLeft => 'استدر يسارا';

  @override
  String get qbFacing => 'أنت مستقبل القبلة';

  @override
  String qbDegrees(int n) {
    return '$n° من الشمال';
  }

  @override
  String qbDistance(String a) {
    return '$a كم إلى الكعبة';
  }

  @override
  String get qbWeak => 'البوصلة غير دقيقة الآن';

  @override
  String get qbWeakBody =>
      'ابتعد عن المعادن والمغناطيس، ثم حرّك هاتفك في الهواء على شكل الرقم 8.';

  @override
  String get qbNone => 'لا توجد قراءة بوصلة على هذا الهاتف';

  @override
  String get qbNoneBody =>
      'استعن بهذا الرسم: الشمال في الأعلى. اعرف الشمال من الشمس أو الخريطة، ثم اتجه مع السهم.';

  @override
  String get qbNeedPlace => 'اختر مكانك أولا';

  @override
  String get qbNeedPlaceBody => 'الاتجاه يعتمد على مكانك.';

  @override
  String get qbFlat => 'أمسك الهاتف بشكل أفقي';

  @override
  String get north => 'ش';

  @override
  String get tsTap => 'اضغط في أي مكان للعد';

  @override
  String tsOf(int n) {
    return 'من $n';
  }

  @override
  String get tsReached => 'اكتمل العدد';

  @override
  String tsRounds(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n دورة',
      few: '$n دورات',
      two: 'دورتان',
      one: 'دورة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get tsReset => 'ابدأ من جديد';

  @override
  String get tsResetHold => 'اضغط مطولا للبدء من جديد';

  @override
  String get tsUndo => 'أنقص واحدة';

  @override
  String get tsTarget => 'العدد';

  @override
  String get tsNoTarget => 'بلا عدد محدد';

  @override
  String get tsCustom => 'آخر';

  @override
  String get tsCustomTitle => 'اختر عددا';

  @override
  String get tsChoose => 'اختر الذكر';

  @override
  String get tsAddOwn => 'أضف ذكرك';

  @override
  String get tsOwnHint => 'اكتبه كما تقوله';

  @override
  String get tsOwnNote => 'خاص بك، بلا مرجع';

  @override
  String get tsHistory => 'السجل';

  @override
  String get tsHistoryEmpty => 'ستظهر هنا الأعداد التي أتممتها';

  @override
  String get tsHistoryEmptyBody =>
      'ابدأ من جديد أو غيّر الذكر، فيُحفظ ما عددته هنا.';

  @override
  String tsTotal(int n) {
    return '$n اليوم';
  }

  @override
  String get tsKept => 'حُفظ العدد';

  @override
  String get tsNoLook =>
      'نبضة خفيفة مع كل ضغطة، وأقوى كل 11، وطويلة عند بلوغ العدد.';

  @override
  String get adNow => 'لهذا الوقت';

  @override
  String get adDaily => 'كل يوم';

  @override
  String get adSituations => 'عند الحاجة';

  @override
  String get adFavourites => 'المفضلة';

  @override
  String get adFavEmpty => 'لا شيء هنا بعد';

  @override
  String get adFavEmptyBody => 'اضغط على القلب بجانب الدعاء ليبقى قريبا منك.';

  @override
  String get adSearch => 'ابحث بالعربية أو الإنجليزية';

  @override
  String adCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n دعاء',
      few: '$n أدعية',
      two: 'دعاءان',
      one: 'دعاء واحد',
    );
    return '$_temp0';
  }

  @override
  String adTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مرة',
      few: '$n مرات',
      two: 'مرتان',
      one: 'مرة واحدة',
    );
    return '$_temp0';
  }

  @override
  String get adDoneAll => 'تم';

  @override
  String get adDoneAllBody => 'أتممتها كلها.';

  @override
  String get adAgain => 'أعد من البداية';

  @override
  String get adSaveFav => 'أضف إلى المفضلة';

  @override
  String get adDropFav => 'أزل من المفضلة';

  @override
  String adHadith(String a, String b) {
    return '$a $b';
  }

  @override
  String adQuran(String a) {
    return 'القرآن $a';
  }

  @override
  String adLeft(int n) {
    return 'بقي $n';
  }

  @override
  String get cat_morning => 'أذكار الصباح';

  @override
  String get cat_evening => 'أذكار المساء';

  @override
  String get cat_prayer => 'بعد الصلاة';

  @override
  String get cat_sleep => 'عند النوم';

  @override
  String get cat_wake => 'عند الاستيقاظ';

  @override
  String get cat_home => 'المنزل';

  @override
  String get cat_mosque => 'المسجد';

  @override
  String get cat_food => 'الطعام والشراب';

  @override
  String get cat_travel => 'السفر';

  @override
  String get cat_distress => 'الهم والكرب';

  @override
  String get cat_choice => 'الاستخارة';

  @override
  String get cat_illness => 'المرض';

  @override
  String get cat_loss => 'المصيبة';

  @override
  String get cat_weather => 'المطر والريح';

  @override
  String get cat_people => 'مع الناس';

  @override
  String get cat_forgive => 'الاستغفار';

  @override
  String get cat_hajj => 'الحج والعمرة';

  @override
  String get rmIntro =>
      'كل شيء متوقف حتى تشغله. التذكيرات تعمل على هاتفك بدون إنترنت.';

  @override
  String get rmPrayers => 'مواقيت الصلاة';

  @override
  String get rmBefore => 'قبلها أيضا';

  @override
  String get rmBeforeNone => 'بلا تنبيه قبلها';

  @override
  String rmBeforeN(int n) {
    return 'قبلها بـ $n د';
  }

  @override
  String get rmAtTime => 'عند دخول الوقت';

  @override
  String get rmLesson => 'المراجعة والدرس';

  @override
  String get rmAnchor => 'ما تقرؤه في الصلاة';

  @override
  String get rmAnchorBody => 'من الصلوات التي اخترتها في دروسك';

  @override
  String get rmMorning => 'أذكار الصباح';

  @override
  String get rmEvening => 'أذكار المساء';

  @override
  String get rmKhatma => 'ورد الختمة';

  @override
  String get rmKhatmaNone => 'يبدأ عندما تنشئ خطة ختمة';

  @override
  String get rmKahf => 'سورة الكهف يوم الجمعة';

  @override
  String get rmStreak => 'الحفاظ على التتابع';

  @override
  String get rmStreakBody => 'فقط في يوم لم تبدأ فيه بعد';

  @override
  String get rmYours => 'يومك';

  @override
  String get rmQuiet => 'ساعات الهدوء';

  @override
  String get rmQuietBody => 'لا يصل فيها إلا تنبيه الصلاة';

  @override
  String get rmQuietLimits => 'اجعله هادئا';

  @override
  String get rmFrom => 'من';

  @override
  String get rmTo => 'إلى';

  @override
  String get rmMax => 'الحد الأقصى يوميا';

  @override
  String get rmMaxBody => 'لا تحسب الصلوات';

  @override
  String get rmTime => 'في وقت محدد';

  @override
  String get rmAfterPrayer => 'بعد صلاة';

  @override
  String rmAfterN(int n, String a) {
    return 'بعد $a بـ $n د';
  }

  @override
  String rmAfter0(String a) {
    return 'عند $a';
  }

  @override
  String get rmTest => 'اختبر التذكيرات';

  @override
  String get rmTestBody => 'شاهد ما هو مجدول بالضبط';

  @override
  String get rmNeedPlace => 'تنبيهات الصلاة تحتاج مكانك';

  @override
  String get rmAllow => 'اسمح بالإشعارات';

  @override
  String get rmAllowBody => 'لم يُسمح لبيان بإرسال الإشعارات بعد.';

  @override
  String get rmDenied =>
      'الإشعارات متوقفة لتطبيق بيان. يمكنك تشغيلها من إعدادات الهاتف.';

  @override
  String get rmOpenSettings => 'افتح الإعدادات';

  @override
  String get rmExact => 'اسمح بالأوقات الدقيقة';

  @override
  String get rmExactBody => 'بدونه قد يؤخر أندرويد التذكيرات عدة دقائق.';

  @override
  String get rmBattery => 'هل تصل التذكيرات متأخرة؟';

  @override
  String get rmBatteryBody =>
      'توقف بعض الهواتف التطبيقات لتوفير البطارية. اختر \"غير مقيد\" لتطبيق بيان في إعدادات البطارية.';

  @override
  String get rmSendNow => 'أرسل واحدا الآن';

  @override
  String get rmSendSoon => 'أرسل واحدا بعد 10 ثوان';

  @override
  String get rmSent => 'أُرسل. سيصل بعد لحظات.';

  @override
  String get rmSoon => 'أقفل الهاتف وانتظر 10 ثوان.';

  @override
  String rmPlanned(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n تذكيرا مجدولا',
      few: '$n تذكيرات مجدولة',
      two: 'تذكيران مجدولان',
      one: 'تذكير واحد مجدول',
      zero: 'لا شيء مجدول',
    );
    return '$_temp0';
  }

  @override
  String rmPlannedUntil(String a) {
    return 'يحتفظ بها الهاتف حتى $a. فتح بيان يمدد الجدول.';
  }

  @override
  String rmMismatch(int n, int m) {
    return 'لدى الهاتف $n من $m. اضغط لإعادة الجدولة.';
  }

  @override
  String get rmNothing => 'شغّل تذكيرا ليظهر هنا';

  @override
  String get rmNothingBody => 'سترى وقت كل تذكير ونصه بالضبط.';

  @override
  String get rmHeld => 'لن ترسل';

  @override
  String get rmHeldBody => 'بسبب ساعات الهدوء أو الحد اليومي';

  @override
  String get rmStatusOk => 'الإشعارات مسموحة';

  @override
  String get rmStatusExactOk => 'الأوقات الدقيقة مسموحة';

  @override
  String ntPrayer(String a) {
    return '$a';
  }

  @override
  String ntPrayerBody(String a) {
    return 'حان وقت صلاة $a';
  }

  @override
  String ntRecite(String a, String b) {
    return 'اقرأ $a في $b';
  }

  @override
  String ntBefore(String a, int n) {
    return '$a بعد $n د';
  }

  @override
  String ntBeforeBody(String a) {
    return 'عند $a';
  }

  @override
  String get ntLesson => 'دقائق هادئة';

  @override
  String get ntLessonBody => 'درسك التالي جاهز';

  @override
  String ntReviews(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مراجعة جاهزة',
      few: '$n مراجعات جاهزة',
      two: 'مراجعتان جاهزتان',
      one: 'مراجعة واحدة جاهزة',
    );
    return '$_temp0';
  }

  @override
  String get ntMorningBody => 'أذكار الصباح هنا متى شئت';

  @override
  String get ntEveningBody => 'أذكار المساء هنا متى شئت';

  @override
  String get ntKhatma => 'ورد الختمة';

  @override
  String get ntKhatmaBody => 'صفحات اليوم في انتظارك';

  @override
  String get ntKahf => 'سورة الكهف يوم الجمعة';

  @override
  String get ntKahfBody => 'افتحها واقرأ على مهلك';

  @override
  String get ntStreak => 'ما زال في اليوم متسع';

  @override
  String ntStreakBody(int n) {
    return 'مراجعة قصيرة تكمل أيامك الـ $n';
  }

  @override
  String get ntRenew => 'افتح بيان لتستمر التذكيرات';

  @override
  String get ntRenewBody => 'يحتفظ الهاتف بعدد محدود في كل مرة';

  @override
  String get ntChPrayer => 'مواقيت الصلاة';

  @override
  String get ntChDaily => 'تذكيرات يومية';

  @override
  String get wReminders => 'هل تريد تذكيرات؟';

  @override
  String get wRemindersBody =>
      'اختر ما ينفعك. سيطلب هاتفك بعدها الإذن بالإشعارات.';

  @override
  String get wRemPrayers => 'الصلوات الخمس';

  @override
  String get wRemLesson => 'درس قصير كل يوم';

  @override
  String get wRemAdhkar => 'أذكار الصباح والمساء';

  @override
  String get on => 'يعمل';

  @override
  String get off => 'متوقف';

  @override
  String get qbHere => 'الكعبة';

  @override
  String get adUndo => 'أنقص واحدة';

  @override
  String get adTapCount => 'اضغط للعد';

  @override
  String get adRead => 'قرأته';

  @override
  String get searchNone => 'لا نتائج';

  @override
  String get nextToday => 'اليوم';

  @override
  String get tomorrow => 'غدا';

  @override
  String get wgNext => 'الصلاة القادمة';

  @override
  String get wgGoal => 'هدف اليوم';

  @override
  String get wgNextDesc => 'الصلاة القادمة ووقتها';

  @override
  String get wgGoalDesc => 'دروسك ومراجعاتك اليوم';

  @override
  String get wgNoPlace => 'افتح بيان واختر مكانك';

  @override
  String get wgDone => 'تم هدف اليوم';

  @override
  String wgGo(int n, int m) {
    return '$n من $m';
  }

  @override
  String wgStreak(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n يوما',
      few: '$n أيام',
      two: 'يومان',
      one: 'يوم واحد',
    );
    return '$_temp0';
  }

  @override
  String rmAnchorAsk(String a) {
    return 'ذكّرني عند $a';
  }

  @override
  String get prPrevDay => 'اليوم السابق';

  @override
  String get prNextDay => 'اليوم التالي';

  @override
  String get less => 'أقل';

  @override
  String get more => 'أكثر';

  @override
  String get softWrong => 'ليست هذه بعد. ما الكلمة التالية؟';

  @override
  String get listenHelp => 'استمع، ثم ردد في الفاصل.';

  @override
  String get notNow => 'ليس الآن';

  @override
  String get srcDuas => 'الأدعية والأذكار';

  @override
  String get srcHadith => 'نصوص الأحاديث وأرقامها';

  @override
  String get srcMagnet => 'الشمال المغناطيسي للقبلة';

  @override
  String contentLabel(String v) {
    return 'النصوص $v';
  }

  @override
  String get srcTafsir => 'التفاسير';

  @override
  String get reportAboutAyah => 'آية';

  @override
  String get reportAboutApp => 'التطبيق';

  @override
  String get reportChooseAyah => 'اختر الآية';

  @override
  String get reportChange => 'تغيير';

  @override
  String get reportWhat => 'ما الذي يبدو خطأ؟';

  @override
  String get reportFText => 'عرض نص القرآن';

  @override
  String get reportFTajweed => 'لون التجويد';

  @override
  String get reportFTranslation => 'الترجمة';

  @override
  String get reportFWords => 'معنى كلمة';

  @override
  String get reportFAudio => 'الصوت';

  @override
  String get reportFOther => 'شيء آخر';

  @override
  String get reportPickWord => 'أي كلمة؟ (اختياري)';

  @override
  String get reportDescribe => 'ماذا لاحظت؟';

  @override
  String get reportDescribeHint => 'اكتب بالعربية أو الإنجليزية.';

  @override
  String get reportAppHint => 'ماذا حدث، وماذا كنت تتوقع؟';

  @override
  String get reportMore => 'أضف تصحيحا أو مصدرا أو وسيلة تواصل';

  @override
  String get reportFix => 'التصحيح المقترح';

  @override
  String get reportSource => 'المصدر، مثل كتاب ورقم صفحة';

  @override
  String get reportContact => 'البريد، فقط إن أردت ردا';

  @override
  String get reportSend => 'إرسال البلاغ';

  @override
  String get reportTooShort => 'بضع كلمات أخرى تساعدنا على إيجاده.';

  @override
  String get reportAlready => 'سبق أن أبلغت عن هذا بالضبط. شكرا لك.';

  @override
  String get reportThanks => 'شكرا على عنايتك';

  @override
  String get reportSentBody =>
      'وصل بلاغك. نراجع كل بلاغ على المصادر قبل تغيير أي شيء.';

  @override
  String get reportSavedBody =>
      'حفظ بلاغك على هذا الهاتف، وسيرسل عند توفر الاتصال.';

  @override
  String get reportClosedBody =>
      'حفظ بلاغك على هذا الهاتف. هذا الإصدار غير متصل بصندوق البلاغات بعد، وسيرسل عند اتصاله.';

  @override
  String get reportNumber => 'رقم البلاغ';

  @override
  String get reportCopied => 'نسخ رقم البلاغ';

  @override
  String get reportPrivacy =>
      'لا يصلنا إلا ما في هذه الصفحة مع إصدار التطبيق وإصدار النص.';

  @override
  String reportAyahOf(int n) {
    return 'الآية (1-$n)';
  }

  @override
  String emptyPlace(int n) {
    return 'موضع فارغ $n';
  }

  @override
  String get reflectAsk => 'ماذا تطلب مني هذه الآية اليوم؟';

  @override
  String get reflectNotice => 'ما الذي لفت انتباهي وأنا أقرؤها؟';

  @override
  String get reflectOwnWords => 'ماذا أريد أن أتذكر عنها؟';

  @override
  String get reflectCarry => 'متى أعود إليها في يومي؟';

  @override
  String get reflectOther => 'سؤال آخر';

  @override
  String get aboutTextsTitle => 'من أين تأتي الشروح';

  @override
  String get aboutTexts =>
      'لا يكتب بيان شروحا من عنده للقرآن. كل شرح منقول كما هو من كتاب منشور مذكور باسمه، وما لا شرح له في المصدر لا يظهر له شيء. ارجع في مسائل العقيدة والعبادة إلى معلّم مؤهل.';

  @override
  String get reportFMeaning => 'المعنى أو التفسير';

  @override
  String get reportFBenefits => 'فوائد الصفحة';

  @override
  String get reportFSurah => 'معلومات السورة';

  @override
  String get reportFSimilar => 'الآيات المتشابهة';

  @override
  String get reportFExercise => 'تمرين';

  @override
  String get readMore => 'اقرأ المزيد';

  @override
  String get readLess => 'اعرض أقل';

  @override
  String get explanationSize => 'حجم نص الشرح';

  @override
  String get arabicOnly => 'بالعربية فقط';

  @override
  String get sourceLabel => 'المصدر';

  @override
  String get textMissing => 'تعذّر فتح هذا النص.';

  @override
  String get creditAuthor => 'المؤلف';

  @override
  String get creditPublisher => 'الناشر';

  @override
  String get creditVersion => 'الإصدار';

  @override
  String get creditLicence => 'الترخيص';

  @override
  String get creditChanges => 'ما غيّره بيان';

  @override
  String get creditChangesBody => 'تنسيق العرض فقط. الكلمات كما نُشرت.';

  @override
  String get creditOpen => 'افتح المصدر';

  @override
  String get wordNoMeaning =>
      'تعذرت مطابقة كلمات هذه الآية مع المصدر يقينا، فلا يظهر لها معنى.';

  @override
  String wordTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مرة في القرآن',
      few: '$n مرات في القرآن',
      two: 'مرتان في القرآن',
      one: 'مرة واحدة في القرآن',
    );
    return '$_temp0';
  }

  @override
  String rootTimes(String a, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n مرة',
      few: '$n مرات',
      two: 'مرتان',
      one: 'مرة واحدة',
    );
    return 'الجذر $a، $_temp0';
  }

  @override
  String wordPlaces(String a) {
    return 'مواضع $a';
  }

  @override
  String rootPlaces(String a) {
    return 'الجذر $a';
  }

  @override
  String placesCount(int n, int m) {
    return 'المواضع: $n · الآيات: $m';
  }

  @override
  String get glossSource => 'المعنى الإنجليزي للكلمة: Quran Foundation';

  @override
  String get previousWord => 'الكلمة السابقة';

  @override
  String get nextWord => 'الكلمة التالية';

  @override
  String wordOf(int n, int m) {
    return 'الكلمة $n من $m';
  }

  @override
  String get openAyah => 'افتح هذه الآية';

  @override
  String get similarTitle => 'الآيات المتشابهة';

  @override
  String similarCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n آية للمقارنة',
      few: '$n آيات للمقارنة',
      two: 'آيتان للمقارنة',
      one: 'آية واحدة للمقارنة',
    );
    return '$_temp0';
  }

  @override
  String get likeSame => 'الكلمات نفسها مرة أخرى';

  @override
  String get likeNear => 'متقاربتان';

  @override
  String get likeOpening => 'تبدآن بالكلمات نفسها';

  @override
  String get likeEnding => 'تنتهيان بالكلمات نفسها';

  @override
  String get likePhrase => 'بينهما عبارة مشتركة';

  @override
  String get whatFollows => 'ما يليها';

  @override
  String get sharedWords => 'كلمات مشتركة';

  @override
  String get whereTheyPart => 'موضع الافتراق';

  @override
  String get differentWords => 'كلمات مختلفة';

  @override
  String get coverDifferences => 'غطِّ مواضع الاختلاف';

  @override
  String get showDifferences => 'أظهر مواضع الاختلاف';

  @override
  String get previousLabel => 'السابق';

  @override
  String get tafsirNoAddress => 'التنزيل غير مهيأ في هذا الإصدار من التطبيق.';

  @override
  String downloadSize(String a) {
    return '$a م.ب';
  }

  @override
  String get tafsirNothing => 'لا يوجد في هذا الكتاب نص مستقل لهذه الآية.';

  @override
  String get tafsirsTitle => 'تفاسير أطول';

  @override
  String introTitle(String a) {
    return 'عن سورة $a';
  }

  @override
  String get introPlace => 'مكان النزول';

  @override
  String get introOrder => 'ترتيب النزول';

  @override
  String get introAyahs => 'عدد الآيات';

  @override
  String get introAims => 'مقاصد السورة';

  @override
  String get introMore => 'المزيد عن السورة';

  @override
  String get introNames => 'أسماؤها';

  @override
  String get introRevelation => 'نزولها';

  @override
  String get introVirtues => 'فضائلها';

  @override
  String get introStart => 'ابدأ الآية الأولى';

  @override
  String get reasonsTitle => 'أسباب النزول';

  @override
  String get reasonTitle => 'سبب النزول';

  @override
  String benefitsTitle(int n) {
    return 'فوائد الصفحة $n';
  }

  @override
  String benefitsNote(String a, String b) {
    return 'هذه فوائد الصفحة كلها (من $a إلى $b)، لا هذه الآية وحدها.';
  }

  @override
  String get tabMeaning => 'المعنى';

  @override
  String get tabWords => 'الكلمات';

  @override
  String get tabMore => 'المزيد';

  @override
  String get tabNotes => 'ملاحظاتي';

  @override
  String get notePrivate => 'على هذا الهاتف فقط.';

  @override
  String get understandSwitch => 'الفهم';

  @override
  String get understandHelp => 'المعنى تحت كل آية. المس كلمة لترى معناها.';

  @override
  String nOfM(int n, int m) {
    return '$n من $m';
  }

  @override
  String get toMeaning => 'اقرأ المعنى';

  @override
  String get toWords => 'استكشف الكلمات';

  @override
  String get toCheck => 'اختبار قصير';

  @override
  String get toChallenge => 'آية متشابهة';

  @override
  String get hearTitle => 'استمع أولا';

  @override
  String get hearHelp => 'تابع الكلمات وأنت تسمعها.';

  @override
  String get wordsTitle => 'كلمة كلمة';

  @override
  String get wordsHelp => 'اسحب أو المس لتنتقل من كلمة إلى كلمة.';

  @override
  String get checkTitle => 'اختبار قصير';

  @override
  String get checkNone => 'لا يوجد لهذه الآية سؤال منصف، فلا سؤال.';

  @override
  String get matchTitle => 'صِل الكلمات بمعانيها';

  @override
  String get matchHelp => 'المس الكلمة ثم معناها.';

  @override
  String get pickTitle => 'أي معنى لهذه الآية؟';

  @override
  String get pickHelp => 'واحد منها لهذه الآية، والبقية لآيات أخرى من السورة.';

  @override
  String belongsTo(int n) {
    return 'هذا معنى الآية $n';
  }

  @override
  String get checkPassed => 'فهمت هذه الآية';

  @override
  String get checkAgainBody => 'اقرأ المعنى مرة أخرى متى شئت. الدرس مستمر.';

  @override
  String get checkAgain => 'أسئلة أخرى';

  @override
  String get checkMe => 'اختبر فهمي';

  @override
  String get checkDone => 'مفهومة. اختبر مرة أخرى';

  @override
  String get challengeTitle => 'آيات تشبه هذه الآية';

  @override
  String get challengeWords => 'أي الكلمات موضعها هنا؟';

  @override
  String get challengeNext => 'تتكرر هذه الكلمات في القرآن. ماذا يليها هنا؟';

  @override
  String get cueShow => 'اقرأ من المعنى';

  @override
  String get cueHide => 'أخفِ المعنى';

  @override
  String get understoodLabel => 'مفهومة';

  @override
  String understoodOf(int n, int m) {
    return 'فُهمت $n من $m';
  }

  @override
  String get statsUnderstood => 'آيات مفهومة';

  @override
  String understoodCount(int n) {
    return 'فُهمت $n';
  }

  @override
  String get chooseMeaning => 'اختر هذا المعنى';

  @override
  String get reportFApp => 'التطبيق نفسه';

  @override
  String get creditTerms => 'شروط المصدر';

  @override
  String get creditLine => 'النسبة';

  @override
  String get sourcesRow => 'كل كتاب ومصدر مع ناشره وإصداره ورخصته';

  @override
  String get sourcesIntro =>
      'كل كتاب ومصدر في بيان. اضغط على أحدها لترى إصداره ورخصته وما غيرناه.';

  @override
  String get sourcesPublished => 'شروح القرآن';

  @override
  String get sourcesOther => 'بقية المصادر';

  @override
  String get sourcesNotEndorsed =>
      'لم تراجع هذه الجهات تطبيق بيان، ولا يعني ذكرها أنها تؤيده.';
}
