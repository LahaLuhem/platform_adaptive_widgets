/// @docImport '/src/layout/app_bar/platform_bar_action.dart';
library;

import 'package:flutter/foundation.dart';

/// Input an action waits on, like the name a Save needs. iOS keeps the action off until it's in. Material
/// keeps it on and answers a tap with [onIncomplete].
///
/// To turn an action off on both, use its `isEnabled`, like [PlatformBarAction.isEnabled].
///
/// Guidelines: [M3 full-screen dialogs](https://m3.material.io/components/dialogs/guidelines),
/// [HIG entering data](https://developer.apple.com/design/human-interface-guidelines/entering-data#Best-practices).
final class const PlatformRequiredInput({
  /// Notifies when the input changes, like a text field's controller. Several go through [Listenable.merge].
  required final Listenable listenable,

  /// Whether the input is in. Read at every notification and tap, so keep it cheap.
  required final ValueGetter<bool> isComplete,

  /// What a tap does until then, like showing the fields' errors. iOS only gets here when a tap beats
  /// the next frame.
  required final VoidCallback onIncomplete,
}) {
  /// Creates the input an action waits on.
  this;
}
