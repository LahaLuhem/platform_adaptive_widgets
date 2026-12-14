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
      fill: (
        material: (catalog: .material, name: 'favorite', codePoint: 0xe003, base: 'favorite'),
        cupertino: (catalog: .cupertino, name: 'heart_fill', codePoint: 0xf003, base: 'heart_fill'),
      ),
      aliases: {},
      note: null,
    ),
  ],
  glyphs: [],
  leftOut: [],
  catalogIcons: [],
);

CompilationUnit _parse(String source) =>
    parseString(content: source, featureSet: .latestLanguageVersion()).unit;

/// Each static getter in [source], with its arms if it switches on `designLanguage`.
List<(String, String)> _getters(String source) {
  final getterDeclarations = _parse(source).declarations
      .whereType<ClassDeclaration>()
      .single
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
      .given('a table with a plain pair and a pair with a fill twin')
      .when('the generator writes PlatformIcons')
      .then('each getter draws its Material icon on Material and its Cupertino one on Cupertino')
      .run(
        (_) => check(_getters(platformIconsSource(_table))).deepEquals([
          ('close', '.material => Icons.close, .cupertino => CupertinoIcons.xmark'),
          ('favorite', '.material => Icons.favorite_border, .cupertino => CupertinoIcons.heart'),
          ('favoriteFill', '.material => Icons.favorite, .cupertino => CupertinoIcons.heart_fill'),
        ]),
      );

  Bdd(feature)
      .scenario('an empty table still writes the class, with no import left unused')
      .given('a table with no pairs')
      .when('the generator writes PlatformIcons')
      .then('it declares the class and imports nothing')
      .run((_) {
        final generatedSource = platformIconsSource((
          pairs: [],
          glyphs: [],
          leftOut: [],
          catalogIcons: [],
        ));

        check(_parse(generatedSource).directives).isEmpty;
        check(_getters(generatedSource)).isEmpty;
      });
}
