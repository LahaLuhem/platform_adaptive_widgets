import 'dart:math' show min;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoTabBar, CupertinoTabController, CupertinoTabScaffold, CupertinoTabView;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show NavigationBar, NavigationDestination, Scaffold;

import '/src/foundation/platform_widget_base.dart';
import '/src/layout/scaffold/platform_scaffold_data.dart';
import '/src/layout/tab_scaffold/platform_tab_scaffold_data.dart';

/// `Scaffold` and `NavigationBar` on Material, `CupertinoTabScaffold` and `CupertinoTabBar`
/// on Cupertino.
///
/// The body you give it says who switches tabs. Pass exactly 1 of these:
///
/// - **A `view` on every [TabDestination]:** the scaffold switches. On Cupertino each tab also gets
///   its own navigator, and a 2nd tap on the open tab goes back to its first page.
/// - **[tabBody]:** the app switches, and the body keeps the tabs.
/// - **[tabBodyBuilder]:** the app switches, and the scaffold keeps the tabs.
///
/// When the app switches, a tap only asks. Nothing moves until [selectedIndex] does, so the app can
/// ask for a login first.
///
/// A tab can't be off. The HIG wants it open, with the page saying why it's empty
/// ([HIG tab bars](https://developer.apple.com/design/human-interface-guidelines/tab-bars#Best-practices)).
///
/// Each tab brings its own app bar, like a `PlatformScaffold`'s. Material also takes a single bar above
/// all the tabs, through [MaterialTabScaffoldData.appBar].
///
/// Known Flutter gap: on Cupertino, a 2nd tap on the open tab doesn't scroll it to the top
/// ([flutter/flutter#62327](https://github.com/flutter/flutter/issues/62327)).
///
/// Guidelines: [M3 navigation bar](https://m3.material.io/components/navigation-bar/guidelines),
/// [HIG tab bars](https://developer.apple.com/design/human-interface-guidelines/tab-bars).
///
/// Example, with go_router:
/// {@example /example/lib/snippets/layout/tab_scaffold/platform_tab_scaffold.dart#platform_tab_scaffold}
class const PlatformTabScaffold({
  /// 2 or more, since Material's bar refuses fewer.
  required final List<TabDestination> tabDestinations,

  /// The open tab, or the one to start on when the scaffold switches. Changing it opens that tab
  /// either way, so keep it in step with [onTabDestinationTap].
  final int selectedIndex = 0,

  /// Forwards to [NavigationBar.onDestinationSelected] on Material and [CupertinoTabBar.onTap] on Cupertino,
  /// the open tab included. A [tabBody] or [tabBodyBuilder] needs one.
  final ValueChanged<int>? onTabDestinationTap,

  /// Builds a tab on its first visit. 1 widget for every tab goes in [tabBody] instead.
  final IndexedWidgetBuilder? tabBodyBuilder,

  /// 1 widget for every tab, which keeps them alive itself, like go_router's `.indexedStack` shell.
  final Widget? tabBody,

  /// Forwards to [Scaffold.backgroundColor] on Material and [CupertinoTabScaffold.backgroundColor] on
  /// Cupertino.
  final Color? backgroundColor,

  /// Shrinks the body when the keyboard comes up, rather than letting it hide the bottom.
  final bool resizeToAvoidBottomInset = kDefaultResizeToAvoidBottomInset,

  /// Brings the open tab back after the system closed the app, when the scaffold switches. Also forwards
  /// to [Scaffold.restorationId] on Material.
  final String? restorationId,

  /// Material-branch overrides, plus the knobs Cupertino has no answer for.
  final MaterialTabScaffoldData materialTabScaffoldData = const MaterialTabScaffoldData(),
  super.widgetKey,
  super.key,
}) extends PlatformWidgetKeyedBase {
  /// Creates a platform-adaptive tab scaffold.
  this;

  bool get _isSwitchedByApp => tabBody != null || tabBodyBuilder != null;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) => _SelectedTabBuilder(
    platformTabScaffold: this,
    builder: (selectedIndex, onTabDestinationTap) => Scaffold(
      key: widgetKey,
      // Material only. See MaterialTabScaffoldData.appBar for why Cupertino has none.
      appBar: materialTabScaffoldData.appBar,
      backgroundColor: materialTabScaffoldData.backgroundColor ?? backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      floatingActionButton: materialTabScaffoldData.floatingActionButton,
      floatingActionButtonLocation: materialTabScaffoldData.floatingActionButtonLocation,
      floatingActionButtonAnimator: materialTabScaffoldData.floatingActionButtonAnimator,
      persistentFooterButtons: materialTabScaffoldData.persistentFooterButtons,
      persistentFooterAlignment: materialTabScaffoldData.persistentFooterAlignment,
      persistentFooterDecoration: materialTabScaffoldData.persistentFooterDecoration,
      drawer: materialTabScaffoldData.drawer,
      onDrawerChanged: materialTabScaffoldData.onDrawerChanged,
      endDrawer: materialTabScaffoldData.endDrawer,
      onEndDrawerChanged: materialTabScaffoldData.onEndDrawerChanged,
      bottomSheet: materialTabScaffoldData.bottomSheet,
      primary: materialTabScaffoldData.primary,
      drawerDragStartBehavior: materialTabScaffoldData.drawerDragStartBehavior,
      extendBody: materialTabScaffoldData.extendBody,
      drawerBarrierDismissible: materialTabScaffoldData.drawerBarrierDismissible,
      extendBodyBehindAppBar: materialTabScaffoldData.extendBodyBehindAppBar,
      drawerScrimColor: materialTabScaffoldData.drawerScrimColor,
      bottomSheetScrimBuilder:
          materialTabScaffoldData.bottomSheetScrimBuilder ??
          MaterialScaffoldData.kDefaultBottomSheetScrimBuilder,
      drawerEdgeDragWidth: materialTabScaffoldData.drawerEdgeDragWidth,
      drawerEnableOpenDragGesture: materialTabScaffoldData.drawerEnableOpenDragGesture,
      endDrawerEnableOpenDragGesture: materialTabScaffoldData.endDrawerEnableOpenDragGesture,
      restorationId: materialTabScaffoldData.restorationId ?? restorationId,
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: onTabDestinationTap,
        destinations: [
          for (final tabDestination in tabDestinations)
            NavigationDestination(
              key: tabDestination.key,
              icon: tabDestination.inactiveIcon,
              selectedIcon: tabDestination.activeIcon,
              label: tabDestination.label,
              tooltip: tabDestination.tooltip,
            ),
        ],
      ),
      body:
          tabBody ??
          _TabSwitchingView(
            currentTabIndex: selectedIndex,
            tabCount: tabDestinations.length,
            tabBuilder: tabBodyBuilder ?? (_, index) => tabDestinations[index].view!,
          ),
    ),
  );

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) => _SelectedTabBuilder(
    platformTabScaffold: this,
    builder: (selectedIndex, onTabDestinationTap) => _CupertinoTabScaffold(
      platformTabScaffold: this,
      selectedIndex: selectedIndex,
      onTabDestinationTap: onTabDestinationTap,
    ),
  );

  /// Per build rather than in a constructor assert, because neither the length check nor the `.every`
  /// closure is const-evaluable and moving them up would cost every caller their `const`.
  void _debugAssertUsage() {
    assert(
      tabDestinations.length >= 2,
      'Needs at least 2 tab destinations. The Material NavigationBar requires it, so a single tab '
      'would render on iOS and crash on Android.',
    );
    assert(
      [
            tabDestinations.every((destination) => destination.view != null),
            tabBody != null,
            tabBodyBuilder != null,
          ].where((isGiven) => isGiven).length ==
          1,
      'Pass a view on every tab destination, a tabBody or a tabBodyBuilder, and only 1 of them.',
    );
    assert(
      !_isSwitchedByApp || onTabDestinationTap != null,
      'Pass an onTabDestinationTap too. With a tabBody or tabBodyBuilder, only the app can switch '
      'tabs.',
    );
    assert(
      selectedIndex < tabDestinations.length,
      'selectedIndex is $selectedIndex, but there are only ${tabDestinations.length} tabs.',
    );
  }
}

/// Holds the open tab for both looks. A tap opens its tab, unless the app switches them.
class const _SelectedTabBuilder({
  required final PlatformTabScaffold platformTabScaffold,
  required final Widget Function(int selectedIndex, ValueChanged<int> onTabDestinationTap) builder,
}) extends StatefulWidget {
  @override
  State<_SelectedTabBuilder> createState() => _SelectedTabBuilderState();
}

class _SelectedTabBuilderState() extends State<_SelectedTabBuilder> with RestorationMixin {
  /// Unread while the app switches tabs.
  late final _restorableIndex = RestorableInt(widget.platformTabScaffold.selectedIndex);

  // Not the plain one, which Material's Scaffold saves its drawers under.
  @override
  String? get restorationId {
    final restorationId = widget.platformTabScaffold.restorationId;

    return restorationId == null ? null : '$restorationId.selected_tab';
  }

  @override
  void restoreState(RestorationBucket? oldBucket, bool initialRestore) =>
      registerForRestoration(_restorableIndex, 'index');

  @override
  void didUpdateWidget(_SelectedTabBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);

    final selectedIndex = widget.platformTabScaffold.selectedIndex;
    if (selectedIndex != oldWidget.platformTabScaffold.selectedIndex) {
      _restorableIndex.value = selectedIndex;
    }
  }

  @override
  void dispose() {
    _restorableIndex.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final platformTabScaffold = widget.platformTabScaffold.._debugAssertUsage();

    return ListenableBuilder(
      listenable: _restorableIndex,
      builder: (_, _) => widget.builder(
        platformTabScaffold._isSwitchedByApp
            ? platformTabScaffold.selectedIndex
            // The open tab may be gone. Then it's the last one, as in cupertino_ui.
            : min(_restorableIndex.value, platformTabScaffold.tabDestinations.length - 1),
        _onTabDestinationTap,
      ),
    );
  }

  void _onTabDestinationTap(int index) {
    final platformTabScaffold = widget.platformTabScaffold;

    if (!platformTabScaffold._isSwitchedByApp) _restorableIndex.value = index;
    platformTabScaffold.onTabDestinationTap?.call(index);
  }
}

/// Keeps the [CupertinoTabController] on [selectedIndex].
class const _CupertinoTabScaffold({
  required final PlatformTabScaffold platformTabScaffold,
  required final int selectedIndex,
  required final ValueChanged<int> onTabDestinationTap,
}) extends StatefulWidget {
  @override
  State<_CupertinoTabScaffold> createState() => _CupertinoTabScaffoldState();
}

class _CupertinoTabScaffoldState() extends State<_CupertinoTabScaffold> {
  late final _controller = CupertinoTabController(initialIndex: widget.selectedIndex);
  final _tabBodyKey = GlobalKey();
  final _navigatorKeys = <int, GlobalKey<NavigatorState>>{};

  @override
  void didUpdateWidget(_CupertinoTabScaffold oldWidget) {
    super.didUpdateWidget(oldWidget);

    _controller.index = widget.selectedIndex;
  }

  @override
  void dispose() {
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final PlatformTabScaffold(
      :tabDestinations,
      :tabBody,
      :tabBodyBuilder,
      :backgroundColor,
      :resizeToAvoidBottomInset,
      :widgetKey,
    ) = widget.platformTabScaffold;

    return CupertinoTabScaffold(
      key: widgetKey,
      controller: _controller,
      backgroundColor: backgroundColor,
      resizeToAvoidBottomInset: resizeToAvoidBottomInset,
      tabBar: CupertinoTabBar(
        currentIndex: widget.selectedIndex,
        onTap: _onTap,
        items: [
          for (final tabDestination in tabDestinations)
            BottomNavigationBarItem(
              icon: tabDestination.inactiveIcon,
              activeIcon: tabDestination.activeIcon,
              label: tabDestination.label,
              tooltip: tabDestination.tooltip,
            ),
        ],
      ),
      tabBuilder: (context, index) {
        if (tabBody != null) {
          // Moves along to the open tab, since cupertino_ui builds a body for each.
          return index == widget.selectedIndex
              ? KeyedSubtree(key: _tabBodyKey, child: tabBody)
              : const SizedBox.shrink();
        }

        return tabBodyBuilder?.call(context, index) ??
            CupertinoTabView(
              navigatorKey: _navigatorKeys.putIfAbsent(index, GlobalKey.new),
              // Reads the widget late, since the navigator keeps its 1st builder.
              builder: (_) => widget.platformTabScaffold.tabDestinations[index].view!,
            );
      },
    );
  }

  void _onTap(int index) {
    // cupertino_ui has moved already, before anyone could say no.
    _controller.index = widget.selectedIndex;

    if (index == widget.selectedIndex) {
      // As on iOS, until cupertino_ui does: https://github.com/flutter/flutter/issues/62325
      _navigatorKeys[index]?.currentState?.popUntil(
        // A page that won't close stays, along with what was typed in it.
        (route) => route.isFirst || route.popDisposition == .doNotPop,
      );
    }
    widget.onTabDestinationTap(index);
  }
}

/// Ripped from Cupertino's `_TabSwitchingView`.
///
/// A widget laying out multiple tabs with only one active tab being built at a time and on stage. Off
/// stage tabs' animations are stopped.
class const _TabSwitchingView({
  required final int currentTabIndex,
  required final int tabCount,
  required final IndexedWidgetBuilder tabBuilder,
}) extends StatefulWidget {
  this : assert(tabCount > 0, 'Tab count must be greater than 0');

  @override
  _TabSwitchingViewState createState() => _TabSwitchingViewState();
}

class _TabSwitchingViewState() extends State<_TabSwitchingView> {
  final shouldBuildTab = <bool>[];
  final tabFocusNodes = <FocusScopeNode>[];

  // When focus nodes are no longer needed, we need to dispose of them, but we
  // can't be sure that nothing else is listening to them until this widget is
  // disposed of, so when they are no longer needed, we move them to this list,
  // and dispose of them when we dispose of this widget.
  final discardedNodes = <FocusScopeNode>[];

  @override
  void initState() {
    super.initState();

    shouldBuildTab.addAll(List<bool>.filled(widget.tabCount, false));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    _focusActiveTab();
  }

  @override
  void didUpdateWidget(_TabSwitchingView oldWidget) {
    super.didUpdateWidget(oldWidget);

    // Only partially invalidate the tabs cache to avoid breaking the current
    // behavior. We assume that the only possible change is either:
    // - new tabs are appended to the tab list, or
    // - some trailing tabs are removed.
    // If the above assumption is not true, some tabs may lose their state.
    final lengthDiff = widget.tabCount - shouldBuildTab.length;
    if (lengthDiff > 0) {
      shouldBuildTab.addAll(List<bool>.filled(lengthDiff, false));
    } else if (lengthDiff < 0) {
      shouldBuildTab.removeRange(widget.tabCount, shouldBuildTab.length);
    }
    _focusActiveTab();
  }

  // Will focus the active tab if the FocusScope above it has focus already.
  // If not, then it will just mark it as the preferred focus for that scope.
  void _focusActiveTab() {
    if (tabFocusNodes.length != widget.tabCount) {
      if (tabFocusNodes.length > widget.tabCount) {
        discardedNodes.addAll(tabFocusNodes.sublist(widget.tabCount));
        tabFocusNodes.removeRange(widget.tabCount, tabFocusNodes.length);
      } else {
        tabFocusNodes.addAll(
          List<FocusScopeNode>.generate(
            widget.tabCount - tabFocusNodes.length,
            (index) => FocusScopeNode(debugLabel: '$Scaffold Tab ${index + tabFocusNodes.length}'),
          ),
        );
      }
    }
    FocusScope.of(context).setFirstFocus(tabFocusNodes[widget.currentTabIndex]);
  }

  @override
  void dispose() {
    for (final focusScopeNode in tabFocusNodes) {
      focusScopeNode.dispose();
    }
    for (final focusScopeNode in discardedNodes) {
      focusScopeNode.dispose();
    }

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Stack(
    fit: StackFit.expand,
    children: List<Widget>.generate(widget.tabCount, (index) {
      final active = index == widget.currentTabIndex;
      shouldBuildTab[index] = active || shouldBuildTab[index];

      return HeroMode(
        enabled: active,
        child: Offstage(
          offstage: !active,
          child: TickerMode(
            enabled: active,
            child: FocusScope(
              node: tabFocusNodes[index],
              child: !shouldBuildTab[index]
                  ? const SizedBox.shrink()
                  : widget.tabBuilder(context, index),
            ),
          ),
        ),
      );
    }),
  );
}
