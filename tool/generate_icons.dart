/// Writes `PlatformIcons`, `PlatformGlyphs`, `doc/icons/`'s index and ledger, and the example's icon
/// entries from `tool/icons/`'s tables, so run it after each edit to one.
library;

import 'dart:io';

import 'icons/entries.dart';
import 'icons/getters.dart';
import 'icons/icon_data.dart';
import 'icons/table.dart';
import 'icons/table_problem.dart';
import 'icons/table_reader.dart';

Future<void> main() async {
  final IconTable iconTable;
  try {
    iconTable = await loadIconTable();
  } on IconTableException catch (error) {
    stderr.writeln(error);
    exit(1);
  }

  File(platformIconsPath).writeAsStringSync(platformIconsSource(iconTable));
  File(platformGlyphsPath).writeAsStringSync(platformGlyphsSource(iconTable));
  File(iconIndexPath).writeAsStringSync(iconIndexSource(iconTable));
  File(iconLedgerPath).writeAsStringSync(iconLedgerSource(iconTable));
  File(iconEntriesPath)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(iconEntriesSource(iconTable));
}
