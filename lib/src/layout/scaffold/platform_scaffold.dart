/// @docImport '/src/layout/app_bar/platform_app_bar.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoPageScaffold;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Scaffold;

import '/src/foundation/platform_widget_base.dart';
import '/src/layout/app_bar/platform_app_bar_data.dart';
import '/src/layout/internal/body_safe_area.dart';
import '/src/layout/scaffold/platform_scaffold_data.dart';

/// `Scaffold` on Material, `CupertinoPageScaffold` on Cupertino.
///
/// Per-platform tuning lives in [materialScaffoldData] / [cupertinoScaffoldData], which can also override
/// [backgroundColor] on one side alone.
///
/// Example:
/// {@example /example/lib/snippets/layout/scaffold/platform_scaffold.dart#platform_scaffold}
class const PlatformScaffold({
  /// On iOS it runs under the bar, which a scroll view pads for itself. Anything else wants [useSafeArea].
  required final Widget body,

  /// Material-branch overrides, plus the knobs Cupertino has no answer for.
  final MaterialScaffoldData materialScaffoldData = const MaterialScaffoldData(),

  /// Cupertino-branch overrides, plus the knobs Material has no answer for.
  final CupertinoScaffoldData cupertinoScaffoldData = const CupertinoScaffoldData(),

  /// The bar across the top. [PlatformAppBar] is the ready-made one, and gets unwrapped to the right
  /// widget on each branch.
  final PlatformAppBarData? appBarData,

  /// Forwards to [Scaffold.backgroundColor] on Material and [CupertinoPageScaffold.backgroundColor]
  /// on Cupertino.
  final Color? backgroundColor,

  /// Shrinks the body when the keyboard comes up, rather than letting it hide the bottom.
  final bool resizeToAvoidBottomInset = kDefaultResizeToAvoidBottomInset,

  /// Keeps the body clear of the bar, the status bar, the home indicator or gesture bar, and any notch.
  final bool useSafeArea = kDefaultUseSafeArea,
  super.widgetKey,
  super.key,
}) extends PlatformWidgetKeyedBase {
  /// Creates a platform-adaptive scaffold.
  this;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) {
    // Shared values resolved once, both bottomSheetScrimBuilder branches below pass the identical set.
    final appBar = materialScaffoldData.appBar ?? appBarData?.materialBuilder(context);
    final resolvedBody = BodySafeArea(isOn: useSafeArea, child: body);
    final resolvedBackgroundColor = materialScaffoldData.backgroundColor ?? backgroundColor;
    final persistentFooterAlignment = materialScaffoldData.persistentFooterAlignment;
    final primary = materialScaffoldData.primary;
    final drawerDragStartBehavior = materialScaffoldData.drawerDragStartBehavior;
    final extendBody = materialScaffoldData.extendBody;
    final drawerBarrierDismissible = materialScaffoldData.drawerBarrierDismissible;
    final extendBodyBehindAppBar = materialScaffoldData.extendBodyBehindAppBar;
    final drawerEnableOpenDragGesture = materialScaffoldData.drawerEnableOpenDragGesture;
    final endDrawerEnableOpenDragGesture = materialScaffoldData.endDrawerEnableOpenDragGesture;

    // Scaffold's own default for bottomSheetScrimBuilder is private, so the param is omitted rather
    // than filled with a copy of it that could drift.
    return materialScaffoldData.bottomSheetScrimBuilder == null
        ? Scaffold(
            key: widgetKey,
            appBar: appBar,
            backgroundColor: resolvedBackgroundColor,
            resizeToAvoidBottomInset: resizeToAvoidBottomInset,
            body: resolvedBody,
            floatingActionButton: materialScaffoldData.floatingActionButton,
            floatingActionButtonLocation: materialScaffoldData.floatingActionButtonLocation,
            floatingActionButtonAnimator: materialScaffoldData.floatingActionButtonAnimator,
            persistentFooterButtons: materialScaffoldData.persistentFooterButtons,
            persistentFooterAlignment: persistentFooterAlignment,
            persistentFooterDecoration: materialScaffoldData.persistentFooterDecoration,
            drawer: materialScaffoldData.drawer,
            onDrawerChanged: materialScaffoldData.onDrawerChanged,
            endDrawer: materialScaffoldData.endDrawer,
            onEndDrawerChanged: materialScaffoldData.onEndDrawerChanged,
            bottomSheet: materialScaffoldData.bottomSheet,
            bottomNavigationBar: materialScaffoldData.bottomNavigationBar,
            primary: primary,
            drawerDragStartBehavior: drawerDragStartBehavior,
            extendBody: extendBody,
            drawerBarrierDismissible: drawerBarrierDismissible,
            extendBodyBehindAppBar: extendBodyBehindAppBar,
            drawerScrimColor: materialScaffoldData.drawerScrimColor,
            drawerEdgeDragWidth: materialScaffoldData.drawerEdgeDragWidth,
            drawerEnableOpenDragGesture: drawerEnableOpenDragGesture,
            endDrawerEnableOpenDragGesture: endDrawerEnableOpenDragGesture,
            restorationId: materialScaffoldData.restorationId,
          )
        : Scaffold(
            key: widgetKey,
            appBar: appBar,
            backgroundColor: resolvedBackgroundColor,
            resizeToAvoidBottomInset: resizeToAvoidBottomInset,
            body: resolvedBody,
            floatingActionButton: materialScaffoldData.floatingActionButton,
            floatingActionButtonLocation: materialScaffoldData.floatingActionButtonLocation,
            floatingActionButtonAnimator: materialScaffoldData.floatingActionButtonAnimator,
            persistentFooterButtons: materialScaffoldData.persistentFooterButtons,
            persistentFooterAlignment: persistentFooterAlignment,
            persistentFooterDecoration: materialScaffoldData.persistentFooterDecoration,
            drawer: materialScaffoldData.drawer,
            onDrawerChanged: materialScaffoldData.onDrawerChanged,
            endDrawer: materialScaffoldData.endDrawer,
            onEndDrawerChanged: materialScaffoldData.onEndDrawerChanged,
            bottomSheet: materialScaffoldData.bottomSheet,
            bottomNavigationBar: materialScaffoldData.bottomNavigationBar,
            primary: primary,
            drawerDragStartBehavior: drawerDragStartBehavior,
            extendBody: extendBody,
            drawerBarrierDismissible: drawerBarrierDismissible,
            extendBodyBehindAppBar: extendBodyBehindAppBar,
            drawerScrimColor: materialScaffoldData.drawerScrimColor,
            bottomSheetScrimBuilder: materialScaffoldData.bottomSheetScrimBuilder!,
            drawerEdgeDragWidth: materialScaffoldData.drawerEdgeDragWidth,
            drawerEnableOpenDragGesture: drawerEnableOpenDragGesture,
            endDrawerEnableOpenDragGesture: endDrawerEnableOpenDragGesture,
            restorationId: materialScaffoldData.restorationId,
          );
  }

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) => CupertinoPageScaffold(
    key: widgetKey,
    navigationBar: cupertinoScaffoldData.navigationBar ?? appBarData?.cupertinoBuilder(context),
    backgroundColor: cupertinoScaffoldData.backgroundColor ?? backgroundColor,
    resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    child: BodySafeArea(isOn: useSafeArea, child: body),
  );
}
