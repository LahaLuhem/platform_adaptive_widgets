import 'package:flutter/widgets.dart' show IconData;

import 'rtl.dart';

/// A getter's icons: Material's, then Cupertino's.
final class const IconPair(
  final IconData material,
  final IconData cupertino, {

  /// Which looks mirror the getter, and its fill twin, in right-to-left.
  required final Rtl rtl,

  /// The `…Fill` twin's icons, where both sides draw a filled one.
  final (IconData, IconData)? fill,

  /// Other names people search for, like `cancel` for `close`.
  final Set<String> aliases = const {},

  /// What decided it, where the pairing rules didn't.
  final String? note,
});
