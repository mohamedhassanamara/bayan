import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';

import '../data/prayer.dart';
import '../data/settings.dart';
import '../domain/prayer/times.dart';

enum LocateResult { ok, denied, failed }

/// Asks the phone once, on request. The place is kept on the device only and
/// rounded to about a kilometre, which is enough for prayer times.
Future<LocateResult> locate(WidgetRef ref) async {
  final store = ref.read(settingsProvider.notifier);
  final cities = ref.read(citiesProvider.future);
  try {
    if (!await Geolocator.isLocationServiceEnabled()) return LocateResult.denied;
    var p = await Geolocator.checkPermission();
    if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
    if (p == LocationPermission.denied || p == LocationPermission.deniedForever) return LocateResult.denied;
    final pos = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(accuracy: LocationAccuracy.low, timeLimit: Duration(seconds: 15)));
    final near = nearestCity(await cities, pos.latitude, pos.longitude);
    double r(double x) => (x * 100).roundToDouble() / 100;
    store.putAll({...placeValues(near), 'lat': r(pos.latitude), 'lon': r(pos.longitude), 'zone': ''});
    return LocateResult.ok;
  } on Exception {
    return LocateResult.failed;
  }
}

/// Choosing a place also suggests the method used there.
Map<String, dynamic> placeValues(City c) => {'lat': c.lat, 'lon': c.lon, 'place': c.name, 'placeAr': c.ar, 'zone': c.zone, 'method': suggestedMethod(c.country)};
