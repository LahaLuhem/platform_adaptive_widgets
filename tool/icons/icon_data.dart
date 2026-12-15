/// Writes `doc/icons/`'s index and ledger from a checked table, one JSON object per line, so a new
/// entry changes only its own line.
library;

import 'package:monolib_dart/jsonl.dart' show JsonlCodec;

import 'table.dart';

/// One line per getter.
const iconIndexPath = 'doc/icons/index.jsonl';

/// One line per catalog icon.
const iconLedgerPath = 'doc/icons/ledger.jsonl';

/// [iconTable]'s getters, in table order: each one's icons, the looks that mirror it, and every
/// other name that leads to it.
String iconIndexSource(IconTable iconTable) {
  final namesOf = IconNames(iconTable.catalogIcons).of;

  return _jsonl.encode([
    for (final getter in iconTable.getters)
      {
        'holder': getter.holder,
        'getter': getter.name,
        'material': getter.material.name,
        'cupertino': getter.cupertino.name,
        'mirrors': [
          for (final catalog in Catalog.values)
            if (getter.rtl.mirrorsOn(catalog)) catalog.name,
        ],
        'otherNames': {
          ...getter.aliases,
          ...namesOf(getter.material),
          ...namesOf(getter.cupertino),
        }.difference({getter.material.name, getter.cupertino.name}).toList(),
      },
  ]);
}

/// Every icon of both catalogs, in catalog order, with its styles and other names on one line: the
/// getters that draw it, why it's left out, or `unpaired` when the table pairs it with nothing.
String iconLedgerSource(IconTable iconTable) {
  final namesOf = IconNames(iconTable.catalogIcons).of;
  final gettersOfBase = <(Catalog, String), List<String>>{};
  for (final getter in iconTable.getters) {
    for (final icon in [getter.material, getter.cupertino]) {
      (gettersOfBase[(icon.catalog, icon.base)] ??= []).add('${getter.holder}.${getter.name}');
    }
  }
  final reasonOfBase = {
    for (final leftOutIcon in iconTable.leftOut)
      (leftOutIcon.icon.catalog, leftOutIcon.icon.base): leftOutIcon.reason,
  };

  return _jsonl.encode([
    // An icon's base is its first name, so it stands for its other styles and names.
    for (final icon in iconTable.catalogIcons.where((icon) => icon.name == icon.base))
      {
        'catalog': icon.catalog.name,
        'icon': icon.name,
        'names': namesOf(icon).toList(),
        ...switch ((
          gettersOfBase[(icon.catalog, icon.base)],
          reasonOfBase[(icon.catalog, icon.base)],
        )) {
          (final getters?, _) => {'status': 'paired', 'getters': getters},
          (_, final reason?) => {'status': 'leftOut', 'why': reason},
          _ => {'status': 'unpaired'},
        },
      },
  ]);
}

/// What [ledger] files that [committedLedger] doesn't, as `catalog icon`: what a catalog release added.
Set<String> iconsNewSince(String committedLedger, String ledger) {
  Set<String> filed(String jsonl) => {
    for (final line in _jsonl.decode(jsonl).cast<Map<String, Object?>>())
      '${line['catalog']} ${line['icon']}',
  };

  return filed(ledger).difference(filed(committedLedger));
}

const _jsonl = JsonlCodec();
