import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:bdd_framework/bdd_framework.dart';
import 'package:checks/checks.dart';

import '../../../../tool/icons/getters.dart';
import '../../../../tool/icons/table.dart';

const IconTable _table = (
  pairs: [
    (
      getter: 'close',
      material: (catalog: .material, name: 'close', codePoint: 0xe001, base: 'close'),
      cupertino: (catalog: .cupertino, name: 'xmark', codePoint: 0xf001, base: 'xmark'),
      rtl: .fixed,
      fill: null,
      aliases: {},
      note: null,
    ),
    (
      getter: 'favorite',
      material: (
        catalog: .material,
        name: 'favorite_border',
        codePoint: 0xe002,
        base: 'favorite_border',
      ),
      cupertino: (catalog: .cupertino, name: 'heart', codePoint: 0xf002, base: 'heart'),
      rtl: .fixed,
      fill: (
        material: (catalog: .material, name: 'favorite', codePoint: 0xe003, base: 'favorite'),
        cupertino: (catalog: .cupertino, name: 'heart_fill', codePoint: 0xf003, base: 'heart_fill'),
      ),
      aliases: {},
      note: null,
    ),
  ],
  glyphs: [
    (
      getter: 'ellipsis',
      material: (catalog: .material, name: 'more_horiz', codePoint: 0xe004, base: 'more_horiz'),
      cupertino: (catalog: .cupertino, name: 'ellipsis', codePoint: 0xf004, base: 'ellipsis'),
      rtl: .fixed,
      fill: null,
      aliases: {},
      note: null,
    ),
  ],
  leftOut: [],
  catalogIcons: [],
);

CompilationUnit _parse(String source) =>
    parseString(content: source, featureSet: .latestLanguageVersion()).unit;

/// Each static getter of [className] in [source], with its arms if it switches on `designLanguage`.
List<(String, String)> _getters(String source, String className) {
  final getterDeclarations = _parse(source).declarations
      .whereType<ClassDeclaration>()
      .singleWhere((declaration) => declaration.namePart.typeName.lexeme == className)
      .body
      .members
      .whereType<MethodDeclaration>()
      .where((member) => member.isStatic && member.isGetter);

  return [
    for (final getterDeclaration in getterDeclarations)
      (
        getterDeclaration.name.lexeme,
        switch (getterDeclaration.body) {
          ExpressionFunctionBody(
            expression: SwitchExpression(
              expression: SimpleIdentifier(name: 'designLanguage'),
              :final cases,
            ),
          ) =>
            cases.map((arm) => arm.toSource()).join(', '),
          _ => '',
        },
      ),
  ];
}

void main() {
  final feature = BddFeature('PlatformIcons getters');

  Bdd(feature)
      .scenario('writes a getter per pair and per fill twin, each switching on designLanguage')
      .given('a table with a plain pair, a pair with a fill twin and a glyph')
      .when('the generator writes PlatformIcons')
      .then('each getter draws its Material icon on Material and its Cupertino one on Cupertino')
      .run(
        (_) => check(_getters(platformIconsSource(_table), 'PlatformIcons')).deepEquals([
          ('close', '.material => Icons.close, .cupertino => CupertinoIcons.xmark'),
          ('favorite', '.material => Icons.favorite_border, .cupertino => CupertinoIcons.heart'),
          ('favoriteFill', '.material => Icons.favorite, .cupertino => CupertinoIcons.heart_fill'),
        ]),
      );

  Bdd(feature)
      .scenario('writes each glyph into PlatformGlyphs')
      .given('a table with pairs and a glyph')
      .when('the generator writes PlatformGlyphs')
      .then('the glyph draws its Material icon on Material and its Cupertino one on Cupertino')
      .run(
        (_) => check(_getters(platformIconsSource(_table), 'PlatformGlyphs')).deepEquals([
          ('ellipsis', '.material => Icons.more_horiz, .cupertino => CupertinoIcons.ellipsis'),
        ]),
      );

  Bdd(feature)
      .scenario('a table with only glyphs still imports what they draw')
      .given('a table with a glyph and no pairs')
      .when('the generator writes the getters')
      .then('it imports the catalogs and designLanguage')
      .run((_) {
        final generatedSource = platformIconsSource((
          pairs: [],
          glyphs: _table.glyphs,
          leftOut: [],
          catalogIcons: [],
        ));

        check(_parse(generatedSource).directives).isNotEmpty;
      });

  Bdd(feature)
      .scenario('an empty table still writes both classes, with no import left unused')
      .given('a table with no pairs and no glyphs')
      .when('the generator writes the getters')
      .then('it declares PlatformIcons and PlatformGlyphs, each empty, and imports nothing')
      .run((_) {
        final generatedSource = platformIconsSource((
          pairs: [],
          glyphs: [],
          leftOut: [],
          catalogIcons: [],
        ));

        check(_parse(generatedSource).directives).isEmpty;
        check([
          _getters(generatedSource, 'PlatformIcons'),
          _getters(generatedSource, 'PlatformGlyphs'),
        ]).deepEquals([<(String, String)>[], <(String, String)>[]]);
      });
}
