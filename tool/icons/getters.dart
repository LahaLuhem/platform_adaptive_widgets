/// Writes `PlatformIcons` and `PlatformGlyphs` from a checked table.
library;

import 'rtl.dart';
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
    "/// A release build keeps only its own look's icons ([measured]($_docs/costs.md#icon-per-look)).",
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
        _getter(
          tablePair.getter,
          tablePair.material,
          tablePair.cupertino,
          tablePair.rtl,
          note: tablePair.note,
        ),
        if (fill != null)
          _getter('${tablePair.getter}Fill', fill.material, fill.cupertino, tablePair.rtl),
      ];
    })
    .toList(growable: false);

List<String> _class(String className, List<String> getterSources) => getterSources.isEmpty
    ? ['abstract final class $className;']
    : ['abstract final class $className {', getterSources.join('\n\n'), '}'];

String _getter(
  String getterName,
  CatalogIcon materialIcon,
  CatalogIcon cupertinoIcon,
  Rtl rtl, {
  String? note,
}) {
  final mirroredLooks = rtl.mirroredLooks;

  return [
    ..._doc(
      '[Icons.${materialIcon.name}] on Material, [CupertinoIcons.${cupertinoIcon.name}] on Cupertino.'
      '${mirroredLooks == null ? '' : ' Mirrored in right-to-left on $mirroredLooks.'}',
    ),
    if (note != null) ...[_docPrefix, ..._doc(note)],
    '  static IconData get $getterName => switch (designLanguage) {',
    iconLine('.material =>', materialIcon, mirrored: rtl.mirrorsOn(.material)),
    iconLine('.cupertino =>', cupertinoIcon, mirrored: rtl.mirrorsOn(.cupertino)),
    '  };',
  ].join('\n');
}

/// [head], then [catalogIcon]: the icon itself where its own flag matches [mirrored], else a copy
/// with it. The getters' arms and the example's entries both use it, so they draw the same.
///
/// The catalogs' missing flags: https://github.com/flutter/flutter/issues/198596 (Cupertino) and
/// https://github.com/flutter/flutter/issues/198597 (Material).
String iconLine(String head, CatalogIcon catalogIcon, {required bool mirrored}) {
  final prefix = '    $head';
  if (catalogIcon.mirrors == mirrored) {
    return '$prefix ${catalogIcon.catalog.className}.${catalogIcon.name},';
  }

  final arguments = [
    '0x${catalogIcon.codePoint.toRadixString(16)}',
    ...catalogIcon.font,
    if (mirrored) 'matchTextDirection: true',
  ];
  final line = '$prefix const IconData(${arguments.join(', ')}),';

  return line.length <= _pageWidth
      ? line
      : [
          '$prefix const IconData(',
          for (final argument in arguments) '      $argument,',
          '    ),',
        ].join('\n');
}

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
