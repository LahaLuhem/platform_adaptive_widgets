import 'package:bdd_framework/bdd_framework.dart';
import 'package:checks/checks.dart';

import '../../../../tool/icons/rtl.dart';
import '../../../../tool/icons/table.dart';
import 'fake_icons.dart';

void main() {
  final feature = BddFeature('Icon table');
  final spelledTable = readFakeTable(
    pairsSource: '''
      'close': IconPair(Icons.close, CupertinoIcons.xmark, rtl: .fixed, aliases: {'cancel'}),
      'favorite': IconPair(
        Icons.favorite_border,
        CupertinoIcons.heart,
        rtl: .mirroredOnCupertino,
        fill: (Icons.favorite, CupertinoIcons.heart_fill),
        aliases: {'like'},
        note: 'A heart means favourite on both',
      ),
    ''',
    // Spelled out, which the table may do instead of the shorthand.
    glyphsSource:
        "'ellipsis': IconPair(Icons.more_horiz, CupertinoIcons.ellipsis, rtl: Rtl.mirrored)",
    leftOutSource: "(Icons.add_box, 'no Cupertino counterpart')",
  );

  Bdd(feature)
      .scenario('reads back every icon, name, reason and right-to-left decision the table spells')
      .given('a table with a plain pair, a pair with a fill twin, a glyph and a left-out icon')
      .when('the generator reads it')
      .then('it gets each of them as written')
      .run((_) {
        final iconTable = spelledTable;

        check([
          for (final tablePair in iconTable.pairs)
            (
              tablePair.getter,
              tablePair.material.name,
              tablePair.cupertino.name,
              tablePair.fill?.material.name,
              tablePair.fill?.cupertino.name,
              tablePair.note,
            ),
        ]).deepEquals([
          ('close', 'close', 'xmark', null, null, null),
          (
            'favorite',
            'favorite_border',
            'heart',
            'favorite',
            'heart_fill',
            'A heart means favourite on both',
          ),
        ]);
        check([for (final tablePair in iconTable.pairs) tablePair.aliases]).deepEquals([
          {'cancel'},
          {'like'},
        ]);
        check([
          for (final glyph in iconTable.glyphs)
            (glyph.getter, glyph.material.name, glyph.cupertino.name),
        ]).deepEquals([('ellipsis', 'more_horiz', 'ellipsis')]);
        check([
          for (final leftOutIcon in iconTable.leftOut) (leftOutIcon.icon.name, leftOutIcon.reason),
        ]).deepEquals([('add_box', 'no Cupertino counterpart')]);
        check([
          for (final tablePair in [...iconTable.pairs, ...iconTable.glyphs]) tablePair.rtl,
        ]).deepEquals([Rtl.fixed, Rtl.mirroredOnCupertino, Rtl.mirrored]);
      });

  Bdd(feature)
      .scenario(
        'makes a getter per pair and per fill twin, pairs in PlatformIcons, glyphs in '
        'PlatformGlyphs',
      )
      .given('a table with a plain pair, a pair with a fill twin and a glyph')
      .when('the generator lists its getters')
      .then(
        "each pair's twin follows it, named <getter>Fill, drawing the fill icons with the pair's "
        'right-to-left decision and no aliases or note',
      )
      .run((_) {
        check([
          for (final getter in spelledTable.getters)
            (
              getter.holder,
              getter.name,
              getter.material.name,
              getter.cupertino.name,
              getter.rtl,
              getter.aliases.join(' '),
              getter.note,
            ),
        ]).deepEquals([
          ('PlatformIcons', 'close', 'close', 'xmark', Rtl.fixed, 'cancel', null),
          (
            'PlatformIcons',
            'favorite',
            'favorite_border',
            'heart',
            Rtl.mirroredOnCupertino,
            'like',
            'A heart means favourite on both',
          ),
          (
            'PlatformIcons',
            'favoriteFill',
            'favorite',
            'heart_fill',
            Rtl.mirroredOnCupertino,
            '',
            null,
          ),
          ('PlatformGlyphs', 'ellipsis', 'more_horiz', 'ellipsis', Rtl.mirrored, '', null),
        ]);
      });

  const pairsKey = 'pairs';
  const leftOutKey = 'left out';
  const entryKey = 'entry';
  const problemKey = 'problem';

  Bdd(feature)
      .scenario("refuses an entry it can't place")
      .given('a table with <$pairsKey> and <$leftOutKey>')
      .when('the generator reads it')
      .then('it refuses <$entryKey> for <$problemKey>, and nothing else')
      .example(
        val(pairsKey, "'close': IconPair(CupertinoIcons.xmark, CupertinoIcons.heart, rtl: .fixed)"),
        val(leftOutKey, ''),
        val(entryKey, 'close'),
        val(problemKey, TableProblem.borrowedIcon),
      )
      .example(
        val(pairsKey, ''),
        val(leftOutKey, "(FluentIcons.add, 'no counterpart')"),
        val(entryKey, 'FluentIcons.add'),
        val(problemKey, TableProblem.borrowedIcon),
      )
      .example(
        val(pairsKey, "'close': IconPair(Icons.close, CupertinoIcons.x_mark, rtl: .fixed)"),
        val(leftOutKey, ''),
        val(entryKey, 'close'),
        val(problemKey, TableProblem.unknownIcon),
      )
      .example(
        // `add` and `plus` share a code point, as in the real CupertinoIcons, so 2 names can't fool it.
        val(
          pairsKey,
          "'add': IconPair(Icons.add, CupertinoIcons.add, rtl: .fixed), "
          "'plus': IconPair(Icons.add_box, CupertinoIcons.plus, rtl: .fixed)",
        ),
        val(leftOutKey, ''),
        val(entryKey, 'plus'),
        val(problemKey, TableProblem.claimedTwice),
      )
      .example(
        // A Material icon's styles are one icon, so 2 getters can't split them.
        val(
          pairsKey,
          "'delete': IconPair(Icons.delete_outlined, CupertinoIcons.trash, rtl: .fixed), "
          "'bin': IconPair(Icons.delete, CupertinoIcons.trash_fill, rtl: .fixed)",
        ),
        val(leftOutKey, ''),
        val(entryKey, 'bin'),
        val(problemKey, TableProblem.claimedTwice),
      )
      .example(
        val(pairsKey, ''),
        val(
          leftOutKey,
          "(Icons.add_box, 'no Cupertino counterpart'), "
          "(Icons.add_box, 'no match')",
        ),
        val(entryKey, 'Icons.add_box'),
        val(problemKey, TableProblem.claimedTwice),
      )
      .example(
        val(pairsKey, "'close': IconPair(Icons.close, CupertinoIcons.xmark, rtl: .fixed)"),
        val(leftOutKey, "(CupertinoIcons.xmark, 'no counterpart')"),
        val(entryKey, 'CupertinoIcons.xmark'),
        val(problemKey, TableProblem.pairedAndLeftOut),
      )
      .example(
        val(
          pairsKey,
          "'favorite': IconPair(Icons.favorite_border, CupertinoIcons.heart, rtl: .fixed, "
          'fill: (Icons.favorite_border, CupertinoIcons.heart_fill))',
        ),
        val(leftOutKey, ''),
        val(entryKey, 'favorite'),
        val(problemKey, TableProblem.fillIsPlain),
      )
      .example(
        val(pairsKey, "'close': IconPair(Icons.close, CupertinoIcons.xmark)"),
        val(leftOutKey, ''),
        val(entryKey, 'close'),
        val(problemKey, TableProblem.noRtl),
      )
      .example(
        val(pairsKey, "'close': IconPair(Icons.close, CupertinoIcons.xmark, rtl: .sideways)"),
        val(leftOutKey, ''),
        val(entryKey, 'close'),
        val(problemKey, TableProblem.noRtl),
      )
      .example(
        val(pairsKey, "'close': IconPair(closeIcon, CupertinoIcons.xmark, rtl: .fixed)"),
        val(leftOutKey, ''),
        val(entryKey, 'close'),
        val(problemKey, TableProblem.unreadable),
      )
      .run(
        (context) =>
            check(
              () => readFakeTable(
                pairsSource: context.example.val(pairsKey) as String,
                leftOutSource: context.example.val(leftOutKey) as String,
              ),
            ).throws<IconTableException>().has('issues', (error) => error.issues).deepEquals([
              (
                entry: context.example.val(entryKey) as String,
                problem: context.example.val(problemKey) as TableProblem,
              ),
            ]),
      );

  Bdd(feature)
      .scenario('lets a getter draw 2 styles of one Material icon')
      .given("a pair whose plain and fill icons are 2 styles of Material's delete")
      .when('the generator reads it')
      .then('it takes the pair')
      .run(
        (_) => check(
          () => readFakeTable(
            pairsSource:
                "'delete': IconPair(Icons.delete_outlined, CupertinoIcons.trash, rtl: .fixed, "
                'fill: (Icons.delete, CupertinoIcons.trash_fill))',
          ),
        ).returnsNormally(),
      );

  Bdd(feature)
      .scenario('lets a glyph reuse an icon a pair draws')
      .given('a pair and a glyph that share a Cupertino icon')
      .when('the generator reads it')
      .then('it takes the glyph')
      .run(
        (_) => check(
          () => readFakeTable(
            pairsSource: "'more': IconPair(Icons.more_vert, CupertinoIcons.ellipsis, rtl: .fixed)",
            glyphsSource:
                "'ellipsis': IconPair(Icons.more_horiz, CupertinoIcons.ellipsis, rtl: .fixed)",
          ),
        ).returnsNormally(),
      );

  const glyphsKey = 'glyphs';

  Bdd(feature)
      .scenario("refuses a glyph it can't place")
      .given('a table with <$pairsKey>, <$glyphsKey> and <$leftOutKey>')
      .when('the generator reads it')
      .then('it refuses <$entryKey> for <$problemKey>, and nothing else')
      .example(
        val(pairsKey, "'close': IconPair(Icons.close, CupertinoIcons.xmark, rtl: .fixed)"),
        val(glyphsKey, "'xmark': IconPair(Icons.close, CupertinoIcons.xmark, rtl: .fixed)"),
        val(leftOutKey, ''),
        val(entryKey, 'xmark'),
        val(problemKey, TableProblem.repeatsPair),
      )
      .example(
        val(
          pairsKey,
          "'favorite': IconPair(Icons.favorite_border, CupertinoIcons.heart, rtl: .fixed, "
          'fill: (Icons.favorite, CupertinoIcons.heart_fill))',
        ),
        val(
          glyphsKey,
          "'heartFill': IconPair(Icons.favorite, CupertinoIcons.heart_fill, rtl: .fixed)",
        ),
        val(leftOutKey, ''),
        val(entryKey, 'heartFill'),
        val(problemKey, TableProblem.repeatsPair),
      )
      .example(
        val(pairsKey, ''),
        val(
          glyphsKey,
          "'ellipsis': IconPair(Icons.more_horiz, CupertinoIcons.ellipsis, rtl: .fixed), "
          "'dots': IconPair(Icons.more_vert, CupertinoIcons.ellipsis, rtl: .fixed)",
        ),
        val(leftOutKey, ''),
        val(entryKey, 'dots'),
        val(problemKey, TableProblem.claimedTwice),
      )
      .example(
        val(pairsKey, ''),
        val(glyphsKey, "'plusSquare': IconPair(Icons.add_box, CupertinoIcons.plus, rtl: .fixed)"),
        val(leftOutKey, "(Icons.add_box, 'no Cupertino counterpart')"),
        val(entryKey, 'Icons.add_box'),
        val(problemKey, TableProblem.pairedAndLeftOut),
      )
      .run(
        (context) =>
            check(
              () => readFakeTable(
                pairsSource: context.example.val(pairsKey) as String,
                glyphsSource: context.example.val(glyphsKey) as String,
                leftOutSource: context.example.val(leftOutKey) as String,
              ),
            ).throws<IconTableException>().has('issues', (error) => error.issues).deepEquals([
              (
                entry: context.example.val(entryKey) as String,
                problem: context.example.val(problemKey) as TableProblem,
              ),
            ]),
      );

  Bdd(feature)
      .scenario('names every problem in one run')
      .given("a table with 2 entries it can't place")
      .when('the generator reads it')
      .then('it names both')
      .run(
        (_) =>
            check(
              () => readFakeTable(
                pairsSource:
                    "'close': IconPair(CupertinoIcons.xmark, CupertinoIcons.heart, rtl: .fixed), "
                    "'add': IconPair(Icons.add, CupertinoIcons.x_mark, rtl: .fixed)",
              ),
            ).throws<IconTableException>().has('issues', (error) => error.issues).deepEquals([
              (entry: 'close', problem: TableProblem.borrowedIcon),
              (entry: 'add', problem: TableProblem.unknownIcon),
            ]),
      );

  const pairsFileKey = 'pairs file';
  const glyphsFileKey = 'glyphs file';
  const leftOutFileKey = 'left-out file';

  Bdd(feature)
      .scenario('refuses a pairs, glyphs or left-out file without its literal')
      .given(
        'a pairs file declaring <$pairsFileKey>, a glyphs file <$glyphsFileKey> and a left-out '
        'file <$leftOutFileKey>',
      )
      .when('the generator reads them')
      .then('it stops, rather than read the missing one as empty')
      .example(
        val(pairsFileKey, 'const glyphs = {};'),
        val(glyphsFileKey, 'const glyphs = {};'),
        val(leftOutFileKey, 'const leftOut = [];'),
      )
      .example(
        val(pairsFileKey, 'const pairs = {};'),
        val(glyphsFileKey, 'const pairs = {};'),
        val(leftOutFileKey, 'const leftOut = [];'),
      )
      .example(
        val(pairsFileKey, 'const pairs = {};'),
        val(glyphsFileKey, 'const glyphs = {};'),
        val(leftOutFileKey, 'const pairs = {};'),
      )
      .run(
        (context) => check(
          () => readIconTable(
            context.example.val(pairsFileKey) as String,
            context.example.val(glyphsFileKey) as String,
            context.example.val(leftOutFileKey) as String,
            materialIcons: const {},
            cupertinoIcons: const {},
          ),
        ).throws<FormatException>(),
      );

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
