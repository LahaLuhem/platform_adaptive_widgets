/// @docImport 'package:material_ui/material_ui.dart';
/// @docImport '/src/dialogs/choices/platform_choices.dart';
/// @docImport '/src/layout/app_bar/platform_app_bar.dart';
/// @docImport '/src/layout/bottom_actions/platform_bottom_actions.dart';
/// @docImport '/src/painting/list_tile/platform_list_tile.dart';
library;

import 'dart:async' show unawaited;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoColors, CupertinoListTile, CupertinoTheme;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/src/dialogs/internal/platform_destructive_confirm.dart';
import '/src/dialogs/platform_action_kind.dart';
import '/src/foundation/platform_widget_base.dart';
import '/src/interaction/internal/material_action_row.dart';

/// A row that acts on the thing shown, like Delete Contact under a contact's details. A delete or discard
/// turns red, and has to say whether it asks first.
///
/// Other actions go elsewhere:
///
/// - Finishing the screen, like Save: [PlatformAppBar.primaryAction].
/// - Moving on from it, like Continue: [PlatformBottomActions].
/// - Choosing what happens next, like Delete Draft or Save Draft: [showPlatformChoices].
/// - Opening something: [PlatformListTile].
///
/// {@macro platform_adaptive_widgets.disabled_focus_gaps}
///
/// Guidelines: [M3 lists](https://m3.material.io/components/lists/guidelines),
/// [SwiftUI Button](https://developer.apple.com/documentation/swiftui/button).
///
/// Example:
/// {@example /example/lib/snippets/interaction/action_tile/platform_action_tile.dart#platform_action_tile}
class PlatformActionTile extends PlatformWidgetKeyedBase {
  /// Names the action, here and on the confirm's button.
  final String label;

  /// [ListTile.leading] on Material, [CupertinoListTile.leading] on Cupertino. There it keeps the accent
  /// colour beside a red [label], as in SwiftUI. Apple's Contacts avoids the mix by leaving it out.
  final Widget? icon;

  /// False greys it out.
  final bool isEnabled;

  /// Runs on a tap, or after a yes to [confirmMessage].
  final VoidCallback onPressed;

  /// Set by the constructor.
  final PlatformActionKind actionKind;

  /// Asked before it runs. Null when people can undo it, which the HIG says not to ask about
  /// ([HIG alerts](https://developer.apple.com/design/human-interface-guidelines/alerts#Best-practices)).
  final String? confirmMessage;

  /// Something harmless, like Add Field.
  const new normal({
    required this.label,
    required this.onPressed,
    this.icon,
    this.isEnabled = true,
    super.widgetKey,
    super.key,
  }) : actionKind = .normal,
       confirmMessage = null;

  /// Destroys the thing shown, like Delete Contact.
  const new delete({
    required this.label,
    required this.confirmMessage,
    required this.onPressed,
    this.icon,
    this.isEnabled = true,
    super.widgetKey,
    super.key,
  }) : actionKind = .delete;

  /// Loses what the person didn't pick, like Discard Changes.
  const new discard({
    required this.label,
    required this.confirmMessage,
    required this.onPressed,
    this.icon,
    this.isEnabled = true,
    super.widgetKey,
    super.key,
  }) : actionKind = .discard;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) => MaterialActionRow(
    key: widgetKey,
    leading: icon,
    label: label,
    actionKind: actionKind,
    isEnabled: isEnabled,
    onTap: () => unawaited(_run(context)),
  );

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) {
    final icon = this.icon;
    final accentColor = CupertinoTheme.of(context).primaryColor;
    final disabledColor = isEnabled ? null : CupertinoColors.tertiaryLabel.resolveFrom(context);
    final labelColor = actionKind == .normal
        ? accentColor
        : CupertinoColors.systemRed.resolveFrom(context);

    return Semantics(
      button: true,
      // CupertinoListTile can't be disabled yet (https://github.com/flutter/flutter/issues/195327).
      enabled: isEnabled,
      child: CupertinoListTile(
        key: widgetKey,
        leading: icon == null
            ? null
            : IconTheme.merge(
                data: IconThemeData(color: disabledColor ?? accentColor),
                child: icon,
              ),
        title: Text(label, style: TextStyle(color: disabledColor ?? labelColor)),
        // Returning the future would keep the row grey until it completes.
        onTap: isEnabled ? () => unawaited(_run(context)) : null,
      ),
    );
  }

  Future<void> _run(BuildContext context) async {
    final confirmMessage = this.confirmMessage;
    if (confirmMessage != null &&
        !await showPlatformDestructiveConfirm(
          context: context,
          message: confirmMessage,
          confirmLabel: label,
        )) {
      return;
    }

    onPressed();
  }
}
