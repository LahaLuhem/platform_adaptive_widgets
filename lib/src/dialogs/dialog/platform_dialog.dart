/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
/// @docImport '/src/dialogs/sheet/platform_sheet.dart';
/// @docImport '/src/interaction/close_button/platform_close_button.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageRoute;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Dialog;

import '/src/dialogs/dialog/platform_dialog_data.dart';
import '/src/dialogs/internal/builder_invariant.dart';
import '/src/dialogs/internal/const_values.dart';
import '/src/dialogs/internal/dialog_routes.dart';
import '/src/dialogs/internal/until_content_gone.dart';
import '/src/layout/app_bar/platform_app_bar_data.dart';
import '/src/layout/scaffold/platform_scaffold.dart';
import '/src/layout/scaffold/platform_scaffold_data.dart';
import '/src/utils/design_language.dart';

/// Shows a full-screen modal dialog: [Dialog.fullscreen] on Material, a full-screen [CupertinoPageRoute]
/// on Cupertino. It's for long or multistep tasks. Extra content or a short task fits [openPlatformSheet].
///
/// You hand over the page's parts, the bar and the body, and the package builds a [PlatformScaffold]
/// from them. That way the bar gets each platform's close button (M3's X, Cupertino's Cancel) and the
/// body sits on a page background. On Cupertino the bar is the only way out, since a full-screen page
/// can't be swiped back.
///
/// Both builders get the dialog's own context, so an action in the bar, like a Save, closes this dialog
/// through it, whichever navigator opened it. A body that doesn't scroll wants [useSafeArea], or iOS draws
/// it under the bar.
///
/// Returns what the bar's action pops, or null for any other way out. It completes once the dialog's
/// widgets are gone, so you can dispose what they use right after the `await`.
///
/// Guidelines: [M3 full-screen dialogs](https://m3.material.io/components/dialogs/guidelines),
/// [HIG full-screen modals](https://developer.apple.com/design/human-interface-guidelines/modality#Best-practices).
Future<T?> openPlatformFullscreenDialog<T>({
  required BuildContext context,
  required PlatformAppBarData Function(BuildContext context) appBarBuilder,
  required WidgetBuilder builder,
  bool useSafeArea = kDefaultUseSafeArea,
  Color? backgroundColor,
  RouteSettings? routeSettings,
  bool useRootNavigator = kDefaultUseRootNavigator,
  bool? requestFocus,
  MaterialFullscreenDialogData materialDialogData = const MaterialFullscreenDialogData(),
}) => untilContentGone<T>(
  builder,
  (builder) => _showFullscreenDialog<T>(
    context: context,
    appBarBuilder: appBarBuilder,
    builder: builder,
    useSafeArea: useSafeArea,
    backgroundColor: backgroundColor,
    routeSettings: routeSettings,
    useRootNavigator: useRootNavigator,
    requestFocus: requestFocus,
    materialDialogData: materialDialogData,
  ),
);

/// Shows a full-screen modal dialog: [Dialog.fullscreen] on Material, a full-screen [CupertinoPageRoute]
/// on Cupertino. It's for long or multistep tasks. Extra content or a short task fits [showPlatformSheet].
///
/// You hand over the page's parts, the bar and the body, and the package builds a [PlatformScaffold]
/// from them. That way the bar gets each platform's close button (M3's X, Cupertino's Cancel) and the
/// body sits on a page background. On Cupertino the bar is the only way out, since a full-screen page
/// can't be swiped back.
///
/// Both builders get the dialog's own context, so an action in the bar, like a Save, closes this dialog
/// through it, whichever navigator opened it. A body that doesn't scroll wants [useSafeArea], or iOS draws
/// it under the bar.
///
/// Guidelines: [M3 full-screen dialogs](https://m3.material.io/components/dialogs/guidelines),
/// [HIG full-screen modals](https://developer.apple.com/design/human-interface-guidelines/modality#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/dialogs/dialog/platform_dialog.dart#fullscreen_dialog}
Future<T?> showPlatformFullscreenDialog<T>({
  required BuildContext context,
  required PlatformAppBarData Function(BuildContext context) appBarBuilder,
  required WidgetBuilder builder,
  bool useSafeArea = kDefaultUseSafeArea,
  Color? backgroundColor,
  RouteSettings? routeSettings,
  bool useRootNavigator = kDefaultUseRootNavigator,
  bool? requestFocus,
  MaterialFullscreenDialogData materialDialogData = const MaterialFullscreenDialogData(),
}) => _showFullscreenDialog<T>(
  context: context,
  appBarBuilder: appBarBuilder,
  builder: builder,
  useSafeArea: useSafeArea,
  backgroundColor: backgroundColor,
  routeSettings: routeSettings,
  useRootNavigator: useRootNavigator,
  requestFocus: requestFocus,
  materialDialogData: materialDialogData,
);

Future<T?> _showFullscreenDialog<T>({
  required BuildContext context,
  required PlatformAppBarData Function(BuildContext context) appBarBuilder,
  required WidgetBuilder builder,
  required bool useSafeArea,
  required Color? backgroundColor,
  required RouteSettings? routeSettings,
  required bool useRootNavigator,
  required bool? requestFocus,
  required MaterialFullscreenDialogData materialDialogData,
}) {
  // Built by the package rather than the caller, so the close button and page background can't be
  // forgotten.
  Widget page(BuildContext context) => PlatformScaffold(
    appBarData: appBarBuilder(context),
    backgroundColor: backgroundColor,
    useSafeArea: useSafeArea,
    body: builder(context),
  );

  return switch (designLanguage) {
    .material => showMaterialDialogRoute(
      context: context,
      builder: (context) => Dialog.fullscreen(
        insetAnimationDuration: materialDialogData.insetAnimationDuration,
        insetAnimationCurve: materialDialogData.insetAnimationCurve,
        semanticsRole: materialDialogData.semanticsRole,
        child: page(context),
      ),
      isFullscreenRoute: true,
      // A full-screen dialog has no outside, so the barrier settings don't apply and it covers the status bar.
      barrierDismissible: false,
      barrierColor: null,
      barrierLabel: null,
      useSafeArea: false,
      anchorPoint: materialDialogData.anchorPoint,
      routeSettings: routeSettings,
      useRootNavigator: useRootNavigator,
      requestFocus: requestFocus,
      animationStyle: materialDialogData.animationStyle,
      traversalEdgeBehavior: materialDialogData.traversalEdgeBehavior,
    ),
    .cupertino => _showCupertinoFullscreenDialog(
      context: context,
      builder: page,
      routeSettings: routeSettings,
      useRootNavigator: useRootNavigator,
      requestFocus: requestFocus,
    ),
  };
}

/// Shows a modal dialog with no surface wrapped around your content at all. You get the platform's barrier
/// and transition, and everything inside is yours: a floating image, a hand-painted card, an onboarding
/// coachmark. Content or a short task fits [openPlatformSheet] instead.
///
/// **On Cupertino, tapping outside does nothing by default.** That matches the HIG, where an alert closes
/// from a button rather than a tap outside, and there's no system back button to fall back on. So your
/// content needs its own way out, like a [PlatformCloseButton], or the dialog is a dead end. `barrierDismissible: true`
/// opts out.
///
/// Either pass [builder] for content shared across both, or pass [materialBuilder] and [cupertinoBuilder]
/// together. Mixing the 2 trips an assert.
///
/// Returns what your content pops, or null for any other way out. It completes once your content is gone,
/// so you can dispose what it uses right after the `await`.
///
/// Guidelines: [M3 dialogs](https://m3.material.io/components/dialogs/guidelines),
/// [HIG modality](https://developer.apple.com/design/human-interface-guidelines/modality#Best-practices).
Future<T?> openPlatformRawDialog<T>({
  required BuildContext context,
  WidgetBuilder? builder,
  WidgetBuilder? materialBuilder,
  WidgetBuilder? cupertinoBuilder,
  Offset? anchorPoint,
  Color? barrierColor,
  bool? barrierDismissible,
  String? barrierLabel,
  RouteSettings? routeSettings,
  bool useRootNavigator = kDefaultUseRootNavigator,
  bool? requestFocus,
}) {
  assertBuilderInvariant(
    hasBuilder: builder != null,
    hasMaterialBuilder: materialBuilder != null,
    hasCupertinoBuilder: cupertinoBuilder != null,
  );

  return untilContentGone<T>(
    switch (designLanguage) {
      .material => materialBuilder ?? builder!,
      .cupertino => cupertinoBuilder ?? builder!,
    },
    (builder) => _showRawDialog<T>(
      context: context,
      builder: builder,
      anchorPoint: anchorPoint,
      barrierColor: barrierColor,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      routeSettings: routeSettings,
      useRootNavigator: useRootNavigator,
      requestFocus: requestFocus,
    ),
  );
}

/// Shows a modal dialog with no surface wrapped around your content at all. You get the platform's barrier
/// and transition, and everything inside is yours: a floating image, a hand-painted card, an onboarding
/// coachmark. Content or a short task fits [showPlatformSheet] instead.
///
/// **On Cupertino, tapping outside does nothing by default.** That matches the HIG, where an alert closes
/// from a button rather than a tap outside, and there's no system back button to fall back on. So your
/// content needs its own way out, like a [PlatformCloseButton], or the dialog is a dead end. `barrierDismissible: true`
/// opts out.
///
/// Either pass [builder] for content shared across both, or pass [materialBuilder] and [cupertinoBuilder]
/// together. Mixing the 2 trips an assert.
///
/// Guidelines: [M3 dialogs](https://m3.material.io/components/dialogs/guidelines),
/// [HIG modality](https://developer.apple.com/design/human-interface-guidelines/modality#Best-practices).
Future<T?> showPlatformRawDialog<T>({
  required BuildContext context,
  WidgetBuilder? builder,
  WidgetBuilder? materialBuilder,
  WidgetBuilder? cupertinoBuilder,
  Offset? anchorPoint,
  Color? barrierColor,
  bool? barrierDismissible,
  String? barrierLabel,
  RouteSettings? routeSettings,
  bool useRootNavigator = kDefaultUseRootNavigator,
  bool? requestFocus,
}) {
  assertBuilderInvariant(
    hasBuilder: builder != null,
    hasMaterialBuilder: materialBuilder != null,
    hasCupertinoBuilder: cupertinoBuilder != null,
  );

  return _showRawDialog<T>(
    context: context,
    builder: switch (designLanguage) {
      .material => materialBuilder ?? builder!,
      .cupertino => cupertinoBuilder ?? builder!,
    },
    anchorPoint: anchorPoint,
    barrierColor: barrierColor,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    routeSettings: routeSettings,
    useRootNavigator: useRootNavigator,
    requestFocus: requestFocus,
  );
}

// Takes the one builder its look uses, since a call handing over both would trip the AOT-pruning guard.
Future<T?> _showRawDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  required Offset? anchorPoint,
  required Color? barrierColor,
  required bool? barrierDismissible,
  required String? barrierLabel,
  required RouteSettings? routeSettings,
  required bool useRootNavigator,
  required bool? requestFocus,
}) => switch (designLanguage) {
  .material => showMaterialDialogRoute(
    context: context,
    // No Dialog wrap, the caller owns the surface.
    builder: builder,
    isFullscreenRoute: false,
    anchorPoint: anchorPoint,
    barrierColor: barrierColor,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    routeSettings: routeSettings,
    useRootNavigator: useRootNavigator,
    requestFocus: requestFocus,
    animationStyle: null,
    traversalEdgeBehavior: null,
    useSafeArea: kDefaultMaterialDialogUseSafeArea,
  ),
  .cupertino => showCupertinoDialogRoute(
    context: context,
    // No CupertinoPopupSurface wrap, the caller owns the surface.
    builder: builder,
    anchorPoint: anchorPoint,
    barrierColor: barrierColor,
    barrierDismissible: barrierDismissible,
    barrierLabel: barrierLabel,
    routeSettings: routeSettings,
    useRootNavigator: useRootNavigator,
    requestFocus: requestFocus,
  ),
};

/// A page route rather than a dialog one, since that's what a Cupertino full-screen modal is. See [showMaterialDialogRoute].
Future<T?> _showCupertinoFullscreenDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  required RouteSettings? routeSettings,
  required bool useRootNavigator,
  required bool? requestFocus,
}) => Navigator.of(context, rootNavigator: useRootNavigator).push(
  CupertinoPageRoute<T>(
    builder: builder,
    settings: routeSettings,
    requestFocus: requestFocus,
    fullscreenDialog: true,
  ),
);
