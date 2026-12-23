/// @docImport '/src/layout/app_bar/platform_bar_action.dart';
library;

import 'package:flutter/foundation.dart';

import '/src/layout/app_bar/platform_required_input.dart';

/// An action the package draws as a button, like [PlatformBarAction].
@internal
abstract class const ActionBase({
  /// Names the action, for screen readers too.
  required final String label,

  /// Turns it off on every platform, like a Done that waits for the last step. A Save that waits on input
  /// wants [requiredInput] instead, which keeps M3's Save on.
  final bool isEnabled = true,

  /// Input it waits on, held the way each platform holds it.
  final PlatformRequiredInput? requiredInput,
}) {
  /// What a tap runs.
  VoidCallback get onPressed;
}

/// What a tap on [action] does, or null while it's off: [onPressed] once its input is in, and
/// [PlatformRequiredInput.onIncomplete] until then.
@internal
VoidCallback? tapFor(ActionBase action, VoidCallback onPressed) {
  if (!action.isEnabled) return null;

  final requiredInput = action.requiredInput;
  if (requiredInput == null) return onPressed;

  return () {
    // Read at the tap too, since the input can go missing before the button rebuilds.
    if (requiredInput.isComplete()) {
      onPressed();
    } else {
      requiredInput.onIncomplete();
    }
  };
}
