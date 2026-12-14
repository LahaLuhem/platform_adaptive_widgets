/// Writes `PlatformIcons` and `PlatformGlyphs` from a checked table.
library;

import 'table.dart';

/// Where the generated getters go.
const platformIconsPath = 'lib/src/painting/platform_icons.dart';

const _pageWidth = 100;
const _docPrefix = '  ///';
const _docs = 'https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc';

/// [iconTable] as the getters' source: `PlatformIcons` from its pairs, `PlatformGlyphs` from its
/// glyphs, with a getter per entry and per fill twin, in table order.
String platformIconsSource(IconTable iconTable) {
  final iconGetters = _getters(iconTable.pairs);
  final glyphGetters = _getters(iconTable.glyphs);

  return [
    '// Generated from tool/icons/pairs.dart: edit that, then `dart run tool/generate_icons.dart`.',
    '',
    // An empty table would leave these unused.
    if (iconGetters.isNotEmpty || glyphGetters.isNotEmpty) ...[
      "import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;",
      "import 'package:flutter/widgets.dart' show IconData;",
      "import 'package:material_ui/material_ui.dart' show Icons;",
      '',
      "import '/src/utils/design_language.dart';",
      '',
    ],
    "/// Icons that draw Material's icon or Cupertino's, whichever look `designLanguage` picks. The pairs",
    '/// follow [the pairing rules]($_docs/icon_pairing.md).',
    '///',
    "/// A release build ships only its own look's icon font ([measured]($_docs/costs.md#icon-per-look)).",
    ..._class('PlatformIcons', iconGetters),
    '',
    '/// Icons that draw one shape on both looks, named by the shape ([the rules]($_docs/icon_pairing.md#glyphs)).',
    '/// [PlatformIcons] pairs by meaning instead.',
    ..._class('PlatformGlyphs', glyphGetters),
    '',
  ].join('\n');
}

/// A getter per entry in [tablePairs] and per fill twin.
List<String> _getters(List<TablePair> tablePairs) => tablePairs
    .expand((tablePair) {
      final fill = tablePair.fill;

      return [
        _getter(tablePair.getter, tablePair.material, tablePair.cupertino, note: tablePair.note),
        if (fill != null) _getter('${tablePair.getter}Fill', fill.material, fill.cupertino),
      ];
    })
    .toList(growable: false);

List<String> _class(String className, List<String> getterSources) => getterSources.isEmpty
    ? ['abstract final class $className;']
    : ['abstract final class $className {', getterSources.join('\n\n'), '}'];

String _getter(
  String getterName,
  CatalogIcon materialIcon,
  CatalogIcon cupertinoIcon, {
  String? note,
}) => [
  ..._doc(
    '[Icons.${materialIcon.name}] on Material, [CupertinoIcons.${cupertinoIcon.name}] on Cupertino.',
  ),
  if (note != null) ...[_docPrefix, ..._doc(note)],
  '  static IconData get $getterName => switch (designLanguage) {',
  '    .material => Icons.${materialIcon.name},',
  '    .cupertino => CupertinoIcons.${cupertinoIcon.name},',
  '  };',
].join('\n');

/// [text] as doc lines, each ending on the word that crosses the page width.
List<String> _doc(String text) {
  final lines = <String>[];
  final lineBuffer = StringBuffer(_docPrefix);
  for (final word in text.split(' ')) {
    lineBuffer.write(' $word');
    if (lineBuffer.length >= _pageWidth) {
      lines.add(lineBuffer.toString());
      lineBuffer
        ..clear()
        ..write(_docPrefix);
    }
  }

  if (lineBuffer.length > _docPrefix.length) lines.add(lineBuffer.toString());

  return lines;
}
