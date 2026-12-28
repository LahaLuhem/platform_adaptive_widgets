/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart' show ObstructingPreferredSizeWidget;
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show FloatingActionButtonAnimator, FloatingActionButtonLocation, Scaffold;

/// Default value for `resizeToAvoidBottomInset` on `PlatformScaffold` and `PlatformTabScaffold`.
const kDefaultResizeToAvoidBottomInset = true;

/// Default value for `useSafeArea` on `PlatformScaffold`, `openPlatformSheet` and `openPlatformFullscreenDialog`.
/// Off, so a list can scroll under an iOS bar.
const kDefaultUseSafeArea = false;

/// What both records take, by `APPENDIX.md#field-classification`.
base class const _PlatformScaffoldData({
  /// Forwards to [Scaffold.backgroundColor] on Material and [CupertinoPageScaffold.backgroundColor]
  /// on Cupertino.
  final Color? backgroundColor,
});

/// `PlatformScaffold`'s settings for Material only. They win over the widget's own.
// Named after what it configures, like every data file.
// ignore: prefer-match-file-name
base class const MaterialScaffoldData({
  super.backgroundColor,

  /// Forwards to [Scaffold.appBar].
  final PreferredSizeWidget? appBar,

  /// Forwards to [Scaffold.floatingActionButton].
  final Widget? floatingActionButton,

  /// Forwards to [Scaffold.floatingActionButtonLocation].
  final FloatingActionButtonLocation? floatingActionButtonLocation,

  /// How the button moves when its location changes.
  final FloatingActionButtonAnimator? floatingActionButtonAnimator,

  /// Pinned along the bottom, above any [bottomNavigationBar].
  final List<Widget>? persistentFooterButtons,

  /// Forwards to [Scaffold.persistentFooterAlignment].
  final AlignmentDirectional persistentFooterAlignment = kDefaultPersistentFooterAlignment,

  /// Forwards to [Scaffold.persistentFooterDecoration].
  final BoxDecoration? persistentFooterDecoration,

  /// Slides in from the start edge.
  final Widget? drawer,

  /// Fires with `true` on open, `false` on close.
  final void Function(bool)? onDrawerChanged,

  /// Slides in from the end edge.
  final Widget? endDrawer,

  /// Forwards to [Scaffold.onEndDrawerChanged].
  final void Function(bool)? onEndDrawerChanged,

  /// A sheet that stays put, unlike the one `openPlatformSheet` puts up.
  final Widget? bottomSheet,

  /// A plain bottom bar, like a `BottomAppBar`. Tabs want a `PlatformTabScaffold`.
  final Widget? bottomNavigationBar,

  /// Leaves room for the status bar.
  final bool primary = kPrimary,

  /// {@macro material_ui.DrawerController.dragStartBehavior}
  final DragStartBehavior drawerDragStartBehavior = kDrawerDragStartBehavior,

  /// Runs the body under the [bottomNavigationBar].
  final bool extendBody = kExtendBody,

  /// Forwards to [Scaffold.drawerBarrierDismissible].
  final bool drawerBarrierDismissible = kDrawerBarrierDismissible,

  /// Runs the body under the [appBar].
  final bool extendBodyBehindAppBar = kExtendBodyBehindAppBar,

  /// Forwards to [Scaffold.drawerScrimColor].
  final Color? drawerScrimColor,

  /// Forwards to [Scaffold.bottomSheetScrimBuilder].
  final Widget? Function(BuildContext, Animation<double>)? bottomSheetScrimBuilder,

  /// How wide a strip along the edge starts a drawer drag.
  final double? drawerEdgeDragWidth,

  /// Forwards to [Scaffold.drawerEnableOpenDragGesture].
  final bool drawerEnableOpenDragGesture = kDrawerEnableOpenDragGesture,

  /// Forwards to [Scaffold.endDrawerEnableOpenDragGesture].
  final bool endDrawerEnableOpenDragGesture = kEndDrawerEnableOpenDragGesture,

  /// Forwards to [Scaffold.restorationId].
  final String? restorationId,
}) extends _PlatformScaffoldData {
  /// Default value for [persistentFooterAlignment].
  static const kDefaultPersistentFooterAlignment = AlignmentDirectional.centerEnd;

  /// Default value for [primary].
  static const kPrimary = true;

  /// Default value for [drawerDragStartBehavior].
  static const kDrawerDragStartBehavior = DragStartBehavior.start;

  /// Default value for [extendBody].
  static const kExtendBody = false;

  /// Default value for [drawerBarrierDismissible].
  static const kDrawerBarrierDismissible = true;

  /// Default value for [extendBodyBehindAppBar].
  static const kExtendBodyBehindAppBar = false;

  /// Default value for [drawerEnableOpenDragGesture].
  static const kDrawerEnableOpenDragGesture = true;

  /// Default value for [endDrawerEnableOpenDragGesture].
  static const kEndDrawerEnableOpenDragGesture = true;

  /// Default value for [bottomSheetScrimBuilder].
  @Deprecated('Use `const Scaffold().bottomSheetScrimBuilder`. Goes in the next major.')
  static Widget kDefaultBottomSheetScrimBuilder(
    BuildContext context,
    Animation<double> animation,
  ) => const Scaffold().bottomSheetScrimBuilder(context, animation)!;

  /// Creates Material-side scaffold settings.
  this;
}

/// `PlatformScaffold`'s settings for Cupertino only. They win over the widget's own.
base class const CupertinoScaffoldData({
  super.backgroundColor,

  /// Forwards to [CupertinoPageScaffold.navigationBar].
  final ObstructingPreferredSizeWidget? navigationBar,
}) extends _PlatformScaffoldData {
  /// Creates Cupertino-side scaffold settings.
  this;
}
