import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/src/dialogs/choices/platform_choice.dart';
import '/src/dialogs/internal/cupertino_choices_sheet.dart';
import '/src/dialogs/internal/platform_confirm_alert.dart';
import '/src/dialogs/modal_bottom_sheet/platform_modal_bottom_sheet_data.dart';
import '/src/utils/design_language.dart';

/// Asks once more before a destructive action, and answers true only on a confirm. Cupertino gets the
/// one-choice action sheet the HIG asks for after a destructive menu item
/// ([HIG pull-down buttons](https://developer.apple.com/design/human-interface-guidelines/pull-down-buttons#Best-practices)),
/// Material a basic dialog.
@internal
Future<bool> showPlatformDestructiveConfirm({
  required BuildContext context,
  required String message,
  required String confirmLabel,
}) => switch (designLanguage) {
  // Delete and discard look the same in both, so .delete stands in for either.
  .material => showPlatformConfirmAlert(
    context: context,
    // Its one sentence is the alert's title, which Material shows as the text.
    title: message,
    confirmLabel: confirmLabel,
    actionKind: .delete,
  ),
  .cupertino => showCupertinoChoicesSheet(
    context: context,
    choices: {PlatformChoice(value: true, label: confirmLabel, actionKind: .delete)},
    title: null,
    message: message,
    scrollController: null,
    cupertinoModalPopupData: const CupertinoModalPopupData(),
    anchorPoint: null,
    barrierColor: null,
    routeSettings: null,
    useRootNavigator: null,
    requestFocus: null,
  ).then((isConfirmed) => isConfirmed ?? false),
};

/// Calls [onConfirmed] after a yes to [confirmMessage], or right away without one.
@internal
Future<void> runAfterConfirm({
  required BuildContext context,
  required String? confirmMessage,
  required String confirmLabel,
  required VoidCallback onConfirmed,
}) async {
  if (confirmMessage == null ||
      await showPlatformDestructiveConfirm(
        context: context,
        message: confirmMessage,
        confirmLabel: confirmLabel,
      )) {
    onConfirmed();
  }
}
