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
  String get skip => 'تخطٍّ';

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
  String get themeLabel => 'ما تقوله الآية';

  @override
  String get languageNote => 'في اللغة';

  @override
  String get similarNote => 'ما يشبهها';

  @override
  String get reflectionLabel => 'فكرة ترافقك';

  @override
  String get suggestionTag => 'اقتراح';

  @override
  String get aiLabel => 'كُتب بالذكاء الاصطناعي من التفاسير أدناه. وجدت خطأ؟';

  @override
  String get aiReport => 'أبلغ عنه';

  @override
  String get sourcesLabel => 'المصادر';

  @override
  String get noCardNote =>
      'لا يوجد تعليق على هذه الآية بعد. الدرس كامل من دونه.';

  @override
  String get genericQ1 => 'أي كلمة بقيت معك، ولماذا؟';

  @override
  String get genericQ2 => 'كيف تصوغ معنى هذه الآية بكلماتك؟';

  @override
  String get genericQ3 => 'إلى ماذا تلفت هذه الآية انتباهك اليوم؟';

  @override
  String get genericQ4 => 'متى في يومك يمكنك أن تتذكر هذه الآية؟';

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
  String get prayerAnchorHelp => 'يمكننا تذكيرك عند تلك الصلاة.';

  @override
  String get actionsTitle => 'عمل صغير';

  @override
  String get actionDefault1 => 'اتلُ هذه الآية على أحد أهل بيتك';

  @override
  String get actionDefault2 => 'اقرأها بتأنٍّ مرة قبل النوم';

  @override
  String get actionDefault3 => 'تأمّل كلمة منها وأنت خارج';

  @override
  String get journalTitle => 'ملاحظة لنفسك';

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
  String get ruleHowTo => 'كيفية النطق';

  @override
  String get ruleMistake => 'خطأ شائع';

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
  String get khatmaFinished => 'تمّت الختمة. تقبّل الله منك.';

  @override
  String get khatmaStop => 'أنهِ هذه الخطة';

  @override
  String get khatmaStopBody => 'يبقى موضعك في القرآن محفوظًا.';

  @override
  String get readOptions => 'خيارات القراءة';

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
  String get commentary => 'التعليق';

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
  String get qalLetters => 'حروف القلقلة الخمسة';

  @override
  String get qalLettersBody =>
      'القاف والطاء والباء والجيم والدال، ويجمعها قولهم: «قُطْبُ جَد».';

  @override
  String get qalLevels => 'ثلاث مراتب';

  @override
  String get qalLevelsBody =>
      'الصغرى: في وسط الكلمة أو العبارة، اهتزاز خفيف. الوسطى: عند الوقف على الحرف دون تشديد، اهتزاز واضح. الكبرى: عند الوقف على حرف مشدّد، وهي أقوى القلقلة.';

  @override
  String get qalHow => 'كيف تؤديها';

  @override
  String get qalHowBody =>
      'أغلق الحرف تمامًا ثم أطلقه باهتزاز صغير في الصوت. لا تُضِف حركة؛ القلقلة نبضة لا فتحة ولا كسرة.';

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
  String get aboutStep1 => 'افهم: اقرأ المعنى وتعرّف كل كلمة وجذرها.';

  @override
  String get aboutStep2 => 'رتّب: أعد بناء الآية كلمة كلمة.';

  @override
  String get aboutStep3 => 'تذكّر: اتلُ والكلمات تختفي شيئًا فشيئًا.';

  @override
  String get aboutStep4 => 'استمع: ردّد بعد القارئ بسرعتك.';

  @override
  String get aboutStep5 => 'عِشها: اختر صلاة تتلوها فيها وعملًا صغيرًا.';

  @override
  String get aboutReview =>
      'تعود الآية بعد 2 و7 و14 و30 يومًا، ثم على فترات أطول. أنت تتلو وتحكم على نفسك، والتطبيق لا يقيّم صوتك أبدًا.';

  @override
  String get aboutAiTitle => 'عن التعليق';

  @override
  String get aboutAi =>
      'التعليقات مكتوبة بالذكاء الاصطناعي من تفاسير منشورة تذكرها كل بطاقة. لم يراجعها علماء. ارجع في مسائل العقيدة والعبادة إلى معلّم مؤهل.';

  @override
  String get aboutPrivacy => 'الخصوصية';

  @override
  String get aboutPrivacyBody =>
      'لا حساب ولا إعلانات ولا تتبع. يبقى تقدّمك وموقعك على هذا الهاتف. لا يتصل التطبيق بالإنترنت إلا لتشغيل التلاوة أو تنزيلها، ولفحص التعليقات الجديدة، ولإرسال بلاغ تكتبه.';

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
}
