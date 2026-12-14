import 'package:bdd_framework/bdd_framework.dart';
import 'package:checks/checks.dart';

import '../../../../tool/icons/icons_doc.dart';
import 'fake_icons.dart';

/// The backticked names in [text].
Set<String> _names(String text) => {
  for (final match in RegExp('`([^`]+)`').allMatches(text)) match[1]!,
};

/// Each row in the index's [className] section: its getter, with every name in its other cells.
Map<String, Set<String>> _indexRows(String doc, String className) {
  final index = doc.split('\n## ').singleWhere((section) => section.startsWith('Index\n'));
  final rows = index
      .split('\n### ')
      .singleWhere((section) => section.startsWith('$className\n'))
      .split('\n')
      .where((line) => line.startsWith('| `'))
      .map((line) => line.split('|'));

  return {for (final cells in rows) _names(cells[1]).single: _names(cells.skip(2).join('|'))};
}

/// The ledger's `### [catalog]` section in [doc].
String _ledger(String doc, String catalog) =>
    doc.split('\n### ').singleWhere((section) => section.startsWith('$catalog\n'));

/// Each left-out row in [ledger]: its names, then why.
Map<String, String> _leftOut(String ledger) => {
  for (final cells
      in ledger.split('\n').where((line) => line.startsWith('| `')).map((line) => line.split('|')))
    _names(cells[1]).join(' '): cells[2].trim(),
};

/// Each not-looked-at icon in [ledger], as its names.
List<Set<String>> _notLookedAt(String ledger) => [
  for (final line in ledger.split('\n').where((line) => line.startsWith('- '))) _names(line),
];

void main() {
  final feature = BddFeature('Icons doc');

  Bdd(feature)
      .scenario('indexes each getter under every name that leads to it')
      .given('a pair with an alias, a pair whose Cupertino icon has another name, and a fill twin')
      .when('the generator writes the index')
      .then("each getter's row holds its icons, its aliases and their other names")
      .run((_) {
        final doc = iconsDocSource(
          readFakeTable(
            pairsSource: '''
                  'close': IconPair(Icons.close, CupertinoIcons.xmark, rtl: .fixed, aliases: {'cancel'}),
                  'add': IconPair(Icons.add, CupertinoIcons.add, rtl: .fixed),
                  'favorite': IconPair(
                    Icons.favorite_border,
                    CupertinoIcons.heart, rtl: .fixed,
                    fill: (Icons.favorite, CupertinoIcons.heart_fill),
                  ),
            ''',
          ),
        );

        check(_indexRows(doc, 'PlatformIcons')).deepEquals({
          'close': {'close', 'xmark', 'cancel'},
          'add': {'add', 'plus'},
          'favorite': {'favorite_border', 'heart'},
          'favoriteFill': {'favorite', 'heart_fill'},
        });
      });

  Bdd(feature)
      .scenario('indexes glyphs under PlatformGlyphs, apart from PlatformIcons')
      .given('a pair and a glyph that share a Cupertino icon')
      .when('the generator writes the index')
      .then("each lands in its own class's section")
      .run((_) {
        final doc = iconsDocSource(
          readFakeTable(
            pairsSource: "'more': IconPair(Icons.more_vert, CupertinoIcons.ellipsis, rtl: .fixed)",
            glyphsSource:
                "'ellipsis': IconPair(Icons.more_horiz, CupertinoIcons.ellipsis, rtl: .fixed)",
          ),
        );

        check(_indexRows(doc, 'PlatformIcons').keys).deepEquals(['more']);
        check(_indexRows(doc, 'PlatformGlyphs')).deepEquals({
          'ellipsis': {'more_horiz', 'ellipsis'},
        });
      });

  Bdd(feature)
      .scenario('files every catalog icon once: paired, left out with why, or not looked at yet')
      .given('a table with a pair, a glyph and a left-out icon')
      .when('the generator writes the ledger')
      .then('it lists each other icon once, with its styles and other names on one line')
      .run((_) {
        final doc = iconsDocSource(
          readFakeTable(
            pairsSource: "'close': IconPair(Icons.close, CupertinoIcons.xmark, rtl: .fixed)",
            glyphsSource:
                "'ellipsis': IconPair(Icons.more_horiz, CupertinoIcons.ellipsis, rtl: .fixed)",
            leftOutSource: "(Icons.add_box, 'no Cupertino counterpart')",
          ),
        );
        final materialLedger = _ledger(doc, 'Material');
        final cupertinoLedger = _ledger(doc, 'Cupertino');

        check(_leftOut(materialLedger)).deepEquals({'add_box': 'no Cupertino counterpart'});
        check(_notLookedAt(materialLedger)).deepEquals([
          {'add'},
          {'bookmark_border', 'bookmark_outline'},
          {'delete'},
          {'favorite'},
          {'favorite_border'},
          {'more_vert'},
        ]);
        check(_leftOut(cupertinoLedger)).isEmpty;
        check(_notLookedAt(cupertinoLedger)).deepEquals([
          {'add', 'plus'},
          {'ellipsis_vertical'},
          {'heart'},
          {'heart_fill'},
          {'trash'},
          {'trash_fill'},
        ]);
      });
}
