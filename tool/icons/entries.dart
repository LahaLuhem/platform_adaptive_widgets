/// Writes the example's list of every icon getter from a checked table.
library;

import 'getters.dart';
import 'rtl.dart';
import 'table.dart';

/// Where the example's entries go.
const iconEntriesPath = 'example/lib/features/icons/data/icon_entries.dart';

const _pageWidth = 100;

/// [iconTable] as the example's entries: one per getter of both classes, fill twins included.
String iconEntriesSource(IconTable iconTable) {
  final iconNames = IconNames(iconTable.catalogIcons);
  Iterable<String> entries(String holder, List<TablePair> tablePairs) =>
      tablePairs.expand((tablePair) {
        final fill = tablePair.fill;

        return [
          _entry(holder, tablePair.getter, tablePair.material, tablePair.cupertino, tablePair.rtl, {
            ...tablePair.aliases,
            ...iconNames.of(tablePair.material),
            ...iconNames.of(tablePair.cupertino),
          }),
          if (fill != null)
            _entry(
              holder,
              '${tablePair.getter}Fill',
              fill.material,
              fill.cupertino,
              tablePair.rtl,
              {...iconNames.of(fill.material), ...iconNames.of(fill.cupertino)},
            ),
        ];
      });

  return [
    '// Generated from tool/icons/pairs.dart: edit that, then `dart run tool/generate_icons.dart`.',
    '',
    "import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;",
    "import 'package:flutter/widgets.dart' show IconData;",
    "import 'package:material_ui/material_ui.dart' show Icons;",
    '',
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
    ...entries('PlatformIcons', iconTable.pairs),
    ...entries('PlatformGlyphs', iconTable.glyphs),
    '];',
    '',
  ].join('\n');
}

String _entry(
  String holder,
  String getter,
  CatalogIcon materialIcon,
  CatalogIcon cupertinoIcon,
  Rtl rtl,
  Set<String> otherNames,
) {
  final names = {getter, ...otherNames}.map((name) => "'$name'");
  final namesLine = '    names: {${names.join(', ')}},';

  return [
    '  (',
    "    holder: '$holder',",
    "    getter: '$getter',",
    iconLine('materialIcon:', materialIcon, mirrored: rtl.mirrorsOn(.material)),
    "    materialName: '${materialIcon.name}',",
    iconLine('cupertinoIcon:', cupertinoIcon, mirrored: rtl.mirrorsOn(.cupertino)),
    "    cupertinoName: '${cupertinoIcon.name}',",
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
