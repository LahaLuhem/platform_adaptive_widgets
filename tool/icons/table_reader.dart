/// Reads the icon table and checks it against both catalogs, before anything is generated from it.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:collection/collection.dart';

import 'catalog.dart';
import 'rtl.dart';
import 'table.dart';
import 'table_problem.dart';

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

/// What each top-level variable in [source] is set to, by name.
Map<String, Expression?> _initializers(String source) => {
  for (final declaration in parseString(
    content: source,
    featureSet: .latestLanguageVersion(),
  ).unit.declarations.whereType<TopLevelVariableDeclaration>())
    for (final variable in declaration.variables.variables)
      variable.name.lexeme: variable.initializer,
};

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

/// Why one entry can't be read, caught where its name is known.
final class const _EntryProblem(final TableProblem problem) implements Exception;
