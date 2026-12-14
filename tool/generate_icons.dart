/// Writes `PlatformIcons`, `PlatformGlyphs`, `doc/icons.md` and the example's icon entries from
/// `tool/icons/pairs.dart`, so run it after each edit to the table.
library;

import 'dart:io';

import 'icons/entries.dart';
import 'icons/getters.dart';
import 'icons/icons_doc.dart';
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
  File(iconsDocPath).writeAsStringSync(iconsDocSource(iconTable));
  File(iconEntriesPath)
    ..parent.createSync(recursive: true)
    ..writeAsStringSync(iconEntriesSource(iconTable));
}
