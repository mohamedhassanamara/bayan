import 'package:bayan/features/dev/gallery.dart';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import '../support/harness.dart';

void main() {
  setUpAll(loadTestData);
  for (final l in [const Look('light', size: Size(390, 1500)), const Look('dark', size: Size(390, 1500), dark: true)]) {
    testWidgets('gallery ${l.name}', (t) async {
      await pumpLook(t, l, () => const GalleryScreen());
      await shoot(t, 'gallery_${l.name}');
    });
  }
}
