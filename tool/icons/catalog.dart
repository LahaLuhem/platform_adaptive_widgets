/// Reads the 2 icon catalogs' source.
library;

import 'dart:io';

import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/uri_converter.dart';
import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:collection/collection.dart';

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

final String _root = Directory.current.absolute.path;
final String? _flutterRoot = Platform.environment['FLUTTER_ROOT'];

// The analyzer finds files by package URI, since `flutter test` can't through `Isolate`.
final UriConverter _packageUris = AnalysisContextCollection(
  includedPaths: [_root],
  // `flutter test` runs on flutter_tester, which the analyzer can't take for a Dart SDK.
  sdkPath: _flutterRoot == null ? null : '$_flutterRoot/bin/cache/dart-sdk',
).contextFor(_root).currentSession.uriConverter;

/// Each icon [catalog]'s class declares in [catalogSource], by name.
Map<String, CatalogIcon> readCatalog(String catalogSource, Catalog catalog) {
  final iconFields = parseString(content: catalogSource, featureSet: .latestLanguageVersion())
      .unit
      .declarations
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
