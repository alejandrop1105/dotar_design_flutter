import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The widgets draw with the design tokens, not values of their own.
void main() {
  test('the sources hardcode no color and no duration', () {
    final sources = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final file in sources) {
      final code = file.readAsStringSync();
      expect(code, isNot(contains('Color(0x')), reason: file.path);
      expect(code, isNot(contains('Duration(')), reason: file.path);
    }
  });
}
