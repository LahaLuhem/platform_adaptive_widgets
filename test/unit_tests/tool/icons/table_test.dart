import 'package:bdd_framework/bdd_framework.dart';
import 'package:checks/checks.dart';

import '../../../../tool/icons/rtl.dart';
import '../../../../tool/icons/table.dart';
import 'fake_icons.dart';

void main() {
  Bdd(BddFeature('Icon table'))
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
        final iconTable = readFakeTable(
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
          glyphsSource:
              "'ellipsis': IconPair(Icons.more_horiz, CupertinoIcons.ellipsis, rtl: .mirrored)",
        );

        check([
          for (final getter in iconTable.getters)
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
}
