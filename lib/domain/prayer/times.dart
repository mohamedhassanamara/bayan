import 'package:adhan_dart/adhan_dart.dart' as adhan;

enum PrayerId { fajr, dhuhr, asr, maghrib, isha }

/// All instants are UTC.
class PrayerDay {
  const PrayerDay({required this.fajr, required this.sunrise, required this.dhuhr, required this.asr, required this.maghrib, required this.isha, required this.lastThird});
  final DateTime fajr, sunrise, dhuhr, asr, maghrib, isha, lastThird;
  DateTime of(PrayerId p) => switch (p) {
    PrayerId.fajr => fajr,
    PrayerId.dhuhr => dhuhr,
    PrayerId.asr => asr,
    PrayerId.maghrib => maghrib,
    PrayerId.isha => isha,
  };
}

/// How high latitudes are handled when the sun never gets low enough.
enum HighLat { auto, middleOfNight, seventhOfNight, twilightAngle }

class PrayerConfig {
  const PrayerConfig({required this.method, this.hanafi = false, this.highLat = HighLat.auto, this.offsets = const {}});
  final String method;
  final bool hanafi;
  final HighLat highLat;

  /// Minutes added per prayer.
  final Map<PrayerId, int> offsets;
}

/// Method ids offered in settings, in display order.
const calculationMethods = <String>[
  'tunisia', 'algerian', 'morocco', 'egyptian', 'ummAlQura', 'muslimWorldLeague', 'northAmerica', 'france', 'karachi', 'turkiye',
  'dubai', 'kuwait', 'qatar', 'gulfRegion', 'jordan', 'indonesian', 'singapore', 'moonsightingCommittee', 'russia', 'portugal', 'tehran', 'jafari',
];

adhan.CalculationParameters _params(String m) => switch (m) {
  'tunisia' => adhan.CalculationMethodParameters.tunisia(),
  'algerian' => adhan.CalculationMethodParameters.algerian(),
  'morocco' => adhan.CalculationMethodParameters.morocco(),
  'egyptian' => adhan.CalculationMethodParameters.egyptian(),
  'ummAlQura' => adhan.CalculationMethodParameters.ummAlQura(),
  'northAmerica' => adhan.CalculationMethodParameters.northAmerica(),
  'france' => adhan.CalculationMethodParameters.france(),
  'karachi' => adhan.CalculationMethodParameters.karachi(),
  'turkiye' => adhan.CalculationMethodParameters.turkiye(),
  'dubai' => adhan.CalculationMethodParameters.dubai(),
  'kuwait' => adhan.CalculationMethodParameters.kuwait(),
  'qatar' => adhan.CalculationMethodParameters.qatar(),
  'gulfRegion' => adhan.CalculationMethodParameters.gulfRegion(),
  'jordan' => adhan.CalculationMethodParameters.jordan(),
  'indonesian' => adhan.CalculationMethodParameters.indonesian(),
  'singapore' => adhan.CalculationMethodParameters.singapore(),
  'moonsightingCommittee' => adhan.CalculationMethodParameters.moonsightingCommittee(),
  'russia' => adhan.CalculationMethodParameters.russia(),
  'portugal' => adhan.CalculationMethodParameters.portugal(),
  'tehran' => adhan.CalculationMethodParameters.tehran(),
  'jafari' => adhan.CalculationMethodParameters.jafari(),
  _ => adhan.CalculationMethodParameters.muslimWorldLeague(),
};

({double fajr, double isha, int? ishaMinutes}) methodAngles(String m) {
  final p = _params(m);
  return (fajr: p.fajrAngle, isha: p.ishaAngle, ishaMinutes: (p.ishaInterval ?? 0) > 0 ? p.ishaInterval : null);
}

/// The method used by the country's authority, by ISO code.
String suggestedMethod(String country) => switch (country.toUpperCase()) {
  'TN' => 'tunisia',
  'DZ' => 'algerian',
  'MA' => 'morocco',
  'EG' || 'SD' || 'LY' || 'SY' || 'LB' || 'IQ' || 'PS' => 'egyptian',
  'SA' || 'YE' => 'ummAlQura',
  'US' || 'CA' => 'northAmerica',
  'FR' => 'france',
  'PK' || 'IN' || 'BD' || 'AF' => 'karachi',
  'TR' => 'turkiye',
  'AE' => 'dubai',
  'KW' => 'kuwait',
  'QA' => 'qatar',
  'BH' || 'OM' => 'gulfRegion',
  'JO' => 'jordan',
  'ID' => 'indonesian',
  'SG' || 'MY' || 'BN' => 'singapore',
  'RU' => 'russia',
  'PT' => 'portugal',
  // closest to the London Unified Timetable
  'GB' || 'IE' => 'moonsightingCommittee',
  'IR' => 'tehran',
  _ => 'muslimWorldLeague',
};

/// Offline times for a calendar date at a place.
PrayerDay prayerDay(int year, int month, int day, double lat, double lon, PrayerConfig cfg) {
  final coords = adhan.Coordinates(lat, lon);
  final p = _params(cfg.method);
  p.madhab = cfg.hanafi ? adhan.Madhab.hanafi : adhan.Madhab.shafi;
  p.highLatitudeRule = switch (cfg.highLat) {
    HighLat.auto => lat.abs() > 48 ? adhan.HighLatitudeRule.twilightAngle : adhan.HighLatitudeRule.middleOfTheNight,
    HighLat.middleOfNight => adhan.HighLatitudeRule.middleOfTheNight,
    HighLat.seventhOfNight => adhan.HighLatitudeRule.seventhOfTheNight,
    HighLat.twilightAngle => adhan.HighLatitudeRule.twilightAngle,
  };
  // Above the polar circle, use the nearest latitude that has a sunrise.
  p.polarCircleResolution = adhan.PolarCircleResolution.aqrabBalad;
  p.adjustments = {
    adhan.Prayer.fajr: cfg.offsets[PrayerId.fajr] ?? 0,
    adhan.Prayer.sunrise: 0,
    adhan.Prayer.dhuhr: cfg.offsets[PrayerId.dhuhr] ?? 0,
    adhan.Prayer.asr: cfg.offsets[PrayerId.asr] ?? 0,
    adhan.Prayer.maghrib: cfg.offsets[PrayerId.maghrib] ?? 0,
    adhan.Prayer.isha: cfg.offsets[PrayerId.isha] ?? 0,
  };
  final t = adhan.PrayerTimes(date: DateTime(year, month, day), coordinates: coords, calculationParameters: p);
  final s = adhan.SunnahTimes(t, precision: false);
  return PrayerDay(
    fajr: t.fajr.toUtc(), sunrise: t.sunrise.toUtc(), dhuhr: t.dhuhr.toUtc(), asr: t.asr.toUtc(), maghrib: t.maghrib.toUtc(), isha: t.isha.toUtc(),
    lastThird: s.lastThirdOfTheNight.toUtc(),
  );
}

double qiblaBearing(double lat, double lon) => adhan.Qibla.qibla(adhan.Coordinates(lat, lon));

/// Without a place: a plain day by the phone's own clock, for the sky only.
PrayerDay clockDay(DateTime local) {
  DateTime at(int h, int m) => DateTime(local.year, local.month, local.day, h, m).toUtc();
  return PrayerDay(fajr: at(5, 15), sunrise: at(6, 40), dhuhr: at(12, 30), asr: at(15, 45), maghrib: at(18, 30), isha: at(19, 50), lastThird: at(1, 40));
}

/// Where the sky is. [phase]: 0 deep night, 1 Fajr, 2 sunrise, 3 Dhuhr, 4 Asr,
/// 5 Maghrib, 6 Isha, 7 deep night again.
class SkyMoment {
  const SkyMoment(this.phase, this.sun, this.moon);
  final double phase;

  /// 0 at rise, 1 at set; null while below the horizon.
  final double? sun;
  final double? moon;

  /// 1 in full night, 0 by day.
  double get night => phase <= 1 ? 1 - phase * .35 : (phase < 2 ? .65 * (2 - phase) : (phase > 5 ? (phase - 5).clamp(0, 1).toDouble() : 0));
}

SkyMoment skyAt(DateTime now, PrayerDay d) {
  double frac(DateTime a, DateTime b) => (now.difference(a).inSeconds / b.difference(a).inSeconds.clamp(1, 1 << 30)).clamp(0.0, 1.0);
  double phase;
  if (now.isBefore(d.fajr)) {
    phase = frac(d.fajr.subtract(const Duration(minutes: 75)), d.fajr);
  } else if (now.isBefore(d.sunrise)) {
    phase = 1 + frac(d.fajr, d.sunrise);
  } else if (now.isBefore(d.dhuhr)) {
    final f = frac(d.sunrise, d.dhuhr);
    phase = 2 + (1 - (1 - f) * (1 - f)); // the morning brightens quickly
  } else if (now.isBefore(d.asr)) {
    final f = frac(d.dhuhr, d.asr);
    phase = 3 + f * f;
  } else if (now.isBefore(d.maghrib)) {
    final f = frac(d.asr, d.maghrib);
    phase = 4 + f * f;
  } else if (now.isBefore(d.isha)) {
    phase = 5 + frac(d.maghrib, d.isha);
  } else {
    phase = 6 + frac(d.isha, d.isha.add(const Duration(minutes: 90)));
  }
  final up = !now.isBefore(d.sunrise) && now.isBefore(d.maghrib);
  final nightStart = now.isBefore(d.sunrise) ? d.maghrib.subtract(const Duration(days: 1)) : d.maghrib;
  final nightEnd = now.isBefore(d.sunrise) ? d.sunrise : d.sunrise.add(const Duration(days: 1));
  return SkyMoment(phase, up ? frac(d.sunrise, d.maghrib) : null, up ? null : frac(nightStart, nightEnd));
}

/// The prayer being prepared for, looking into tomorrow after Isha.
({PrayerId id, DateTime at, bool tomorrow}) nextPrayer(DateTime now, PrayerDay today, PrayerDay tomorrow) {
  for (final p in PrayerId.values) {
    if (now.isBefore(today.of(p))) return (id: p, at: today.of(p), tomorrow: false);
  }
  return (id: PrayerId.fajr, at: tomorrow.fajr, tomorrow: true);
}

/// The prayer whose time it is now; null between sunrise and Dhuhr.
PrayerId? currentPrayer(DateTime now, PrayerDay d) {
  if (now.isBefore(d.fajr)) return PrayerId.isha;
  if (now.isBefore(d.sunrise)) return PrayerId.fajr;
  if (now.isBefore(d.dhuhr)) return null;
  if (now.isBefore(d.asr)) return PrayerId.dhuhr;
  if (now.isBefore(d.maghrib)) return PrayerId.asr;
  if (now.isBefore(d.isha)) return PrayerId.maghrib;
  return PrayerId.isha;
}
