/// @docImport '/src/layout/app_bar/platform_bar_action.dart';
library;

import 'package:flutter/foundation.dart';

/// Input a bar action waits on, like the name a Save needs. iOS keeps the action off until it's in, and
/// Material keeps it on and answers a tap with [onIncomplete] instead. Either way the action's own
/// `onPressed` only runs once the input is in.
///
/// An action that's off on every platform, like a Done waiting for a choice, wants
/// [PlatformBarAction.isEnabled] instead.
///
/// Guidelines: [M3 full-screen dialogs](https://m3.material.io/components/dialogs/guidelines),
/// [HIG entering data](https://developer.apple.com/design/human-interface-guidelines/entering-data#Best-practices).
final class const PlatformRequiredInput({
  /// Notifies when the input changes, like a text field's controller. Several go through [Listenable.merge].
  required final Listenable listenable,

  /// Whether the input is in. It's read each time [listenable] notifies and at each tap, so keep it cheap.
  required final ValueGetter<bool> isComplete,

  /// What a tap does while the input is missing, like showing the fields' errors. On iOS the action is
  /// off by then, unless the tap beats the next frame.
  required final VoidCallback onIncomplete,
}) {
  /// Creates the input a bar action waits on.
  this;
}
