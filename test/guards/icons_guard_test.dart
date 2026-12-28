@TestOn('vm')
library;

import 'dart:io';

import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../tool/icons/entries.dart';
import '../../tool/icons/getters.dart';
import '../../tool/icons/icon_data.dart';
import '../../tool/icons/table.dart';
import '../../tool/icons/table_reader.dart';

void main() {
  group('Icons guard', () {
    late IconTable iconTable;

    setUpAll(() async {
      iconTable = await loadIconTable();
    });

    test('the committed PlatformIcons is what the generator writes from the pairs table', () {
      check(
        because:
            'Edit $pairsPath, never $platformIconsPath, then run '
            '`dart run tool/generate_icons.dart`.',
        File(platformIconsPath).readAsStringSync(),
      ).equals(platformIconsSource(iconTable));
    });

    test('the committed PlatformGlyphs is what the generator writes from the glyphs table', () {
      check(
        because:
            'Edit $glyphsPath, never $platformGlyphsPath, then run '
            '`dart run tool/generate_icons.dart`.',
        File(platformGlyphsPath).readAsStringSync(),
      ).equals(platformGlyphsSource(iconTable));
    });

    test('the committed index is what the generator writes', () {
      check(
        because:
            'Edit $pairsPath or $glyphsPath, never $iconIndexPath, then run '
            '`dart run tool/generate_icons.dart`.',
        File(iconIndexPath).readAsStringSync(),
      ).equals(iconIndexSource(iconTable));
    });

    test('the committed ledger is what the generator writes', () {
      final committed = File(iconLedgerPath).readAsStringSync();
      final ledger = iconLedgerSource(iconTable);
      final added = iconsNewSince(committed, ledger);
      final whatsNew = added.isEmpty
          ? ''
          : 'The catalogs add ${added.join(', ')}. Pair any that has a counterpart in $pairsPath or $glyphsPath. ';

      check(
        because:
            '${whatsNew}Edit $pairsPath, $glyphsPath or $leftOutPath, never $iconLedgerPath, then run '
            '`dart run tool/generate_icons.dart`.',
        committed,
      ).equals(ledger);
    });

    test("the example's entries are what the generator writes", () {
      check(
        because:
            'Edit $pairsPath or $glyphsPath, never $iconEntriesPath, then run '
            '`dart run tool/generate_icons.dart`.',
        File(iconEntriesPath).readAsStringSync(),
      ).equals(iconEntriesSource(iconTable));
    });
  });
}
