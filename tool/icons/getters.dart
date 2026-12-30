/// Writes `PlatformIcons` and `PlatformGlyphs` from a checked table, a library each.
library;

import 'catalog.dart';
import 'table.dart';

/// Where the generated `PlatformIcons` goes.
const platformIconsPath = 'lib/src/painting/platform_icons.dart';

/// Where the generated `PlatformGlyphs` goes.
const platformGlyphsPath = 'lib/src/painting/platform_glyphs.dart';

/// The formatter's, so what the generator writes is already formatted.
const pageWidth = 100;

/// What a file that names both catalogs' icons imports.
const iconImports = [
  "import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;",
  "import 'package:flutter/widgets.dart' show IconData;",
  "import 'package:material_ui/material_ui.dart' show Icons;",
];

const _docPrefix = '  ///';
const _docs = 'https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc';

/// [iconTable]'s pairs as `PlatformIcons`, in table order.
String platformIconsSource(IconTable iconTable) => _library(
  iconTable,
  tablePath: pairsPath,
  className: 'PlatformIcons',
  classDoc: [
    "/// Icons that draw Material's icon or Cupertino's, whichever look `designLanguage` picks. The pairs",
    '/// follow [the pairing rules]($_docs/icons/README.md).',
    '///',
    "/// A release build keeps only its own look's icons ([measured]($_docs/costs.md#icon-per-look)).",
  ],
);

/// [iconTable]'s glyphs as `PlatformGlyphs`, in table order.
String platformGlyphsSource(IconTable iconTable) => _library(
  iconTable,
  tablePath: glyphsPath,
  className: 'PlatformGlyphs',
  classDoc: [
    '/// Icons that draw one shape on both looks, named by the shape ([the rules]($_docs/icons/README.md#glyphs)).',
    '/// [PlatformIcons] pairs by meaning instead.',
  ],
  // For the class doc's link.
  docImport: platformIconsPath.replaceFirst('lib', ''),
);

String _library(
  IconTable iconTable, {
  required String tablePath,
  required String className,
  required List<String> classDoc,
  String? docImport,
}) {
  final getters = iconTable.getters
      .where((getter) => getter.holder == className)
      .toList(growable: false);
  final declarations = fontDeclarations(getters);

  return [
    '// Generated from $tablePath: edit that, then `dart run tool/generate_icons.dart`.',
    '// A test would only repeat that file, which the icons guard already checks.',
    '// coverage:ignore-file',
    '',
    if (docImport != null) ...["/// @docImport '$docImport';", 'library;', ''],
    // An empty class would leave these unused.
    if (getters.isNotEmpty) ...[
      ...iconImports,
      '',
      "import '/src/utils/design_language.dart';",
      '',
    ],
    if (declarations.isNotEmpty) ...[...declarations, ''],
    ...classDoc,
    if (getters.isEmpty)
      'abstract final class $className;'
    else ...[
      'abstract final class $className {',
      getters.map(_getter).join('\n\n'),
      '}',
    ],
    '',
  ].join('\n');
}

String _getter(TableGetter getter) {
  final mirroredLooks = getter.rtl.mirroredLooks;
  final note = getter.note;

  return [
    ..._doc(
      '[Icons.${getter.material.name}] on Material, [CupertinoIcons.${getter.cupertino.name}] on Cupertino.'
      '${mirroredLooks == null ? '' : ' Mirrored in right-to-left on $mirroredLooks.'}',
    ),
    if (note != null) ...[_docPrefix, ..._doc(note)],
    '  static IconData get ${getter.name} => switch (designLanguage) {',
    iconLine('.material =>', getter.material, mirrored: getter.rtl.mirrorsOn(.material)),
    iconLine('.cupertino =>', getter.cupertino, mirrored: getter.rtl.mirrorsOn(.cupertino)),
    '  };',
  ].join('\n');
}

/// The constants [getters]' copies name their fonts by, each once.
List<String> fontDeclarations(Iterable<TableGetter> getters) => {
  for (final getter in getters)
    for (final (catalogIcon, mirrored) in [
      (getter.material, getter.rtl.mirrorsOn(.material)),
      (getter.cupertino, getter.rtl.mirrorsOn(.cupertino)),
    ])
      if (_isCopied(catalogIcon, mirrored: mirrored)) ?catalogIcon.fontDeclaration,
}.toList(growable: false);

/// Whether a getter draws a copy of [catalogIcon], since its own flag isn't [mirrored].
bool _isCopied(CatalogIcon catalogIcon, {required bool mirrored}) =>
    catalogIcon.mirrors != mirrored;

/// [head], then [catalogIcon]: the icon itself where its own flag matches [mirrored], else a copy
/// with it. The getters' arms and the example's entries both use it, so they draw the same.
///
/// The catalogs' missing flags: https://github.com/flutter/flutter/issues/198596 (Cupertino) and
/// https://github.com/flutter/flutter/issues/198597 (Material).
String iconLine(String head, CatalogIcon catalogIcon, {required bool mirrored}) {
  final prefix = '    $head';
  if (!_isCopied(catalogIcon, mirrored: mirrored)) {
    return '$prefix ${catalogIcon.catalog.className}.${catalogIcon.name},';
  }

  final arguments = [
    '0x${catalogIcon.codePoint.toRadixString(16)}',
    ...catalogIcon.font,
    if (mirrored) 'matchTextDirection: true',
  ];
  final line = '$prefix const IconData(${arguments.join(', ')}),';

  return line.length <= pageWidth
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
    if (lineBuffer.length >= pageWidth) {
      lines.add(lineBuffer.toString());
      lineBuffer
        ..clear()
        ..write(_docPrefix);
    }
  }

  if (lineBuffer.length > _docPrefix.length) lines.add(lineBuffer.toString());

  return lines;
}
