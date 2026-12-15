/// Writes the example's list of every icon getter from a checked table.
library;

import 'getters.dart';
import 'table.dart';

/// Where the example's entries go.
const iconEntriesPath = 'example/lib/features/icons/data/icon_entries.dart';

const _pageWidth = 100;

/// [iconTable] as the example's entries: one per getter, in table order.
String iconEntriesSource(IconTable iconTable) {
  final iconNames = IconNames(iconTable.catalogIcons);
  final declarations = fontDeclarations(iconTable.getters);

  return [
    "// Generated from tool/icons/'s tables: edit those, then `dart run tool/generate_icons.dart`.",
    '',
    "import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;",
    "import 'package:flutter/widgets.dart' show IconData;",
    "import 'package:material_ui/material_ui.dart' show Icons;",
    '',
    if (declarations.isNotEmpty) ...[...declarations, ''],
    "/// A getter: its class, each look's icon and its name, and every name that leads to it.",
    'typedef IconEntry = ({',
    '  String holder,',
    '  String getter,',
    '  IconData materialIcon,',
    '  String materialName,',
    '  IconData cupertinoIcon,',
    '  String cupertinoName,',
    '  Set<String> names,',
    '});',
    '',
    '/// Every `PlatformIcons` and `PlatformGlyphs` getter, in table order.',
    'final iconEntries = <IconEntry>[',
    for (final getter in iconTable.getters)
      _entry(getter, {
        ...getter.aliases,
        ...iconNames.of(getter.material),
        ...iconNames.of(getter.cupertino),
      }),
    '];',
    '',
  ].join('\n');
}

String _entry(TableGetter getter, Set<String> otherNames) {
  final names = {getter.name, ...otherNames}.map((name) => "'$name'");
  final namesLine = '    names: {${names.join(', ')}},';

  return [
    '  (',
    "    holder: '${getter.holder}',",
    "    getter: '${getter.name}',",
    iconLine('materialIcon:', getter.material, mirrored: getter.rtl.mirrorsOn(.material)),
    "    materialName: '${getter.material.name}',",
    iconLine('cupertinoIcon:', getter.cupertino, mirrored: getter.rtl.mirrorsOn(.cupertino)),
    "    cupertinoName: '${getter.cupertino.name}',",
    if (namesLine.length <= _pageWidth)
      namesLine
    else ...[
      '    names: {',
      for (final name in names) '      $name,',
      '    },',
    ],
    '  ),',
  ].join('\n');
}
