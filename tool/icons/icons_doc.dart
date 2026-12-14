/// Writes `doc/icons.md` from a checked table.
library;

import 'package:collection/collection.dart';

import 'rtl.dart';
import 'table.dart';

/// Where the index and the ledger go.
const iconsDocPath = 'doc/icons.md';

/// [iconTable] as `doc/icons.md`: a row per getter, then each catalog's icons and what the table did
/// with them.
String iconsDocSource(IconTable iconTable) {
  final iconsOfCodePoint = iconTable.catalogIcons.groupListsBy(_codePoint);
  // Every name for an icon's code point, in catalog order.
  Iterable<String> namesOf(CatalogIcon catalogIcon) =>
      iconsOfCodePoint[_codePoint(catalogIcon)]!.map((icon) => icon.name);

  String indexRow(
    String getterName,
    CatalogIcon materialIcon,
    CatalogIcon cupertinoIcon,
    Rtl rtl,
    Set<String> aliases,
  ) => _row([
    _code(getterName),
    _code(materialIcon.name),
    _code(cupertinoIcon.name),
    rtl.mirroredLooks ?? '',
    {
      ...aliases,
      ...namesOf(materialIcon),
      ...namesOf(cupertinoIcon),
    }.difference({materialIcon.name, cupertinoIcon.name}).map(_code).join(', '),
  ]);

  List<String> index(String className, List<TablePair> tablePairs) {
    final rows = tablePairs
        .expand((tablePair) {
          final fill = tablePair.fill;

          return [
            indexRow(
              tablePair.getter,
              tablePair.material,
              tablePair.cupertino,
              tablePair.rtl,
              tablePair.aliases,
            ),
            if (fill != null)
              indexRow(
                '${tablePair.getter}Fill',
                fill.material,
                fill.cupertino,
                tablePair.rtl,
                const {},
              ),
          ];
        })
        .toList(growable: false);

    return [
      '<a id="index-${className.toLowerCase()}"></a>',
      '',
      '### $className',
      '',
      if (rows.isEmpty)
        'No getters yet.'
      else ...[
        '| Getter | Material | Cupertino | Mirrored in right-to-left | Also |',
        '|---|---|---|---|---|',
        ...rows,
      ],
    ];
  }

  String ledger(Catalog catalog) {
    // An icon's base is its first name, and every name for its code point labels it.
    final baseIcons = iconTable.catalogIcons
        .where((icon) => icon.catalog == catalog && icon.name == icon.base)
        .toList(growable: false);
    final pairedBases = [...iconTable.pairs, ...iconTable.glyphs]
        .expand((tablePair) => tablePair.icons)
        .where((icon) => icon.catalog == catalog)
        .map((icon) => icon.base)
        .toSet();
    final reasonOfBase = Map.fromEntries(
      iconTable.leftOut
          .where((leftOutIcon) => leftOutIcon.icon.catalog == catalog)
          .map((leftOutIcon) => MapEntry(leftOutIcon.icon.base, leftOutIcon.reason)),
    );
    final leftOutIcons = baseIcons
        .where((icon) => reasonOfBase.containsKey(icon.base))
        .toList(growable: false);
    final unseenIcons = baseIcons
        .where((icon) => !pairedBases.contains(icon.base) && !reasonOfBase.containsKey(icon.base))
        .toList(growable: false);
    String label(CatalogIcon baseIcon) => namesOf(baseIcon).map(_code).join(', ');
    final counts =
        '${baseIcons.length} icons: ${pairedBases.length} paired, ${leftOutIcons.length} left out, '
        '${unseenIcons.length} not looked at yet.';

    return [
      '<a id="ledger-${catalog.name}"></a>',
      '',
      '### ${switch (catalog) {
        .material => 'Material',
        .cupertino => 'Cupertino',
      }}',
      '',
      counts,
      if (leftOutIcons.isNotEmpty) ...[
        '',
        '| Left out | Why |',
        '|---|---|',
        for (final icon in leftOutIcons)
          _row([label(icon), reasonOfBase[icon.base]!.replaceAll('|', r'\|')]),
      ],
      if (unseenIcons.isNotEmpty) ...[
        '',
        '<details>',
        '<summary>Not looked at yet</summary>',
        '',
        for (final icon in unseenIcons) '- ${label(icon)}',
        '',
        '</details>',
      ],
    ].join('\n');
  }

  return [
    '# Icons',
    '',
    'Every `PlatformIcons` and `PlatformGlyphs` getter, and every catalog icon without one yet. The',
    'generator writes it from the [pairs table](../tool/icons/pairs.dart): search here, edit there.',
    '',
    '<a id="index"></a>',
    '',
    '## Index',
    '',
    ...index('PlatformIcons', iconTable.pairs),
    '',
    ...index('PlatformGlyphs', iconTable.glyphs),
    '',
    '<a id="ledger"></a>',
    '',
    '## Ledger',
    '',
    'Each line is one icon, with its styles and other names.',
    for (final catalog in Catalog.values) ...['', ledger(catalog)],
    '',
  ].join('\n');
}

({Catalog catalog, int codePoint}) _codePoint(CatalogIcon catalogIcon) =>
    (catalog: catalogIcon.catalog, codePoint: catalogIcon.codePoint);

String _code(String name) => '`$name`';

String _row(List<String> cells) => '| ${cells.join(' | ')} |';
