/// What the icon table holds, once it's read.
library;

import 'package:collection/collection.dart';

import 'catalog.dart';
import 'rtl.dart';

/// The pairs table, which the generator reads as text.
const pairsPath = 'tool/icons/pairs.dart';

/// The glyphs table, read the same way.
const glyphsPath = 'tool/icons/glyphs.dart';

/// What the tables leave out, read the same way.
const leftOutPath = 'tool/icons/left_out.dart';

/// A getter's icons, as the table spells them.
typedef TablePair = ({
  String getter,
  CatalogIcon material,
  CatalogIcon cupertino,
  Rtl rtl,
  ({CatalogIcon material, CatalogIcon cupertino})? fill,
  Set<String> aliases,
  String? note,
});

/// What a pair draws.
// Named after `IconTable` below, a record, which DCM doesn't count.
// ignore: prefer-match-file-name
extension TablePairIcons on TablePair {
  /// Its icons, its fill twin's included.
  List<CatalogIcon> get icons {
    final fill = this.fill;

    return [
      material,
      cupertino,
      if (fill != null) ...[fill.material, fill.cupertino],
    ];
  }
}

/// Where a right-to-left decision mirrors.
extension RtlLooks on Rtl {
  /// Whether [catalog]'s look mirrors.
  bool mirrorsOn(Catalog catalog) => switch (this) {
    .fixed => false,
    .mirrored => true,
    .mirroredOnMaterial => catalog == .material,
    .mirroredOnCupertino => catalog == .cupertino,
  };

  /// The looks that mirror, in words, or null where neither does.
  String? get mirroredLooks => switch (this) {
    .fixed => null,
    .mirrored => 'both looks',
    .mirroredOnMaterial => 'Material',
    .mirroredOnCupertino => 'Cupertino',
  };
}

/// Every name each icon goes by: all the names its catalog gives its code point, in catalog order.
final class IconNames(final List<CatalogIcon> _catalogIcons) {
  late final Map<({Catalog catalog, int codePoint}), List<CatalogIcon>> _iconsOfCodePoint =
      _catalogIcons.groupListsBy(_codePoint);

  /// [catalogIcon]'s names, its own included.
  Iterable<String> of(CatalogIcon catalogIcon) =>
      _iconsOfCodePoint[_codePoint(catalogIcon)]!.map((icon) => icon.name);

  /// Every other name that leads to [getter]: its aliases, and both icons' names.
  Set<String> leadingTo(TableGetter getter) => {
    ...getter.aliases,
    ...of(getter.material),
    ...of(getter.cupertino),
  };

  static ({Catalog catalog, int codePoint}) _codePoint(CatalogIcon catalogIcon) =>
      (catalog: catalogIcon.catalog, codePoint: catalogIcon.codePoint);
}

/// An icon left out, and why.
typedef LeftOutIcon = ({CatalogIcon icon, String reason});

/// A table that passed every check, with every icon of the catalogs it was checked against.
typedef IconTable = ({
  List<TablePair> pairs,
  List<TablePair> glyphs,
  List<LeftOutIcon> leftOut,
  List<CatalogIcon> catalogIcons,
});

/// A getter the table makes, and the class that holds it.
typedef TableGetter = ({
  String holder,
  String name,
  CatalogIcon material,
  CatalogIcon cupertino,
  Rtl rtl,
  Set<String> aliases,
  String? note,
});

extension TableGetters on IconTable {
  /// A getter per entry and per fill twin, in table order: pairs in `PlatformIcons`, glyphs in
  /// `PlatformGlyphs`. A twin mirrors as its entry does, and its aliases and note stay with the entry.
  List<TableGetter> get getters => [
    for (final (holder, tablePairs) in [('PlatformIcons', pairs), ('PlatformGlyphs', glyphs)])
      ...tablePairs.expand((tablePair) {
        final fill = tablePair.fill;

        return [
          (
            holder: holder,
            name: tablePair.getter,
            material: tablePair.material,
            cupertino: tablePair.cupertino,
            rtl: tablePair.rtl,
            aliases: tablePair.aliases,
            note: tablePair.note,
          ),
          if (fill != null)
            (
              holder: holder,
              name: '${tablePair.getter}Fill',
              material: fill.material,
              cupertino: fill.cupertino,
              rtl: tablePair.rtl,
              aliases: const <String>{},
              note: null,
            ),
        ];
      }),
  ];
}
