/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
/// @docImport 'package:material_ui/material_ui.dart';
library;

import 'package:flutter/widgets.dart';

import '/src/dialogs/internal/const_values.dart';
import '/src/dialogs/internal/platform_alert_dialog.dart';
import '/src/dialogs/internal/platform_dialog_action.dart';
import '/src/dialogs/platform_alert_dialog_data.dart';
import '/src/utils/internal/material_localizations_or_english.dart';

/// The English default [showPlatformAcknowledge]'s `okLabel` had.
@Deprecated("It's in the app's language now.")
const kDefaultPlatformAcknowledgeOkLabel = 'OK';

/// Shows an alert with one OK button, [AlertDialog] on Material and [CupertinoAlertDialog] on Cupertino.
/// Its future completes as soon as it closes, while the alert is still on its way out.
///
/// For anything the app shouldn't continue past until it's been seen: errors, irreversible confirmations.
/// Routine feedback wants `showPlatformToast` instead, or on Cupertino, showing the change itself.
///
/// Add a [message] only if it adds something, as the HIG asks. Without one, Material shows [title] as
/// the alert's text, since M3 needs text but not a headline.
///
/// Guidelines: [M3 dialogs](https://m3.material.io/components/dialogs/guidelines),
/// [HIG alerts](https://developer.apple.com/design/human-interface-guidelines/alerts#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/dialogs/acknowledge/platform_acknowledge_snippet.dart#platform_acknowledge}
Future<void> showPlatformAcknowledge({
  required BuildContext context,
  required String title,
  String? message,
  String? okLabel,
  Offset? anchorPoint,
  Color? barrierColor,
  bool? barrierDismissible,
  String? barrierLabel,
  RouteSettings? routeSettings,
  bool useRootNavigator = kDefaultUseRootNavigator,
  bool? requestFocus,
  MaterialAlertDialogData materialAlertDialogData = const MaterialAlertDialogData(),
  CupertinoAlertDialogData cupertinoAlertDialogData = const CupertinoAlertDialogData(),
}) {
  final upstreamOkLabel = materialLocalizationsOrEnglish(context).okButtonLabel;
  // Spanish and 7 more have it in capitals upstream, like ACEPTAR, which M3 and the HIG rule out:
  // https://github.com/flutter/flutter/issues/199514
  final isInCapitals =
      upstreamOkLabel.length > 'OK'.length && upstreamOkLabel == upstreamOkLabel.toUpperCase();
  final translatedLabel = !isInCapitals
      ? upstreamOkLabel
      : upstreamOkLabel.toLowerCase().replaceRange(0, 1, upstreamOkLabel[0]);

  return showPlatformAlertDialog(
    context: context,
    title: Text(title),
    content: message == null ? null : Text(message),
    anchorPoint: anchorPoint,
    barrierColor: barrierColor,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    routeSettings: routeSettings,
    useRootNavigator: useRootNavigator,
    requestFocus: requestFocus,
    materialAlertDialogData: materialAlertDialogData,
    cupertinoAlertDialogData: cupertinoAlertDialogData,
    actions: [
      PlatformDialogAction(
        actionKind: .normal,
        onPressed: (context) => Navigator.maybeOf(context)?.pop(),
        child: Text(okLabel ?? translatedLabel),
      ),
    ],
  );
}
