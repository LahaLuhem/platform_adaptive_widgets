import 'package:bdd_framework/bdd_framework.dart';
import 'package:checks/checks.dart';

import '../../../../tool/icons/table.dart';

// Stand-ins, so a catalog update can't move these tests.
const _materialCatalog = '''
abstract final class Icons {
  /// material icon named "add".
  static const IconData add = IconData(0xe001);
  /// material icon named "add box".
  static const IconData add_box = IconData(0xe002);
  /// material icon named "close".
  static const IconData close = IconData(0xe003);
  /// material icon named "delete".
  static const IconData delete = IconData(0xe006);
  /// material icon named "delete" (outlined).
  static const IconData delete_outlined = IconData(0xe007);
  /// material icon named "favorite".
  static const IconData favorite = IconData(0xe004);
  /// material icon named "favorite border".
  static const IconData favorite_border = IconData(0xe005);
}
''';
const _cupertinoCatalog = '''
abstract final class CupertinoIcons {
  static const IconData add = IconData(0xf001);
  static const IconData plus = IconData(0xf001);
  static const IconData heart = IconData(0xf002);
  static const IconData heart_fill = IconData(0xf003);
  static const IconData trash = IconData(0xf005);
  static const IconData trash_fill = IconData(0xf006);
  static const IconData xmark = IconData(0xf004);
}
''';

IconTable _read({String pairsSource = '', String leftOutSource = ''}) => readIconTable(
  'const pairs = {$pairsSource};\nconst leftOut = [$leftOutSource];',
  materialIcons: readCatalog(_materialCatalog, .material),
  cupertinoIcons: readCatalog(_cupertinoCatalog, .cupertino),
);

void main() {
  final feature = BddFeature('Icon table');

  Bdd(feature)
      .scenario('reads back every icon, name and reason the table spells')
      .given('a table with a plain pair, a pair with a fill twin and a left-out icon')
      .when('the generator reads it')
      .then('it gets each of them as written')
      .run((_) {
        final iconTable = _read(
          pairsSource: '''
            'close': IconPair(Icons.close, CupertinoIcons.xmark, aliases: {'cancel'}),
            'favorite': IconPair(
              Icons.favorite_border,
              CupertinoIcons.heart,
              fill: (Icons.favorite, CupertinoIcons.heart_fill),
              note: 'A heart means favourite on both',
            ),
          ''',
          leftOutSource: "(Icons.add_box, 'no Cupertino counterpart')",
        );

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
          <String>{},
        ]);
        check([
          for (final leftOutIcon in iconTable.leftOut) (leftOutIcon.icon.name, leftOutIcon.reason),
        ]).deepEquals([('add_box', 'no Cupertino counterpart')]);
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
        val(pairsKey, "'close': IconPair(CupertinoIcons.xmark, CupertinoIcons.heart)"),
        val(leftOutKey, ''),
        val(entryKey, 'close'),
        val(problemKey, TableProblem.borrowedGlyph),
      )
      .example(
        val(pairsKey, ''),
        val(leftOutKey, "(FluentIcons.add, 'no counterpart')"),
        val(entryKey, 'FluentIcons.add'),
        val(problemKey, TableProblem.borrowedGlyph),
      )
      .example(
        val(pairsKey, "'close': IconPair(Icons.close, CupertinoIcons.x_mark)"),
        val(leftOutKey, ''),
        val(entryKey, 'close'),
        val(problemKey, TableProblem.unknownIcon),
      )
      .example(
        // `add` and `plus` are one glyph, as in the real CupertinoIcons, so 2 names can't fool it.
        val(
          pairsKey,
          "'add': IconPair(Icons.add, CupertinoIcons.add), "
          "'plus': IconPair(Icons.add_box, CupertinoIcons.plus)",
        ),
        val(leftOutKey, ''),
        val(entryKey, 'plus'),
        val(problemKey, TableProblem.claimedTwice),
      )
      .example(
        // A Material icon's styles are one icon, so 2 getters can't split them.
        val(
          pairsKey,
          "'delete': IconPair(Icons.delete_outlined, CupertinoIcons.trash), "
          "'bin': IconPair(Icons.delete, CupertinoIcons.trash_fill)",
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
        val(pairsKey, "'close': IconPair(Icons.close, CupertinoIcons.xmark)"),
        val(leftOutKey, "(CupertinoIcons.xmark, 'no counterpart')"),
        val(entryKey, 'CupertinoIcons.xmark'),
        val(problemKey, TableProblem.pairedAndLeftOut),
      )
      .example(
        val(
          pairsKey,
          "'favorite': IconPair(Icons.favorite_border, CupertinoIcons.heart, "
          'fill: (Icons.favorite_border, CupertinoIcons.heart_fill))',
        ),
        val(leftOutKey, ''),
        val(entryKey, 'favorite'),
        val(problemKey, TableProblem.fillIsPlain),
      )
      .example(
        val(pairsKey, "'close': IconPair(closeIcon, CupertinoIcons.xmark)"),
        val(leftOutKey, ''),
        val(entryKey, 'close'),
        val(problemKey, TableProblem.unreadable),
      )
      .run(
        (context) =>
            check(
              () => _read(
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
          () => _read(
            pairsSource:
                "'delete': IconPair(Icons.delete_outlined, CupertinoIcons.trash, "
                'fill: (Icons.delete, CupertinoIcons.trash_fill))',
          ),
        ).returnsNormally(),
      );

  Bdd(feature)
      .scenario('names every problem in one run')
      .given("a table with 2 entries it can't place")
      .when('the generator reads it')
      .then('it names both')
      .run(
        (_) =>
            check(
              () => _read(
                pairsSource:
                    "'close': IconPair(CupertinoIcons.xmark, CupertinoIcons.heart), "
                    "'add': IconPair(Icons.add, CupertinoIcons.x_mark)",
              ),
            ).throws<IconTableException>().has('issues', (error) => error.issues).deepEquals([
              (entry: 'close', problem: TableProblem.borrowedGlyph),
              (entry: 'add', problem: TableProblem.unknownIcon),
            ]),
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
}
