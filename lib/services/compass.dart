import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Magnetic heading in degrees; [error] is null when the phone cannot say.
class CompassReading {
  const CompassReading(this.magnetic, this.error, {this.tilt = 0});
  final double magnetic, tilt;
  final double? error;
  bool get reliable => error != null && error! <= 25;
}

/// Null means this phone gives no reading.
final compassProvider = StreamProvider.autoDispose<CompassReading?>((ref) {
  final out = StreamController<CompassReading?>();
  final late = Timer(const Duration(seconds: 3), () => out.add(null));
  final sub = const EventChannel('app.bayan/compass').receiveBroadcastStream().listen(
    (e) {
      late.cancel();
      final [h, err, tilt] = (e as List).cast<num>();
      out.add(CompassReading(h.toDouble(), err < 0 ? null : err.toDouble(), tilt: tilt.toDouble()));
    },
    onError: (_) {
      late.cancel();
      out.add(null);
    },
  );
  ref.onDispose(() {
    late.cancel();
    unawaited(sub.cancel());
    unawaited(out.close());
  });
  return out.stream;
});
