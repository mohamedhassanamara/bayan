import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The app uses 0-9 in Arabic too.
void main() {
  test('no Arabic-Indic digits in interface text', () {
    final files = [
      File('lib/l10n/app_ar.arb'), File('assets/tajweed/rules.json'), File('assets/tajweed/colors.json'),
      ...Directory('lib').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.dart')),
      ...Directory('assets/commentary').listSync(recursive: true).whereType<File>().where((f) => f.path.endsWith('.json')),
    ];
    for (final f in files) {
      expect(RegExp('[\u0660-\u0669\u06F0-\u06F9]').hasMatch(f.readAsStringSync()), isFalse, reason: f.path);
    }
  });
}
