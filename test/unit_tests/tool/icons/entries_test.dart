import 'package:analyzer/dart/ast/ast.dart';
import 'package:bdd_framework/bdd_framework.dart';
import 'package:checks/checks.dart';

import '../../../../tool/icons/entries.dart';
import '../../../../tool/icons/getters.dart';
import 'fake_icons.dart';
import 'generated_getters.dart';

/// The fields of each entry in [source]'s `iconEntries`.
List<Map<String, Expression>> _entryFields(String source) {
  final entriesList = parseSource(source).declarations
      .whereType<TopLevelVariableDeclaration>()
      .expand((declaration) => declaration.variables.variables)
      .singleWhere((variable) => variable.name.lexeme == 'iconEntries')
      .initializer;

  return (entriesList! as ListLiteral).elements
      .cast<RecordLiteral>()
      .map(
        (entry) => {
          for (final field in entry.fields.cast<RecordLiteralNamedField>())
            field.name.lexeme: field.fieldExpression,
        },
      )
      .toList();
}

String _text(Map<String, Expression> fields, String name) =>
    (fields[name]! as SimpleStringLiteral).value;

/// Each entry in [source]'s `iconEntries`: its class, getter and each look's icon name, then its
/// names.
List<({(String, String, String, String) entry, Set<String> names})> _entries(String source) =>
    _entryFields(source)
        .map(
          (fields) => (
            entry: (
              _text(fields, 'holder'),
              _text(fields, 'getter'),
              _text(fields, 'materialName'),
              _text(fields, 'cupertinoName'),
            ),
            names: {
              for (final name in (fields['names']! as SetOrMapLiteral).elements)
                (name as SimpleStringLiteral).value,
            },
          ),
        )
        .toList();

/// What each entry in [entriesSource] shows for Material and for Cupertino, by getter.
Map<String, (String, String)> _entryLooks(String entriesSource) => {
  for (final fields in _entryFields(entriesSource))
    _text(fields, 'getter'): (
      fields['materialIcon']!.toSource(),
      fields['cupertinoIcon']!.toSource(),
    ),
};

/// What each getter in [gettersSource] draws on Material and on Cupertino.
Map<String, (String, String)> _getterLooks(String gettersSource) => {
  for (final MapEntry(key: getter, value: arms) in getterArms(gettersSource).entries)
    getter: (arms['material']!.toSource(), arms['cupertino']!.toSource()),
};

void main() {
  final feature = BddFeature('Example icon entries');

  Bdd(feature)
      .scenario('lists every getter in its class, under every name that leads to it')
      .given('a pair with an alias, one whose Cupertino icon has another name, and a glyph')
      .when('the generator writes the entries')
      .then("each getter gets one, with its own, its aliases and its icons' names")
      .run((_) {
        final entries = _entries(
          iconEntriesSource(
            readFakeTable(
              pairsSource: '''
                'close': IconPair(Icons.close, CupertinoIcons.xmark, rtl: .fixed, aliases: {'cancel'}),
                'add': IconPair(Icons.add, CupertinoIcons.add, rtl: .fixed),
              ''',
              glyphsSource:
                  "'ellipsis': IconPair(Icons.more_horiz, CupertinoIcons.ellipsis, rtl: .fixed)",
            ),
          ),
        );

        check(entries.map((entry) => entry.entry)).deepEquals([
          ('PlatformIcons', 'close', 'close', 'xmark'),
          ('PlatformIcons', 'add', 'add', 'add'),
          ('PlatformGlyphs', 'ellipsis', 'more_horiz', 'ellipsis'),
        ]);
        check(entries.map((entry) => entry.names)).deepEquals([
          {'close', 'cancel', 'xmark'},
          {'add', 'plus'},
          {'ellipsis', 'more_horiz'},
        ]);
      });

  Bdd(feature)
      .scenario('shows each look as its getter draws it, mirroring included')
      .given('a pair mirrored on Cupertino only, one mirrored on both, and a glyph')
      .when('the generator writes the entries and the getters')
      .then("each entry's Material and Cupertino icons are its getter's")
      .run((_) {
        final table = readFakeTable(
          pairsSource: '''
            'close': IconPair(Icons.close, CupertinoIcons.xmark, rtl: .mirroredOnCupertino),
            'add': IconPair(Icons.add, CupertinoIcons.add, rtl: .mirrored),
          ''',
          glyphsSource:
              "'ellipsis': IconPair(Icons.more_horiz, CupertinoIcons.ellipsis, rtl: .fixed)",
        );

        check(_entryLooks(iconEntriesSource(table))).deepEquals({
          ..._getterLooks(platformIconsSource(table)),
          ..._getterLooks(platformGlyphsSource(table)),
        });
      });

  Bdd(feature)
      .scenario("declares Material's font once when entries copy Material icons")
      .given('2 pairs mirrored on Material, whose Material icons the catalog leaves fixed')
      .when('the generator writes the entries')
      .then("it declares Material's font once")
      .run((_) {
        final table = readFakeTable(
          pairsSource: '''
            'close': IconPair(Icons.close, CupertinoIcons.xmark, rtl: .mirroredOnMaterial),
            'add': IconPair(Icons.add, CupertinoIcons.add, rtl: .mirroredOnMaterial),
          ''',
        );

        check(topLevelDeclarations(iconEntriesSource(table), '_materialIconFont')).equals(1);
      });
}
