import 'package:bdd_framework/bdd_framework.dart';
import 'package:checks/checks.dart';

import '../../../../tool/icons/catalog.dart';

void main() {
  final feature = BddFeature('Icon catalog');

  const declarationKey = 'declaration';

  Bdd(feature)
      .scenario("refuses a Material icon it can't file")
      .given('a Material catalog declaring <$declarationKey>')
      .when('the generator reads it')
      .then('it stops, rather than skip the icon or file it wrongly')
      // No doc line names the icon it's a style of.
      .example(val(declarationKey, 'static const IconData add = IconData(0xe001);'))
      .example(
        val(
          declarationKey,
          '/// material icon named "add".\nstatic const IconData add = IconData(addCodePoint);',
        ),
      )
      .run(
        (context) => check(
          () => readCatalog(
            'abstract final class Icons {\n${context.example.val(declarationKey)}\n}',
            .material,
          ),
        ).throws<FormatException>(),
      );

  const catalogKey = 'catalog';

  Bdd(feature)
      .scenario('reads every icon its catalog declares')
      .given('the <$catalogKey> catalog the package resolves')
      .when('the generator reads it')
      .then('it finds as many icons as the source declares')
      .example(val(catalogKey, Catalog.material))
      .example(val(catalogKey, Catalog.cupertino))
      .run((context) async {
        final catalog = context.example.val(catalogKey) as Catalog;
        final catalogSource = await catalog.read();

        check(
          because: 'An icon the reader skips could never be paired or left out.',
          readCatalog(catalogSource, catalog).length,
        ).equals('static const IconData '.allMatches(catalogSource).length);
      });

  Bdd(feature)
      .scenario('reads which icons its catalog mirrors')
      .given("a catalog with an icon that sets matchTextDirection and one that doesn't")
      .when('the generator reads it')
      .then('only the first mirrors')
      .run((_) {
        final catalogIcons = readCatalog('''
abstract final class CupertinoIcons {
  static const IconData back = IconData(0xf001, matchTextDirection: true);
  static const IconData xmark = IconData(0xf002);
}
''', .cupertino);

        check({
          for (final catalogIcon in catalogIcons.values) catalogIcon.name: catalogIcon.mirrors,
        }).deepEquals({'back': true, 'xmark': false});
      });

  const fontKey = 'font';
  const constantKey = 'font constant';

  Bdd(feature)
      .scenario("names each icon's font the way code outside its catalog can")
      .given('a <$catalogKey> icon declared as <$declarationKey>')
      .when('the generator reads it')
      .then('its font is <$fontKey>, and a copy declares <$constantKey>')
      .example(
        val(catalogKey, Catalog.material),
        val(
          declarationKey,
          '/// material icon named "add".\n'
          "static const IconData add = IconData(0xe001, fontFamily: 'MaterialIcons');",
        ),
        // The catalog spells its font out, so a copy names it through a constant of its own.
        val(fontKey, ['fontFamily: _materialIconFont']),
        val(constantKey, "const _materialIconFont = 'MaterialIcons';"),
      )
      .example(
        // The catalog names its font by its own constants, which a copy elsewhere has to qualify.
        val(catalogKey, Catalog.cupertino),
        val(
          declarationKey,
          'static const IconData add = '
          'IconData(0xf001, fontFamily: iconFont, fontPackage: iconFontPackage);',
        ),
        val(fontKey, [
          'fontFamily: CupertinoIcons.iconFont',
          'fontPackage: CupertinoIcons.iconFontPackage',
        ]),
        val(constantKey, null),
      )
      .run((context) {
        final catalog = context.example.val(catalogKey) as Catalog;
        final catalogIcons = readCatalog(
          'abstract final class ${catalog.className} {\n${context.example.val(declarationKey)}\n}',
          catalog,
        );

        final catalogIcon = catalogIcons['add']!;
        check(catalogIcon.font).deepEquals(context.example.val(fontKey) as List<String>);
        check(catalogIcon.fontDeclaration).equals(context.example.val(constantKey) as String?);
      });
}
