@TestOn('vm')
library;

import 'dart:io';

import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/icons/getters.dart';
import '../../tool/icons/table.dart';

void main() {
  group('PlatformIcons guard', () {
    test('the committed getters are what the generator writes from the table', () async {
      check(
        because:
            'Edit $tablePath, never $platformIconsPath, then run '
            '`dart run tool/generate_icons.dart`.',
        File(platformIconsPath).readAsStringSync(),
      ).equals(platformIconsSource(await loadIconTable()));
    });
  });
}
