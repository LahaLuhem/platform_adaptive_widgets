// Named for what it reads, not for its first enum.
// ignore_for_file: prefer-match-file-name

/// Reads the pairs table and checks it against both catalogs, before anything is generated from it.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/uri_converter.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:collection/collection.dart';

import 'rtl.dart';

/// Where each look's icons come from.
enum Catalog({required final String className, required final String library}) {
  material(className: 'Icons', library: 'package:material_ui/src/icons.dart'),
  cupertino(className: 'CupertinoIcons', library: 'package:cupertino_ui/src/icons.dart');

  /// The catalog's source, at the version the package resolves.
  Future<String> read() async {
    final path = _packageUris.uriToPath(Uri.parse(library));
    if (path == null) throw StateError("Can't find $library. Run `flutter pub get` first.");

    return await File(path).readAsString();
  }
}

/// The pairs table, which the generator reads as text.
const pairsPath = 'tool/icons/pairs.dart';

/// The glyphs table, read the same way.
const glyphsPath = 'tool/icons/glyphs.dart';

/// What the tables leave out, read the same way.
const leftOutPath = 'tool/icons/left_out.dart';

final String _root = Directory.current.absolute.path;
final String? _flutterRoot = Platform.environment['FLUTTER_ROOT'];

// The analyzer finds files by package URI, since `flutter test` can't through `Isolate`.
final UriConverter _packageUris = AnalysisContextCollection(
  includedPaths: [_root],
  // `flutter test` runs on flutter_tester, which the analyzer can't take for a Dart SDK.
  sdkPath: _flutterRoot == null ? null : '$_flutterRoot/bin/cache/dart-sdk',
).contextFor(_root).currentSession.uriConverter;

/// The repo's table, checked against the catalogs the package resolves.
Future<IconTable> loadIconTable() async {
  final (materialSource, cupertinoSource, pairsSource, glyphsSource, leftOutSource) = await (
    Catalog.material.read(),
    Catalog.cupertino.read(),
    File(pairsPath).readAsString(),
    File(glyphsPath).readAsString(),
    File(leftOutPath).readAsString(),
  ).wait;

  return readIconTable(
    pairsSource,
    glyphsSource,
    leftOutSource,
    materialIcons: readCatalog(materialSource, .material),
    cupertinoIcons: readCatalog(cupertinoSource, .cupertino),
  );
}

/// A catalog icon. `base` is the name its other styles and names share, `font` the arguments that pick
/// its font, and `fontDeclaration` the constant a copy's file declares for them.
typedef CatalogIcon = ({
  Catalog catalog,
  String name,
  int codePoint,
  String base,
  bool mirrors,
  List<String> font,
  String? fontDeclaration,
});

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

/// What the generator refuses in a table.
enum TableProblem({required final String meaning}) {
  unreadable(meaning: "isn't written as literals the generator can read"),
  borrowedIcon(meaning: 'takes an icon from outside its catalog'),
  unknownIcon(meaning: "names an icon its catalog doesn't have"),
  claimedTwice(meaning: 'shares an icon, in some style or name, with another entry'),
  pairedAndLeftOut(meaning: 'is left out, but paired too, in some style or name'),
  fillIsPlain(meaning: 'fills with its plain icon'),
  repeatsPair(meaning: 'draws what a pair already draws'),
  noRtl(meaning: "doesn't say which looks mirror it in right-to-left"),
}

/// A problem, at the entry it's in.
typedef TableIssue = ({String entry, TableProblem problem});

/// Every problem in a table, so one run names them all.
final class IconTableException(final List<TableIssue> issues) implements Exception {
  @override
  String toString() => issues.map((issue) => '${issue.entry} ${issue.problem.meaning}').join('\n');
}

/// Each icon [catalog]'s class declares in [catalogSource], by name.
Map<String, CatalogIcon> readCatalog(String catalogSource, Catalog catalog) {
  final iconFields = _parse(catalogSource).declarations
      .whereType<ClassDeclaration>()
      .singleWhere((declaration) => declaration.namePart.typeName.lexeme == catalog.className)
      .body
      .members
      .whereType<FieldDeclaration>()
      // Skips `Icons.adaptive`, which holds icons rather than being one.
      .where((field) => field.isStatic && field.fields.type?.toSource() == 'IconData');
  final catalogIcons = <String, CatalogIcon>{};
  final baseOfCodePoint = <int, String>{};
  final baseOfFamily = <String, String>{};

  for (final field in iconFields) {
    final docText = field.documentationComment?.tokens.map((token) => token.lexeme).join('\n');
    for (final iconVariable in field.fields.variables) {
      final name = iconVariable.name.lexeme;
      final (codePoint, namedArguments) = switch (iconVariable.initializer) {
        MethodInvocation(
          argumentList: ArgumentList(
            arguments: [IntegerLiteral(value: final codePoint?), ...final otherArguments],
          ),
        ) =>
          (codePoint, otherArguments.whereType<NamedArgument>()),
        _ => throw FormatException("${catalog.className}.$name isn't IconData(0x…)"),
      };
      // An icon's styles are a family, which Material's docs name. Cupertino has no styles.
      final family = switch (catalog) {
        .material =>
          _materialFamily.firstMatch(docText ?? '')?[1] ??
              (throw FormatException("${catalog.className}.$name's docs don't name its icon")),
        .cupertino => name,
      };
      final fontArguments = [
        for (final argument in namedArguments)
          if (argument.name.lexeme != _mirroring) argument,
      ];
      final spelledFamily = fontArguments
          .where((argument) => argument.name.lexeme == 'fontFamily')
          .map((argument) => argument.argumentExpression)
          .whereType<SimpleStringLiteral>()
          .firstOrNull;
      final fontConstant = '_${catalog.name}IconFont';
      catalogIcons[name] = (
        catalog: catalog,
        name: name,
        codePoint: codePoint,
        // A code point keeps the base it was first drawn under, so its other names share it.
        base: baseOfCodePoint.putIfAbsent(
          codePoint,
          () => baseOfFamily.putIfAbsent(family, () => name),
        ),
        mirrors: namedArguments.any(
          (argument) =>
              argument.name.lexeme == _mirroring &&
              argument.argumentExpression.toSource() == 'true',
        ),
        font: [
          for (final argument in fontArguments)
            '${argument.name.lexeme}: ${switch (argument.argumentExpression) {
              // The catalog names its font from inside its class, which a copy elsewhere can't.
              SimpleIdentifier(:final name) => '${catalog.className}.$name',
              // Or spells it out, which a copy's file names once instead.
              final expression when expression == spelledFamily => fontConstant,
              final expression => expression.toSource(),
            }}',
        ],
        fontDeclaration: spelledFamily == null
            ? null
            : 'const $fontConstant = ${spelledFamily.toSource()};',
      );
    }
  }

  return catalogIcons;
}

const _mirroring = 'matchTextDirection';

// Every Material style's docs say `material icon named "favorite"`, with the style after it.
final _materialFamily = RegExp('material icon named "([^"]+)"');

/// Reads the pairs and glyphs tables, and what they leave out, against each catalog's icons by name.
///
/// Throws an [IconTableException] naming every entry it can't place.
IconTable readIconTable(
  String pairsSource,
  String glyphsSource,
  String leftOutSource, {
  required Map<String, CatalogIcon> materialIcons,
  required Map<String, CatalogIcon> cupertinoIcons,
}) => _TableReader(materialIcons, cupertinoIcons).read(pairsSource, glyphsSource, leftOutSource);

CompilationUnit _parse(String source) =>
    parseString(content: source, featureSet: .latestLanguageVersion()).unit;

/// What each top-level variable in [source] is set to, by name.
Map<String, Expression?> _initializers(String source) => {
  for (final declaration in _parse(source).declarations.whereType<TopLevelVariableDeclaration>())
    for (final variable in declaration.variables.variables)
      variable.name.lexeme: variable.initializer,
};

/// Why one entry can't be read, caught where its name is known.
final class const _EntryProblem(final TableProblem problem) implements Exception;

/// An icon, whichever of its styles or names stands for it.
typedef _BaseIcon = ({Catalog catalog, String base});

final class _TableReader(
  final Map<String, CatalogIcon> _materialIcons,
  final Map<String, CatalogIcon> _cupertinoIcons,
) {
  final List<TableIssue> _issues = [];

  IconTable read(String pairsSource, String glyphsSource, String leftOutSource) {
    final iconTable = switch ((
      _initializers(pairsSource)['pairs'],
      _initializers(glyphsSource)['glyphs'],
      _initializers(leftOutSource)['leftOut'],
    )) {
      (
        SetOrMapLiteral(elements: final pairElements),
        SetOrMapLiteral(elements: final glyphElements),
        ListLiteral(elements: final leftOutElements),
      ) =>
        (
          pairs: pairElements.map(_pair).nonNulls.toList(),
          glyphs: glyphElements.map(_pair).nonNulls.toList(),
          leftOut: leftOutElements.map(_leftOut).nonNulls.toList(),
          catalogIcons: [..._materialIcons.values, ..._cupertinoIcons.values],
        ),
      _ => throw const FormatException(
        'The pairs and glyphs files need a `pairs` and a `glyphs` map, the left-out file a `leftOut` list.',
      ),
    };

    _checkClaims(iconTable);
    if (_issues.isNotEmpty) throw IconTableException(_issues);

    return iconTable;
  }

  TablePair? _pair(CollectionElement element) {
    final key = element is! MapLiteralEntry ? null : element.key;
    final getterName = key is SimpleStringLiteral ? key.value : element.toSource();

    return _guarded(getterName, () => _readPair(getterName, element));
  }

  LeftOutIcon? _leftOut(CollectionElement element) {
    final iconField = element is! RecordLiteral ? null : element.fields.firstOrNull;

    return _guarded((iconField ?? element).toSource(), () => _readLeftOut(element));
  }

  /// [readEntry]'s result, or null once its problem is reported.
  T? _guarded<T extends Object>(String entry, T Function() readEntry) {
    try {
      return readEntry();
    } on _EntryProblem catch (error) {
      _issues.add((entry: entry, problem: error.problem));

      return null;
    }
  }

  TablePair _readPair(String getterName, CollectionElement element) {
    final arguments = switch (element) {
      MapLiteralEntry(
        key: SimpleStringLiteral(),
        value: MethodInvocation(
          methodName: SimpleIdentifier(name: 'IconPair'),
          :final argumentList,
        ),
      ) =>
        argumentList.arguments,
      _ => throw const _EntryProblem(.unreadable),
    };
    final iconExpressions = arguments.whereType<Expression>().toList();
    if (iconExpressions.length != 2) throw const _EntryProblem(.unreadable);

    final namedArguments = {
      for (final argument in arguments.whereType<NamedArgument>())
        argument.name.lexeme: argument.argumentExpression,
    };
    final rtlExpression = namedArguments['rtl'];
    final fillExpression = namedArguments['fill'];
    final aliasesExpression = namedArguments['aliases'];
    final noteExpression = namedArguments['note'];

    return (
      getter: getterName,
      material: _icon(iconExpressions.first, .material),
      cupertino: _icon(iconExpressions.last, .cupertino),
      rtl: _rtl(rtlExpression),
      fill: fillExpression == null ? null : _fill(fillExpression),
      aliases: aliasesExpression == null ? const {} : _strings(aliasesExpression),
      note: noteExpression == null ? null : _string(noteExpression),
    );
  }

  LeftOutIcon _readLeftOut(CollectionElement element) => switch (element) {
    RecordLiteral(
      fields: [final PrefixedIdentifier iconIdentifier, final Expression reasonExpression],
    ) =>
      (
        icon: _icon(
          iconIdentifier,
          Catalog.values.firstWhere(
            (catalog) => catalog.className == iconIdentifier.prefix.name,
            orElse: () => throw const _EntryProblem(.borrowedIcon),
          ),
        ),
        reason: _string(reasonExpression),
      ),
    _ => throw const _EntryProblem(.unreadable),
  };

  ({CatalogIcon material, CatalogIcon cupertino}) _fill(Expression expression) =>
      switch (expression) {
        RecordLiteral(
          fields: [final Expression materialExpression, final Expression cupertinoExpression],
        ) =>
          (
            material: _icon(materialExpression, .material),
            cupertino: _icon(cupertinoExpression, .cupertino),
          ),
        _ => throw const _EntryProblem(.unreadable),
      };

  Rtl _rtl(Expression? expression) {
    final valueName = switch (expression) {
      DotShorthandPropertyAccess(:final propertyName) => propertyName.name,
      PrefixedIdentifier(prefix: SimpleIdentifier(name: 'Rtl'), :final identifier) =>
        identifier.name,
      _ => null,
    };

    return Rtl.values.asNameMap()[valueName] ?? (throw const _EntryProblem(.noRtl));
  }

  Set<String> _strings(Expression expression) => expression is SetOrMapLiteral
      ? {for (final element in expression.elements) _string(element)}
      : throw const _EntryProblem(.unreadable);

  String _string(AstNode node) =>
      node is SimpleStringLiteral ? node.value : throw const _EntryProblem(.unreadable);

  CatalogIcon _icon(Expression expression, Catalog catalog) {
    if (expression is! PrefixedIdentifier) throw const _EntryProblem(.unreadable);
    if (expression.prefix.name != catalog.className) throw const _EntryProblem(.borrowedIcon);

    final catalogIcons = switch (catalog) {
      .material => _materialIcons,
      .cupertino => _cupertinoIcons,
    };

    return catalogIcons[expression.identifier.name] ?? (throw const _EntryProblem(.unknownIcon));
  }

  void _checkClaims(IconTable iconTable) {
    final pairedIcons = _claim(iconTable.pairs);
    // Claimed apart from the pairs, so a glyph may reuse a pair's icon.
    final glyphIcons = _claim(iconTable.glyphs);
    final pairDrawings = iconTable.pairs.expand(_drawings).toSet();
    _issues.addAll(
      iconTable.glyphs
          .where((glyph) => _drawings(glyph).any(pairDrawings.contains))
          .map((glyph) => (entry: glyph.getter, problem: .repeatsPair)),
    );

    final leftOutIcons = <_BaseIcon>{};
    for (final leftOutIcon in iconTable.leftOut) {
      final icon = leftOutIcon.icon;
      final entry = '${icon.catalog.className}.${icon.name}';
      final baseIcon = (catalog: icon.catalog, base: icon.base);
      if (pairedIcons.contains(baseIcon) || glyphIcons.contains(baseIcon)) {
        _issues.add((entry: entry, problem: .pairedAndLeftOut));
      } else if (!leftOutIcons.add(baseIcon)) {
        _issues.add((entry: entry, problem: .claimedTwice));
      }
    }
  }

  /// Every icon [tablePairs] draw, reporting a fill twin that repeats its plain icon and an icon 2 of
  /// them share.
  Set<_BaseIcon> _claim(List<TablePair> tablePairs) {
    final claimedIcons = <_BaseIcon>{};
    for (final tablePair in tablePairs) {
      final fill = tablePair.fill;
      if (fill != null &&
          (fill.material.codePoint == tablePair.material.codePoint ||
              fill.cupertino.codePoint == tablePair.cupertino.codePoint)) {
        _issues.add((entry: tablePair.getter, problem: .fillIsPlain));
      }

      final baseIcons = {
        for (final catalogIcon in tablePair.icons)
          (catalog: catalogIcon.catalog, base: catalogIcon.base),
      };
      if (baseIcons.any(claimedIcons.contains)) {
        _issues.add((entry: tablePair.getter, problem: .claimedTwice));
      }
      claimedIcons.addAll(baseIcons);
    }

    return claimedIcons;
  }
}

/// What [tablePair]'s getter and its fill twin draw, by base icon, so another style repeats it too.
Set<({String material, String cupertino})> _drawings(TablePair tablePair) {
  final fill = tablePair.fill;

  return {
    (material: tablePair.material.base, cupertino: tablePair.cupertino.base),
    if (fill != null) (material: fill.material.base, cupertino: fill.cupertino.base),
  };
}
