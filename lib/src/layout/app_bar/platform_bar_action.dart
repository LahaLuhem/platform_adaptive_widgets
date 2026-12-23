/// @docImport 'package:material_ui/material_ui.dart';
/// @docImport '/src/layout/app_bar/platform_app_bar.dart';
/// @docImport '/src/layout/app_bar/platform_app_bar_data.dart';
/// @docImport '/src/painting/progress_bar/platform_progress_bar.dart';
/// @docImport '/src/painting/progress_indicator/platform_progress_indicator.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/src/layout/internal/action_base.dart';
import '/src/layout/platform_required_input.dart';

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

  /// Creates an action whose work takes a moment, like a save. It ignores taps until the work is done, and
  /// shows a spinner if that takes a while.
  ///
  /// What to reach for, by how long the work takes
  /// ([M3 loading indicator](https://m3.material.io/components/loading-indicator/guidelines)):
  ///
  /// - Up to 5 seconds: this. M3 prefers its loading indicator, but a circle is fine too, through
  ///   [MaterialAppBarData.actions]
  ///   ([M3 progress indicators](https://m3.material.io/components/progress-indicators/guidelines)).
  /// - Longer: [PlatformProgressBar], or [PlatformProgressIndicator] if you can't tell how far along it is.
  /// - Opening a screen or a sheet: [PlatformBarAction.new], since this would spin until it closes.
  ///
  /// If the work throws, the action works again and the error goes uncaught. Each one in a bar needs its
  /// own [label].
  ///
  /// A [transitionBuilder], like [AnimatedSwitcher.defaultTransitionBuilder], animates the swap, unless the
  /// device asks for less motion. On Material, [ButtonStyle.iconSize] in your button theme resizes the
  /// spinner, down to 24.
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
