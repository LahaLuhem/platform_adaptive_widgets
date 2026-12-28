import '../../../../tool/icons/catalog.dart';
import '../../../../tool/icons/table.dart';
import '../../../../tool/icons/table_reader.dart';

// Stand-ins, so a catalog update can't move the tests. `delete` comes in 2 styles, and
// `bookmark_outline` and `plus` are other names for `bookmark_border` and `add`.
const _materialCatalog = '''
abstract final class Icons {
  /// material icon named "add".
  static const IconData add = IconData(0xe001, fontFamily: 'MaterialIcons');
  /// material icon named "add box".
  static const IconData add_box = IconData(0xe002, fontFamily: 'MaterialIcons');
  /// material icon named "bookmark border".
  static const IconData bookmark_border = IconData(0xe008, fontFamily: 'MaterialIcons');
  /// material icon named "bookmark outline".
  static const IconData bookmark_outline = IconData(0xe008, fontFamily: 'MaterialIcons');
  /// material icon named "close".
  static const IconData close = IconData(0xe003, fontFamily: 'MaterialIcons');
  /// material icon named "delete".
  static const IconData delete = IconData(0xe006, fontFamily: 'MaterialIcons');
  /// material icon named "delete" (outlined).
  static const IconData delete_outlined = IconData(0xe007, fontFamily: 'MaterialIcons');
  /// material icon named "favorite".
  static const IconData favorite = IconData(0xe004, fontFamily: 'MaterialIcons');
  /// material icon named "favorite border".
  static const IconData favorite_border = IconData(0xe005, fontFamily: 'MaterialIcons');
  /// material icon named "more horiz".
  static const IconData more_horiz = IconData(0xe009, fontFamily: 'MaterialIcons');
  /// material icon named "more vert".
  static const IconData more_vert = IconData(0xe00a, fontFamily: 'MaterialIcons');
}
''';
const _cupertinoCatalog = '''
abstract final class CupertinoIcons {
  static const IconData add = IconData(0xf001);
  static const IconData ellipsis = IconData(0xf007);
  static const IconData ellipsis_vertical = IconData(0xf008);
  static const IconData plus = IconData(0xf001);
  static const IconData heart = IconData(0xf002);
  static const IconData heart_fill = IconData(0xf003);
  static const IconData trash = IconData(0xf005);
  static const IconData trash_fill = IconData(0xf006);
  static const IconData xmark = IconData(0xf004);
}
''';

/// [pairsSource], [glyphsSource] and [leftOutSource] as a table, read against the stand-in catalogs.
IconTable readFakeTable({
  String pairsSource = '',
  String glyphsSource = '',
  String leftOutSource = '',
}) => readIconTable(
  'const pairs = {$pairsSource};',
  'const glyphs = {$glyphsSource};',
  'const leftOut = [$leftOutSource];',
  materialIcons: readCatalog(_materialCatalog, .material),
  cupertinoIcons: readCatalog(_cupertinoCatalog, .cupertino),
);
