import 'package:analyzer/dart/ast/ast.dart';
import 'package:bdd_framework/bdd_framework.dart';
import 'package:checks/checks.dart';

import '../../../../tool/icons/getters.dart';
import '../../../../tool/icons/rtl.dart';
import '../../../../tool/icons/table.dart';
import 'generated_getters.dart';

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

TablePair _pair(String getter, CatalogIcon material, CatalogIcon cupertino, {Rtl rtl = .fixed}) => (
  getter: getter,
  material: material,
  cupertino: cupertino,
  rtl: rtl,
  fill: null,
  aliases: const {},
  note: null,
);

final _close = _icon(.material, 'close', 0xe001);
final _xmark = _icon(.cupertino, 'xmark', 0xf001);
final _moreHoriz = _icon(.material, 'more_horiz', 0xe004);
final _ellipsis = _icon(.cupertino, 'ellipsis', 0xf004);

final IconTable _table = (
  pairs: [_pair('close', _close, _xmark)],
  glyphs: [_pair('ellipsis', _moreHoriz, _ellipsis)],
  leftOut: [],
  catalogIcons: [],
);

IconTable _tableOf(List<TablePair> pairs) =>
    (pairs: pairs, glyphs: [], leftOut: [], catalogIcons: []);

/// The static getters [className] declares in [source].
List<String> _getterNames(String source, String className) =>
    parseSource(source).declarations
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
  final armExpression = getterArms(source)[getterName]![look]!;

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
      .scenario("writes each of the table's getters into its class, drawing its catalog icons")
      .given('a table with a pair and a glyph')
      .when('the generator writes the getters')
      .then(
        'each class holds its getters, each drawing its Material icon on Material and its '
        'Cupertino one on Cupertino',
      )
      .run((_) {
        final generatedSource = platformIconsSource(_table);

        check([
          _getterNames(generatedSource, 'PlatformIcons'),
          _getterNames(generatedSource, 'PlatformGlyphs'),
        ]).deepEquals([
          ['close'],
          ['ellipsis'],
        ]);
        check([
          for (final (getter, materialIcon, cupertinoIcon) in [
            ('close', _close, _xmark),
            ('ellipsis', _moreHoriz, _ellipsis),
          ]) ...[
            _draws(generatedSource, getter, 'material', materialIcon),
            _draws(generatedSource, getter, 'cupertino', cupertinoIcon),
          ],
        ]).deepEquals(List.filled(4, _catalogIcon));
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

        check(parseSource(generatedSource).directives).isNotEmpty;
      });

  Bdd(feature)
      .scenario('an empty table still writes both classes, with no import left unused')
      .given('a table with no pairs and no glyphs')
      .when('the generator writes the getters')
      .then('it declares PlatformIcons and PlatformGlyphs, each empty, and imports nothing')
      .run((_) {
        final generatedSource = platformIconsSource(_tableOf([]));

        check(parseSource(generatedSource).directives).isEmpty;
        check([
          _getterNames(generatedSource, 'PlatformIcons'),
          _getterNames(generatedSource, 'PlatformGlyphs'),
        ]).deepEquals([<String>[], <String>[]]);
      });
}
