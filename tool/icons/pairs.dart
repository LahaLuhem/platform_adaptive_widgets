// Named for the table, not for its row type.
// ignore_for_file: prefer-match-file-name

/// What `PlatformIcons` and `doc/icons.md` are generated from, paired by `doc/icon_pairing.md`. The
/// generator reads this file as text, it never runs.
library;

import 'package:flutter/widgets.dart' show IconData;

/// Each getter's icons, by the getter's name.
const Map<String, IconPair> pairs = {};

/// Icons with no counterpart on the other side, each with why.
const List<(IconData, String)> leftOut = [];

/// A getter's icons: Material's, then Cupertino's.
final class const IconPair(
  final IconData material,
  final IconData cupertino, {

  /// The `…Fill` twin's icons, where both sides draw a filled one.
  final (IconData, IconData)? fill,

  /// Other names people search for, like `cancel` for `close`.
  final Set<String> aliases = const {},

  /// What decided it, where the pairing rules didn't.
  final String? note,
});
