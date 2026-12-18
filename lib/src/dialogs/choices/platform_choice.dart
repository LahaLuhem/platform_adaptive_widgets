/// @docImport 'package:material_ui/material_ui.dart';
/// @docImport '/src/dialogs/choices/platform_choices.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/src/dialogs/platform_action_kind.dart';

/// One of the choices [showPlatformChoices] offers.
sealed class const PlatformChoice<T extends Object>._({
  /// What [showPlatformChoices] returns when this one's picked.
  required final T value,

  /// Names what picking it does, like Delete Draft.
  required final String label,

  /// Picks the look, so a delete or discard stands out. See [PlatformActionKind].
  required final PlatformActionKind actionKind,
}) {
  /// Creates a choice. For a Material icon, use [PlatformChoice.icon].
  const factory({required T value, required String label, required PlatformActionKind actionKind}) =
      PlainChoice<T>;

  /// Creates a choice whose row leads with [materialIcon] on Material. Cupertino leaves it out, as
  /// native action sheets draw none. Never const, so iOS builds drop the icon
  /// ([measured](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/costs.md#const-item-field)).
  factory icon({
    required T value,
    required String label,
    required PlatformActionKind actionKind,
    required Widget materialIcon,
  }) = IconChoice<T>;

  /// Forwards to [ListTile.leading] on Material. Null without one.
  Widget? get materialIcon;
}

/// What [PlatformChoice.new] builds.
@internal
final class const PlainChoice<T extends Object>({
  required super.value,
  required super.label,
  required super.actionKind,
}) extends PlatformChoice<T> {
  this : super._();

  @override
  Widget? get materialIcon => null;
}

/// What [PlatformChoice.icon] builds. No constant can be one, so none can hold an icon.
@internal
final class IconChoice<T extends Object>({
  required super.value,
  required super.label,
  required super.actionKind,
  @override required final Widget materialIcon,
}) extends PlatformChoice<T> {
  this : super._();
}
