/// @docImport '/src/dialogs/dialog/platform_dialog.dart';
/// @docImport '/src/dialogs/sheet/platform_sheet.dart';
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
  /// Whether the input is in. It's read each time the bar builds and at each tap, so keep it cheap. iOS
  /// sees a change once the bar rebuilds, like through [openPlatformSheet]'s `appBarListenable`.
  required final ValueGetter<bool> isComplete,

  /// What a tap does while the input is missing, like showing the fields' errors. On iOS the action is
  /// off by then, unless the bar hasn't rebuilt since the input went missing.
  required final VoidCallback onIncomplete,
}) {
  /// Creates the input a bar action waits on.
  this;
}
