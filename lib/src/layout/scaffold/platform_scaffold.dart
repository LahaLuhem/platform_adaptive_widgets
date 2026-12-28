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
/// Guidelines: [M3 scaffold](https://m3.material.io/foundations/layout/scaffold/overview),
/// [HIG layout](https://developer.apple.com/design/human-interface-guidelines/layout#Guides-and-safe-areas).
///
/// Example:
/// {@example /example/lib/snippets/layout/scaffold/platform_scaffold_snippet.dart#platform_scaffold}
class const PlatformScaffold({
  /// On iOS it runs under the bar, which a scroll view pads for itself. Anything else wants [useSafeArea].
  required final Widget body,

  /// Material-branch overrides, plus the knobs Cupertino has no answer for.
  final MaterialScaffoldData materialScaffoldData = const MaterialScaffoldData(),

  /// Cupertino-branch overrides, plus the knobs Material has no answer for.
  final CupertinoScaffoldData cupertinoScaffoldData = const CupertinoScaffoldData(),

  /// The bar across the top, usually a [PlatformAppBar].
  final PlatformAppBarData? appBarData,

  /// Forwards to [Scaffold.backgroundColor] on Material and [CupertinoPageScaffold.backgroundColor]
  /// on Cupertino.
  final Color? backgroundColor,

  /// Shrinks the body when the keyboard comes up, rather than letting it hide the bottom.
  final bool resizeToAvoidBottomInset = kDefaultResizeToAvoidBottomInset,

  /// Keeps the body clear of the bars and any notch.
  final bool useSafeArea = kDefaultUseSafeArea,
  super.widgetKey,
  super.key,
}) extends PlatformWidgetKeyedBase {
  /// Creates a platform-adaptive scaffold.
  this;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) => Scaffold(
    key: widgetKey,
    appBar: materialScaffoldData.appBar ?? appBarData?.materialBuilder(context),
    backgroundColor: materialScaffoldData.backgroundColor ?? backgroundColor,
    resizeToAvoidBottomInset: resizeToAvoidBottomInset,
    body: BodySafeArea(isOn: useSafeArea, child: body),
    floatingActionButton: materialScaffoldData.floatingActionButton,
    floatingActionButtonLocation: materialScaffoldData.floatingActionButtonLocation,
    floatingActionButtonAnimator: materialScaffoldData.floatingActionButtonAnimator,
    persistentFooterButtons: materialScaffoldData.persistentFooterButtons,
    persistentFooterAlignment: materialScaffoldData.persistentFooterAlignment,
    persistentFooterDecoration: materialScaffoldData.persistentFooterDecoration,
    drawer: materialScaffoldData.drawer,
    onDrawerChanged: materialScaffoldData.onDrawerChanged,
    endDrawer: materialScaffoldData.endDrawer,
    onEndDrawerChanged: materialScaffoldData.onEndDrawerChanged,
    bottomSheet: materialScaffoldData.bottomSheet,
    bottomNavigationBar: materialScaffoldData.bottomNavigationBar,
    primary: materialScaffoldData.primary,
    drawerDragStartBehavior: materialScaffoldData.drawerDragStartBehavior,
    extendBody: materialScaffoldData.extendBody,
    drawerBarrierDismissible: materialScaffoldData.drawerBarrierDismissible,
    extendBodyBehindAppBar: materialScaffoldData.extendBodyBehindAppBar,
    drawerScrimColor: materialScaffoldData.drawerScrimColor,
    bottomSheetScrimBuilder:
        materialScaffoldData.bottomSheetScrimBuilder ?? const Scaffold().bottomSheetScrimBuilder,
    drawerEdgeDragWidth: materialScaffoldData.drawerEdgeDragWidth,
    drawerEnableOpenDragGesture: materialScaffoldData.drawerEnableOpenDragGesture,
    endDrawerEnableOpenDragGesture: materialScaffoldData.endDrawerEnableOpenDragGesture,
    restorationId: materialScaffoldData.restorationId,
  );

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
