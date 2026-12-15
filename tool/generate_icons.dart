/// Writes `PlatformIcons`, `PlatformGlyphs`, `doc/icons/`'s index and ledger, and the example's icon
/// entries from `tool/icons/pairs.dart`, so run it after each edit to the table.
library;

import 'dart:io';

import 'icons/entries.dart';
import 'icons/getters.dart';
import 'icons/icon_data.dart';
import 'icons/table.dart';

Future<void> main() async {
  final IconTable iconTable;
  try {
    iconTable = await loadIconTable();
  } on IconTableException catch (error) {
    stderr.writeln(error);
    exit(1);
  }

  File(platformIconsPath).writeAsStringSync(platformIconsSource(iconTable));
  File(iconIndexPath).writeAsStringSync(iconIndexSource(iconTable));
  File(iconLedgerPath).writeAsStringSync(iconLedgerSource(iconTable));
  File(iconEntriesPath)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(iconEntriesSource(iconTable));
}
