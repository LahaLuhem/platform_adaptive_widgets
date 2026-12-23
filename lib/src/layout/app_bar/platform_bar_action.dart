/// @docImport '/src/layout/app_bar/platform_app_bar.dart';
/// @docImport '/src/utils/design_language.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/src/layout/app_bar/platform_required_input.dart';
import '/src/layout/internal/action_base.dart';

/// One action in a bar, like Share or Save, drawn as each platform's own bar button.
sealed class const PlatformBarAction._({
  required super.label,

  /// Drawn in place of the [label], which stays its tooltip and screen-reader name. Both platforms prefer
  /// a symbol in a bar, except for an action like Edit that has no good one.
  final Widget? icon,
  super.isEnabled,
  super.requiredInput,
}) extends ActionBase {
  /// Creates an action for a bar like [PlatformAppBar]. Slow work wants [PlatformBarAction.debounced].
  const factory({
    required String label,
    required VoidCallback onPressed,
    Widget? icon,
    bool isEnabled,
    PlatformRequiredInput? requiredInput,
  }) = PlainBarAction;

  /// Creates an action whose work takes a moment, like a save. Taps are ignored until the work is done.
  /// If it lasts, the platform's spinner takes the action's place, and screen readers read it as disabled.
  ///
  /// For short work, not for opening a screen or a sheet, whose future lasts until it closes
  /// ([M3 loading indicator](https://m3.material.io/components/loading-indicator/guidelines)). If the
  /// work throws, the action works again and the error goes uncaught. Each debounced action in a bar
  /// needs its own [label].
  ///
  /// The swap is instant. A [transitionBuilder], like [AnimatedSwitcher.defaultTransitionBuilder], animates
  /// it in each look's own timing, unless the device asks for less motion. Switch on [designLanguage] in
  /// it for a motion per look.
  ///
  /// Known gap: Material shows a circular progress indicator until material_ui has M3's loading indicator
  /// ([flutter/flutter#184941](https://github.com/flutter/flutter/issues/184941)).
  const factory debounced({
    required String label,
    required AsyncCallback onPressed,
    Widget? icon,
    bool isEnabled,
    PlatformRequiredInput? requiredInput,
    AnimatedSwitcherTransitionBuilder? transitionBuilder,
  }) = DebouncedBarAction;
}

/// What [PlatformBarAction.new] builds.
@internal
final class const PlainBarAction({
  required super.label,
  @override required final VoidCallback onPressed,
  super.icon,
  super.isEnabled,
  super.requiredInput,
}) extends PlatformBarAction {
  this : super._();
}

/// What [PlatformBarAction.debounced] builds.
@internal
final class const DebouncedBarAction({
  required super.label,
  @override required final AsyncCallback onPressed,
  super.icon,
  super.isEnabled,
  super.requiredInput,
  final AnimatedSwitcherTransitionBuilder? transitionBuilder,
}) extends PlatformBarAction {
  this : super._();
}
