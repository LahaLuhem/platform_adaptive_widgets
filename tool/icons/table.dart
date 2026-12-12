// Named for what it reads, not for its first enum.
// ignore_for_file: prefer-match-file-name

/// Reads the pairs table and checks it against both catalogs, before anything is generated from it.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/uri_converter.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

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
const tablePath = 'tool/icons/pairs.dart';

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
  final (materialSource, cupertinoSource, tableSource) = await (
    Catalog.material.read(),
    Catalog.cupertino.read(),
    File(tablePath).readAsString(),
  ).wait;

  return readIconTable(
    tableSource,
    materialCodePoints: readCatalog(materialSource, .material),
    cupertinoCodePoints: readCatalog(cupertinoSource, .cupertino),
  );
}

/// An icon: its catalog, its name there and its glyph's code point.
typedef CatalogIcon = ({Catalog catalog, String name, int codePoint});

/// A getter's icons, as the table spells them.
typedef TablePair = ({
  String getter,
  CatalogIcon material,
  CatalogIcon cupertino,
  ({CatalogIcon material, CatalogIcon cupertino})? fill,
  Set<String> aliases,
  String? note,
});

/// An icon left out, and why.
typedef LeftOutIcon = ({CatalogIcon icon, String reason});

/// A table that passed every check.
typedef IconTable = ({List<TablePair> pairs, List<LeftOutIcon> leftOut});

/// What the generator refuses in a table.
enum TableProblem({required final String meaning}) {
  unreadable(meaning: "isn't written as literals the generator can read"),
  borrowedGlyph(meaning: 'takes an icon from outside its catalog'),
  unknownIcon(meaning: "names an icon its catalog doesn't have"),
  claimedTwice(meaning: 'draws a glyph another entry draws too'),
  pairedAndLeftOut(meaning: 'is left out, but paired too'),
}

/// A problem, at the entry it's in.
typedef TableIssue = ({String entry, TableProblem problem});

/// Every problem in a table, so one run names them all.
final class IconTableException(final List<TableIssue> issues) implements Exception {
  @override
  String toString() => issues.map((issue) => '${issue.entry} ${issue.problem.meaning}').join('\n');
}

/// Each icon [catalog]'s class declares in [catalogSource], by name, with its code point.
Map<String, int> readCatalog(String catalogSource, Catalog catalog) {
  final iconVariables = _parse(catalogSource).declarations
      .whereType<ClassDeclaration>()
      .singleWhere((declaration) => declaration.namePart.typeName.lexeme == catalog.className)
      .body
      .members
      .whereType<FieldDeclaration>()
      // Skips `Icons.adaptive`, which holds icons rather than being one.
      .where((field) => field.isStatic && field.fields.type?.toSource() == 'IconData')
      .expand((field) => field.fields.variables);

  return {
    for (final iconVariable in iconVariables)
      iconVariable.name.lexeme: switch (iconVariable.initializer) {
        MethodInvocation(
          argumentList: ArgumentList(arguments: [IntegerLiteral(value: final codePoint?), ...]),
        ) =>
          codePoint,
        _ => throw FormatException(
          "${catalog.className}.${iconVariable.name.lexeme} isn't IconData(0x…)",
        ),
      },
  };
}

/// Reads [tableSource], the pairs table, against each catalog's code points by icon name.
///
/// Throws an [IconTableException] naming every entry it can't place.
IconTable readIconTable(
  String tableSource, {
  required Map<String, int> materialCodePoints,
  required Map<String, int> cupertinoCodePoints,
}) => _TableReader(materialCodePoints, cupertinoCodePoints).read(tableSource);

CompilationUnit _parse(String source) =>
    parseString(content: source, featureSet: .latestLanguageVersion()).unit;

/// Why one entry can't be read, caught where its name is known.
final class const _EntryProblem(final TableProblem problem) implements Exception;

final class _TableReader(
  final Map<String, int> _materialCodePoints,
  final Map<String, int> _cupertinoCodePoints,
) {
  final List<TableIssue> _issues = [];

  IconTable read(String tableSource) {
    final declarations = _parse(tableSource).declarations.whereType<TopLevelVariableDeclaration>();
    final initializers = {
      for (final declaration in declarations)
        for (final variable in declaration.variables.variables)
          variable.name.lexeme: variable.initializer,
    };
    final iconTable = switch ((initializers['pairs'], initializers['leftOut'])) {
      (
        SetOrMapLiteral(elements: final pairElements),
        ListLiteral(elements: final leftOutElements),
      ) =>
        (
          pairs: pairElements.map(_pair).nonNulls.toList(),
          leftOut: leftOutElements.map(_leftOut).nonNulls.toList(),
        ),
      _ => throw const FormatException(
        'The table needs a `pairs` map literal and a `leftOut` list one.',
      ),
    };

    _checkGlyphs(iconTable);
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
    final fillExpression = namedArguments['fill'];
    final aliasesExpression = namedArguments['aliases'];
    final noteExpression = namedArguments['note'];

    return (
      getter: getterName,
      material: _icon(iconExpressions.first, .material),
      cupertino: _icon(iconExpressions.last, .cupertino),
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
            orElse: () => throw const _EntryProblem(.borrowedGlyph),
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

  Set<String> _strings(Expression expression) => expression is SetOrMapLiteral
      ? {for (final element in expression.elements) _string(element)}
      : throw const _EntryProblem(.unreadable);

  String _string(AstNode node) =>
      node is SimpleStringLiteral ? node.value : throw const _EntryProblem(.unreadable);

  CatalogIcon _icon(Expression expression, Catalog catalog) {
    if (expression is! PrefixedIdentifier) throw const _EntryProblem(.unreadable);
    if (expression.prefix.name != catalog.className) throw const _EntryProblem(.borrowedGlyph);

    final name = expression.identifier.name;
    final codePoint = switch (catalog) {
      .material => _materialCodePoints[name],
      .cupertino => _cupertinoCodePoints[name],
    };
    if (codePoint == null) throw const _EntryProblem(.unknownIcon);

    return (catalog: catalog, name: name, codePoint: codePoint);
  }

  void _checkGlyphs(IconTable iconTable) {
    final claimedGlyphs = <({Catalog catalog, int codePoint})>{};
    for (final tablePair in iconTable.pairs) {
      final fill = tablePair.fill;
      final catalogIcons = [
        tablePair.material,
        tablePair.cupertino,
        if (fill != null) ...[fill.material, fill.cupertino],
      ];
      final wereUnclaimed = [
        for (final catalogIcon in catalogIcons)
          claimedGlyphs.add((catalog: catalogIcon.catalog, codePoint: catalogIcon.codePoint)),
      ];
      if (wereUnclaimed.contains(false)) {
        _issues.add((entry: tablePair.getter, problem: .claimedTwice));
      }
    }

    _issues.addAll(
      iconTable.leftOut
          .map((leftOutIcon) => leftOutIcon.icon)
          .where(
            (icon) => claimedGlyphs.contains((catalog: icon.catalog, codePoint: icon.codePoint)),
          )
          .map(
            (icon) => (entry: '${icon.catalog.className}.${icon.name}', problem: .pairedAndLeftOut),
          ),
    );
  }
}
