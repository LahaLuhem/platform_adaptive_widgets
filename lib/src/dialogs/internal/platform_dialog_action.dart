/// @docImport '/src/dialogs/internal/platform_alert_dialog.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDialogAction;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show TextButton, Theme;

import '/src/dialogs/platform_action_kind.dart';
import '/src/foundation/platform_widget_base.dart';
import '/src/interaction/internal/material_destructive_tier.dart';

/// A button for [showPlatformAlertDialog]'s `actions` list. [TextButton] on Material, [CupertinoDialogAction]
/// on Cupertino.
@internal
class const PlatformDialogAction({
  required super.child,

  /// Gets the dialog's own context, so a pop in it closes the dialog.
  final ValueChanged<BuildContext>? onPressed,

  /// What pressing it does, which picks its look on each platform. Null for Cancel.
  final PlatformActionKind? actionKind,
  super.key,
}) extends PlatformWidgetBuilderBase {
  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) => TextButton(
    onPressed: onPressed == null ? null : () => onPressed!(context),
    style: switch (actionKind) {
      .delete ||
      .discard => MaterialDestructiveTier.plain.buttonStyleOf(Theme.of(context).colorScheme),
      .normal || null => null,
    },
    child: child,
  );

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) => CupertinoDialogAction(
    onPressed: onPressed == null ? null : () => onPressed!(context),
    // The HIG's alert table: the person asked for a delete, so only a discard warns.
    isDestructiveAction: actionKind == .discard,
    isDefaultAction: actionKind == .normal,
    child: child,
  );
}
