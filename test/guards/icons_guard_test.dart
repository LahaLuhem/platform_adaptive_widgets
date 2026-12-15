@TestOn('vm')
library;

import 'dart:io';

import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/icons/entries.dart';
import '../../tool/icons/getters.dart';
import '../../tool/icons/icon_data.dart';
import '../../tool/icons/table.dart';

void main() {
  group('Icons guard', () {
    late IconTable iconTable;

    setUpAll(() async {
      iconTable = await loadIconTable();
    });

    test('the committed getters are what the generator writes from the table', () {
      check(
        because:
            'Edit $tablePath, never $platformIconsPath, then run '
            '`dart run tool/generate_icons.dart`.',
        File(platformIconsPath).readAsStringSync(),
      ).equals(platformIconsSource(iconTable));
    });

    test('the committed index is what the generator writes', () {
      check(
        because:
            'Edit $tablePath, never $iconIndexPath, then run `dart run tool/generate_icons.dart`.',
        File(iconIndexPath).readAsStringSync(),
      ).equals(iconIndexSource(iconTable));
    });

    test('the committed ledger is what the generator writes', () {
      check(
        because:
            'Edit $tablePath or $leftOutPath, never $iconLedgerPath. A catalog release changes it '
            'too, so run '
            '`flutter pub upgrade`, then `dart run tool/generate_icons.dart`.',
        File(iconLedgerPath).readAsStringSync(),
      ).equals(iconLedgerSource(iconTable));
    });

    test("the example's entries are what the generator writes", () {
      check(
        because:
            'Edit $tablePath, never $iconEntriesPath, then run `dart run tool/generate_icons.dart`.',
        File(iconEntriesPath).readAsStringSync(),
      ).equals(iconEntriesSource(iconTable));
    });
  });
}
