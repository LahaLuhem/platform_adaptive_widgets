/// @docImport '/src/interaction/button/platform_button.dart';
/// @docImport '/src/layout/app_bar/platform_bar_action.dart';
/// @docImport '/src/layout/bottom_actions/platform_bottom_actions.dart';
library;

import 'package:flutter/foundation.dart';

import '/src/layout/internal/action_base.dart';
import '/src/layout/platform_required_input.dart';

/// One button of a [PlatformBottomActions]. Text only, as neither platform puts an icon there.
///
/// {@macro platform_adaptive_widgets.disabled_focus_gaps}
sealed class const PlatformBottomAction._({
  required super.label,
  super.isEnabled,
  super.requiredInput,
}) extends ActionBase {
  /// Creates a button like Continue. Slow work wants [PlatformBottomAction.debounced].
  const factory({
    required String label,
    required VoidCallback onPressed,
    bool isEnabled,
    PlatformRequiredInput? requiredInput,
  }) = PlainBottomAction;

  /// Creates a button whose work takes a moment, like signing up. [PlatformBarAction.debounced] says what it
  /// does and when to use it, and [PlatformButton.isBusy] how it looks meanwhile.
  const factory debounced({
    required String label,
    required AsyncCallback onPressed,
    bool isEnabled,
    PlatformRequiredInput? requiredInput,
  }) = DebouncedBottomAction;
}

/// What [PlatformBottomAction.new] builds.
@internal
final class const PlainBottomAction({
  required super.label,
  @override required final VoidCallback onPressed,
  super.isEnabled,
  super.requiredInput,
}) extends PlatformBottomAction {
  this : super._();
}

/// What [PlatformBottomAction.debounced] builds.
@internal
final class const DebouncedBottomAction({
  required super.label,
  @override required final AsyncCallback onPressed,
  super.isEnabled,
  super.requiredInput,
}) extends PlatformBottomAction {
  this : super._();
}
