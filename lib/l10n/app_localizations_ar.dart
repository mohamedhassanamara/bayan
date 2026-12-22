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
}
