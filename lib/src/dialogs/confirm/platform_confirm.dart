/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
/// @docImport 'package:material_ui/material_ui.dart';
library;

import 'package:flutter/widgets.dart';

import '/src/dialogs/internal/const_values.dart';
import '/src/dialogs/internal/platform_confirm_alert.dart';
import '/src/dialogs/platform_action_kind.dart';
import '/src/dialogs/platform_alert_dialog_data.dart';

/// Asks before an action, with [AlertDialog] on Material and [CupertinoAlertDialog] on Cupertino.
///
/// Cancel comes translated and placed per platform. Name the action in [confirmLabel], like Delete,
/// not OK.
///
/// Returns whether the person confirmed, or `false` for any other way out. It completes as soon as it
/// closes, while the dialog is still on its way out.
///
/// Guidelines: [M3 dialogs](https://m3.material.io/components/dialogs/guidelines),
/// [HIG alerts](https://developer.apple.com/design/human-interface-guidelines/alerts).
///
/// Example:
/// {@example /example/lib/snippets/dialogs/confirm/platform_confirm_snippet.dart#platform_confirm}
Future<bool> showPlatformConfirm({
  required BuildContext context,
  required String title,
  required String message,
  required String confirmLabel,
  required PlatformActionKind actionKind,
  Offset? anchorPoint,
  Color? barrierColor,
  bool? barrierDismissible,
  String? barrierLabel,
  RouteSettings? routeSettings,
  bool useRootNavigator = kDefaultUseRootNavigator,
  bool? requestFocus,
  MaterialAlertDialogData materialAlertDialogData = const MaterialAlertDialogData(),
  CupertinoAlertDialogData cupertinoAlertDialogData = const CupertinoAlertDialogData(),
}) => showPlatformConfirmAlert(
  context: context,
  title: title,
  message: message,
  confirmLabel: confirmLabel,
  actionKind: actionKind,
  anchorPoint: anchorPoint,
  barrierColor: barrierColor,
  barrierDismissible: barrierDismissible,
  barrierLabel: barrierLabel,
  routeSettings: routeSettings,
  useRootNavigator: useRootNavigator,
  requestFocus: requestFocus,
  materialAlertDialogData: materialAlertDialogData,
  cupertinoAlertDialogData: cupertinoAlertDialogData,
);
