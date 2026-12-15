import 'package:bdd_framework/bdd_framework.dart';
import 'package:checks/checks.dart';
import 'package:monolib_dart/jsonl.dart' show JsonlCodec;

import '../../../../tool/icons/icon_data.dart';
import 'fake_icons.dart';

List<Map<String, Object?>> _lines(String jsonl) =>
    const JsonlCodec().decode(jsonl).cast<Map<String, Object?>>();

/// [names] in a set's terms: sorted, so their order doesn't count.
String _sorted(Object? names) => ([...names! as List<Object?>]..sort()).join(' ');

/// Each index line in [jsonl], by getter: its class, icons, mirrored looks and other names.
Map<String, (String, String, String, String, String)> _index(String jsonl) => {
  for (final line in _lines(jsonl))
    line['getter']! as String: (
      line['holder']! as String,
      line['material']! as String,
      line['cupertino']! as String,
      _sorted(line['mirrors']),
      _sorted(line['otherNames']),
    ),
};

/// Each ledger line in [jsonl] for [catalog], by icon: what the table did with it.
Map<String, String> _ledger(String jsonl, String catalog) => {
  for (final line in _lines(jsonl).where((line) => line['catalog'] == catalog))
    line['icon']! as String: switch (line['status']) {
      'paired' => 'paired ${(line['getters']! as List).join(', ')}',
      'leftOut' => 'left out: ${line['why']}',
      final status => '$status',
    },
};

/// [jsonl] without [catalog]'s [icon], as a ledger written before a release added it.
String _without(String jsonl, String catalog, String icon) => const JsonlCodec().encode(
  _lines(jsonl).where((line) => (line['catalog'], line['icon']) != (catalog, icon)).toList(),
);

/// The names of [icon]'s ledger line in [jsonl].
String _ledgerNames(String jsonl, String icon) =>
    _sorted(_lines(jsonl).singleWhere((line) => line['icon'] == icon)['names']);

void main() {
  final feature = BddFeature('Icon data');

  Bdd(feature)
      .scenario('indexes each getter with its class, icons, mirroring and every other name')
      .given(
        'a pair with an alias, a mirrored pair whose Cupertino icon has another name, and a glyph',
      )
      .when('the generator writes the index')
      .then(
        "each getter's line holds its class, its icons, the looks that mirror it, and its "
        'other names',
      )
      .run((_) {
        final index = _index(
          iconIndexSource(
            readFakeTable(
              pairsSource: '''
                'close': IconPair(Icons.close, CupertinoIcons.xmark, rtl: .fixed, aliases: {'cancel'}),
                'add': IconPair(Icons.add, CupertinoIcons.add, rtl: .mirroredOnCupertino),
              ''',
              glyphsSource:
                  "'ellipsis': IconPair(Icons.more_horiz, CupertinoIcons.ellipsis, rtl: .fixed)",
            ),
          ),
        );

        check(index).deepEquals({
          'close': ('PlatformIcons', 'close', 'xmark', '', 'cancel'),
          'add': ('PlatformIcons', 'add', 'add', 'cupertino', 'plus'),
          'ellipsis': ('PlatformGlyphs', 'more_horiz', 'ellipsis', '', ''),
        });
      });

  Bdd(feature)
      .scenario(
        'files every catalog icon once: paired with its getters, left out with why, or unpaired',
      )
      .given('2 pairs, a glyph that shares a Cupertino icon with one of them, and a left-out icon')
      .when('the generator writes the ledger')
      .then('each icon gets one line, its styles and other names on it')
      .run((_) {
        final ledger = iconLedgerSource(
          readFakeTable(
            pairsSource: '''
              'close': IconPair(Icons.close, CupertinoIcons.xmark, rtl: .fixed),
              'more': IconPair(Icons.more_vert, CupertinoIcons.ellipsis, rtl: .fixed),
            ''',
            glyphsSource:
                "'ellipsis': IconPair(Icons.more_horiz, CupertinoIcons.ellipsis, rtl: .fixed)",
            leftOutSource: "(Icons.add_box, 'no Cupertino counterpart')",
          ),
        );

        check(_ledger(ledger, 'material')).deepEquals({
          'add': 'unpaired',
          'add_box': 'left out: no Cupertino counterpart',
          'bookmark_border': 'unpaired',
          'close': 'paired PlatformIcons.close',
          'delete': 'unpaired',
          'favorite': 'unpaired',
          'favorite_border': 'unpaired',
          'more_horiz': 'paired PlatformGlyphs.ellipsis',
          'more_vert': 'paired PlatformIcons.more',
        });
        check(_ledger(ledger, 'cupertino')).deepEquals({
          'add': 'unpaired',
          'ellipsis': 'paired PlatformIcons.more, PlatformGlyphs.ellipsis',
          'ellipsis_vertical': 'unpaired',
          'heart': 'unpaired',
          'heart_fill': 'unpaired',
          'trash': 'unpaired',
          'trash_fill': 'unpaired',
          'xmark': 'paired PlatformIcons.close',
        });
        check(_ledgerNames(ledger, 'bookmark_border')).equals('bookmark_border bookmark_outline');
      });

  Bdd(feature)
      .scenario('names the icons a catalog release adds, not the ones the table filed differently')
      .given('a committed ledger without the Cupertino add, from a table that paired nothing')
      .when('the table pairs close and the ledger is written again')
      .then('only the Cupertino add is new, though Material has an add and close changed status')
      .run((_) {
        final committed = _without(iconLedgerSource(readFakeTable()), 'cupertino', 'add');
        final ledger = iconLedgerSource(
          readFakeTable(
            pairsSource: "'close': IconPair(Icons.close, CupertinoIcons.xmark, rtl: .fixed)",
          ),
        );

        check(iconsNewSince(committed, ledger)).deepEquals({'cupertino add'});
      });
}
