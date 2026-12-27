// The alert's own action button lives with the alert.
// ignore_for_file: prefer-match-file-name

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoAlertDialog, CupertinoDialogAction, showCupertinoDialog;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show AlertDialog, TextButton, Theme, showDialog;

import '/src/dialogs/internal/const_values.dart';
import '/src/dialogs/platform_action_kind.dart';
import '/src/dialogs/platform_alert_dialog_data.dart';
import '/src/foundation/platform_widget_base.dart';
import '/src/interaction/internal/material_destructive_tier.dart';
import '/src/utils/design_language.dart';

/// M3 pads a dialog 24 on every side, where Flutter leaves only its under-title gap of 16 above an
/// untitled message ([flutter/flutter#195096](https://github.com/flutter/flutter/issues/195096)).
const _kMaterialUntitledContentPadding = EdgeInsets.all(24);

/// The alert under `showPlatformAcknowledge` and `showPlatformConfirm`, [AlertDialog] on Material and
/// [CupertinoAlertDialog] on Cupertino. Not exported, so only those jobs pick its actions.
@internal
Future<T?> showPlatformAlertDialog<T>({
  required BuildContext context,
  // The HIG gives every alert one.
  required Widget title,
  Widget? content,
  List<Widget> actions = const <Widget>[],
  Offset? anchorPoint,
  Color? barrierColor,
  bool? barrierDismissible,
  String? barrierLabel,
  RouteSettings? routeSettings,
  bool useRootNavigator = kDefaultUseRootNavigator,
  bool? requestFocus,
  MaterialAlertDialogData materialAlertDialogData = const MaterialAlertDialogData(),
  CupertinoAlertDialogData cupertinoAlertDialogData = const CupertinoAlertDialogData(),
}) => switch (designLanguage) {
  .material => showDialog(
    context: context,
    builder: (_) => AlertDialog(
      // M3 needs text but not a headline, so a lone title becomes the text.
      title: content == null ? null : title,
      content: content ?? title,
      actions: actions,
      icon: materialAlertDialogData.icon,
      iconPadding: materialAlertDialogData.iconPadding,
      iconColor: materialAlertDialogData.iconColor,
      titlePadding: materialAlertDialogData.titlePadding,
      titleTextStyle: materialAlertDialogData.titleTextStyle,
      contentPadding:
          materialAlertDialogData.contentPadding ??
          // An icon keeps M3's gap of 16 under it, which Flutter already gets right.
          (content == null && materialAlertDialogData.icon == null
              ? _kMaterialUntitledContentPadding
              : null),
      contentTextStyle: materialAlertDialogData.contentTextStyle,
      actionsPadding: materialAlertDialogData.actionsPadding,
      actionsAlignment: materialAlertDialogData.actionsAlignment,
      actionsOverflowAlignment: materialAlertDialogData.actionsOverflowAlignment,
      actionsOverflowDirection: materialAlertDialogData.actionsOverflowDirection,
      actionsOverflowButtonSpacing: materialAlertDialogData.actionsOverflowButtonSpacing,
      buttonPadding: materialAlertDialogData.buttonPadding,
      backgroundColor: materialAlertDialogData.backgroundColor,
      elevation: materialAlertDialogData.elevation,
      shadowColor: materialAlertDialogData.shadowColor,
      surfaceTintColor: materialAlertDialogData.surfaceTintColor,
      semanticLabel: materialAlertDialogData.semanticLabel,
      insetPadding: materialAlertDialogData.insetPadding,
      clipBehavior: materialAlertDialogData.clipBehavior,
      shape: materialAlertDialogData.shape,
      alignment: materialAlertDialogData.alignment,
      constraints: materialAlertDialogData.constraints,
      scrollable: materialAlertDialogData.scrollable,
    ),
    anchorPoint: anchorPoint,
    barrierColor: barrierColor,
    barrierDismissible: barrierDismissible ?? kMaterialBarrierDismissible,
    barrierLabel: barrierLabel,
    routeSettings: routeSettings,
    useRootNavigator: useRootNavigator,
    requestFocus: requestFocus,
  ),
  .cupertino => showCupertinoDialog(
    context: context,
    builder: (_) => CupertinoAlertDialog(
      title: title,
      content: content,
      actions: actions,
      scrollController: cupertinoAlertDialogData.scrollController,
      actionScrollController: cupertinoAlertDialogData.actionScrollController,
      insetAnimationDuration: cupertinoAlertDialogData.insetAnimationDuration,
      insetAnimationCurve: cupertinoAlertDialogData.insetAnimationCurve,
    ),
    anchorPoint: anchorPoint,
    barrierColor: barrierColor,
    barrierDismissible: barrierDismissible ?? kCupertinoBarrierDismissible,
    barrierLabel: barrierLabel,
    routeSettings: routeSettings,
    useRootNavigator: useRootNavigator,
    requestFocus: requestFocus,
  ),
};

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
    style: actionKind != .delete && actionKind != .discard
        ? null
        : MaterialDestructiveTier.plain.buttonStyleOf(Theme.of(context).colorScheme),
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
