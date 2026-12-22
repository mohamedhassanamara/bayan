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
}
