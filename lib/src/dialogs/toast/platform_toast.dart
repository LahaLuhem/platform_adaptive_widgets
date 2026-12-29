/// @docImport '/src/layout/app/platform_app.dart';
library;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ScaffoldMessenger, SnackBar, SnackBarAction;

import '/src/dialogs/internal/cupertino_toast_banner.dart';
import '/src/dialogs/internal/cupertino_toast_messenger.dart';
import '/src/dialogs/toast/platform_toast_data.dart';
import '/src/utils/design_language.dart';

/// Shows a short message with at most one [action], like Undo. A [SnackBar] along the bottom on Material,
/// and on Cupertino a banner that slides down from under the status bar. The returned future completes
/// once it's gone.
///
/// Without an action it leaves after [duration]. With one it stays until someone taps the action or
/// dismisses the toast, since a timer could take the action away before they get to it
/// ([HIG accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility#Cognitive)).
///
/// Needs a [PlatformApp] above [context]. The next toast waits until this one is gone
/// ([M3 snackbar](https://m3.material.io/components/snackbar/guidelines)).
///
/// **On Cupertino, prefer showing the change itself**, like a row that goes away or a label that updates.
/// iOS has no toast, so the package draws this one
/// ([HIG feedback](https://developer.apple.com/design/human-interface-guidelines/feedback#Best-practices)).
///
/// For something people have to acknowledge, use `showPlatformAcknowledge`.
///
/// For Material's `SnackBarClosedReason`, use `ScaffoldMessenger` itself.
///
/// Known Flutter gap: on Material, the future of a waiting toast never completes if
/// `ScaffoldMessengerState.clearSnackBars` drops it
/// ([flutter/flutter#199562](https://github.com/flutter/flutter/issues/199562)).
///
/// Guidelines: [M3 snackbar](https://m3.material.io/components/snackbar/guidelines),
/// [HIG feedback](https://developer.apple.com/design/human-interface-guidelines/feedback#Best-practices).
Future<void> showPlatformToast({
  required BuildContext context,
  required String message,
  Duration duration = kDefaultPlatformToastDuration,
  PlatformToastAction? action,
  MaterialToastData materialToastData = const MaterialToastData(),
  CupertinoToastData cupertinoToastData = const CupertinoToastData(),
}) => switch (designLanguage) {
  .material =>
    ScaffoldMessenger.of(context)
        .showSnackBar(
          SnackBar(
            content: Text(message),
            duration: duration,
            backgroundColor: materialToastData.backgroundColor,
            elevation: materialToastData.elevation,
            margin: materialToastData.margin,
            padding: materialToastData.padding,
            width: materialToastData.width,
            shape: materialToastData.shape,
            hitTestBehavior: materialToastData.hitTestBehavior,
            behavior: materialToastData.snackBarBehavior,
            action: action == null
                ? null
                : SnackBarAction(label: action.label, onPressed: action.onPressed),
            actionOverflowThreshold: materialToastData.actionOverflowThreshold,
            showCloseIcon: materialToastData.showCloseIcon,
            closeIconColor: materialToastData.closeIconColor,
            clipBehavior: materialToastData.clipBehavior,
            animation: materialToastData.animation,
            onVisible: materialToastData.onVisible,
            dismissDirection: materialToastData.dismissDirection,
          ),
        )
        .closed,
  .cupertino => CupertinoToastMessenger.of(context).show(
    (onGone) => CupertinoToastBanner(
      message: message,
      duration: duration,
      action: action,
      cupertinoToastData: cupertinoToastData,
      onGone: onGone,
    ),
  ),
};
