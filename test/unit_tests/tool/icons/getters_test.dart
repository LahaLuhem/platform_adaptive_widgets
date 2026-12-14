import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:bdd_framework/bdd_framework.dart';
import 'package:checks/checks.dart';

import '../../../../tool/icons/getters.dart';
import '../../../../tool/icons/rtl.dart';
import '../../../../tool/icons/table.dart';

CatalogIcon _icon(Catalog catalog, String name, int codePoint, {bool mirrors = false}) => (
  catalog: catalog,
  name: name,
  codePoint: codePoint,
  base: name,
  mirrors: mirrors,
  font: switch (catalog) {
    .material => ["fontFamily: 'MaterialIcons'"],
    .cupertino => [
      'fontFamily: CupertinoIcons.iconFont',
      'fontPackage: CupertinoIcons.iconFontPackage',
    ],
  },
);

TablePair _pair(
  String getter,
  CatalogIcon material,
  CatalogIcon cupertino, {
  Rtl rtl = .fixed,
  ({CatalogIcon material, CatalogIcon cupertino})? fill,
}) => (
  getter: getter,
  material: material,
  cupertino: cupertino,
  rtl: rtl,
  fill: fill,
  aliases: const {},
  note: null,
);

final _close = _icon(.material, 'close', 0xe001);
final _xmark = _icon(.cupertino, 'xmark', 0xf001);
final _favoriteBorder = _icon(.material, 'favorite_border', 0xe002);
final _heart = _icon(.cupertino, 'heart', 0xf002);
final _favorite = _icon(.material, 'favorite', 0xe003);
final _heartFill = _icon(.cupertino, 'heart_fill', 0xf003);

final IconTable _table = (
  pairs: [
    _pair('close', _close, _xmark),
    _pair('favorite', _favoriteBorder, _heart, fill: (material: _favorite, cupertino: _heartFill)),
  ],
  glyphs: [
    _pair(
      'ellipsis',
      _icon(.material, 'more_horiz', 0xe004),
      _icon(.cupertino, 'ellipsis', 0xf004),
    ),
  ],
  leftOut: [],
  catalogIcons: [],
);

IconTable _tableOf(List<TablePair> pairs) =>
    (pairs: pairs, glyphs: [], leftOut: [], catalogIcons: []);

CompilationUnit _parse(String source) =>
    parseString(content: source, featureSet: .latestLanguageVersion()).unit;

/// The static getters [className] declares in [source].
List<String> _getterNames(String source, String className) =>
    _parse(source).declarations
        .whereType<ClassDeclaration>()
        .singleWhere((declaration) => declaration.namePart.typeName.lexeme == className)
        .body
        .members
        .whereType<MethodDeclaration>()
        .where((member) => member.isStatic && member.isGetter)
        .map((getter) => getter.name.lexeme)
        .toList(growable: false);

const _catalogIcon = 'the catalog icon';
const _mirroredCopy = 'a mirrored copy';
const _fixedCopy = 'a fixed copy';

/// What [look]'s arm of [getterName] in [source] draws: [catalogIcon] as the catalog declares it,
/// or a copy of it, mirrored or not.
String _draws(String source, String getterName, String look, CatalogIcon catalogIcon) {
  final getterBody = _parse(source).declarations
      .whereType<ClassDeclaration>()
      .expand((declaration) => declaration.body.members)
      .whereType<MethodDeclaration>()
      .singleWhere((member) => member.name.lexeme == getterName)
      .body;
  final armExpression = switch (getterBody) {
    ExpressionFunctionBody(
      expression: SwitchExpression(
        expression: SimpleIdentifier(name: 'designLanguage'),
        :final cases,
      ),
    ) =>
      cases.singleWhere((arm) => arm.guardedPattern.pattern.toSource() == '.$look').expression,
    _ => throw StateError("$getterName doesn't switch on designLanguage"),
  };

  return switch (armExpression) {
    PrefixedIdentifier()
        when armExpression.toSource() == '${catalogIcon.catalog.className}.${catalogIcon.name}' =>
      _catalogIcon,
    InstanceCreationExpression(
      argumentList: ArgumentList(
        arguments: [IntegerLiteral(value: final codePoint), ...final namedArguments],
      ),
    )
        when codePoint == catalogIcon.codePoint &&
            namedArguments
                    .map((argument) => argument.toSource())
                    .where((argument) => !argument.startsWith('matchTextDirection'))
                    .join(', ') ==
                catalogIcon.font.join(', ') =>
      namedArguments.any((argument) => argument.toSource() == 'matchTextDirection: true')
          ? _mirroredCopy
          : _fixedCopy,
    _ => 'something else: ${armExpression.toSource()}',
  };
}

void main() {
  final feature = BddFeature('PlatformIcons getters');

  Bdd(feature)
      .scenario('writes a getter per pair and per fill twin, each drawing its catalog icons')
      .given('a table with a plain pair, a pair with a fill twin and a glyph')
      .when('the generator writes PlatformIcons')
      .then('each getter draws its Material icon on Material and its Cupertino one on Cupertino')
      .run((_) {
        final generatedSource = platformIconsSource(_table);

        check(_getterNames(generatedSource, 'PlatformIcons'))
            .deepEquals(['close', 'favorite', 'favoriteFill']);
        check([
          for (final (getter, materialIcon, cupertinoIcon) in [
            ('close', _close, _xmark),
            ('favorite', _favoriteBorder, _heart),
            ('favoriteFill', _favorite, _heartFill),
          ]) ...[
            _draws(generatedSource, getter, 'material', materialIcon),
            _draws(generatedSource, getter, 'cupertino', cupertinoIcon),
          ],
        ]).deepEquals(List.filled(6, _catalogIcon));
      });

  const rtlKey = 'rtl';
  const materialKey = 'Material draws';
  const cupertinoKey = 'Cupertino draws';
  final undo = _icon(.material, 'undo', 0xe00b, mirrors: true);
  final uturn = _icon(.cupertino, 'arrow_uturn_left', 0xf009);

  Bdd(feature)
      .scenario(
        "mirrors each look as its entry says, through the catalog's own icon where it agrees",
      )
      .given("a pair of an icon its catalog mirrors and one it doesn't, rtl: <$rtlKey>")
      .when('the generator writes PlatformIcons')
      .then('the getter draws <$materialKey> on Material and <$cupertinoKey> on Cupertino')
      .example(
        val(rtlKey, Rtl.fixed),
        val(materialKey, _fixedCopy),
        val(cupertinoKey, _catalogIcon),
      )
      .example(
        val(rtlKey, Rtl.mirrored),
        val(materialKey, _catalogIcon),
        val(cupertinoKey, _mirroredCopy),
      )
      .example(
        val(rtlKey, Rtl.mirroredOnMaterial),
        val(materialKey, _catalogIcon),
        val(cupertinoKey, _catalogIcon),
      )
      .example(
        val(rtlKey, Rtl.mirroredOnCupertino),
        val(materialKey, _fixedCopy),
        val(cupertinoKey, _mirroredCopy),
      )
      .run((context) {
        final generatedSource = platformIconsSource(
          _tableOf([_pair('undo', undo, uturn, rtl: context.example.val(rtlKey) as Rtl)]),
        );

        check([
          _draws(generatedSource, 'undo', 'material', undo),
          _draws(generatedSource, 'undo', 'cupertino', uturn),
        ]).deepEquals([context.example.val(materialKey), context.example.val(cupertinoKey)]);
      });

  Bdd(feature)
      .scenario('mirrors a fill twin as its getter')
      .given('a pair with a fill twin, mirrored on Cupertino only')
      .when('the generator writes PlatformIcons')
      .then('the twin mirrors on Cupertino too')
      .run((_) {
        final generatedSource = platformIconsSource(
          _tableOf([
            _pair(
              'favorite',
              _favoriteBorder,
              _heart,
              rtl: .mirroredOnCupertino,
              fill: (material: _favorite, cupertino: _heartFill),
            ),
          ]),
        );

        check(_draws(generatedSource, 'favoriteFill', 'cupertino', _heartFill))
            .equals(_mirroredCopy);
      });

  Bdd(feature)
      .scenario('writes each glyph into PlatformGlyphs')
      .given('a table with pairs and a glyph')
      .when('the generator writes PlatformGlyphs')
      .then('it holds the glyph and no pair')
      .run(
        (_) =>
            check(_getterNames(platformIconsSource(_table), 'PlatformGlyphs'))
                .deepEquals(['ellipsis']),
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
        final generatedSource = platformIconsSource(_tableOf([]));

        check(_parse(generatedSource).directives).isEmpty;
        check([
          _getterNames(generatedSource, 'PlatformIcons'),
          _getterNames(generatedSource, 'PlatformGlyphs'),
        ]).deepEquals([<String>[], <String>[]]);
      });
}
