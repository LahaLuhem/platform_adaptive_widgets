import 'dart:math' show min;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoTabBar, CupertinoTabController, CupertinoTabScaffold, CupertinoTabView;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show NavigationBar, NavigationDestination, Scaffold;

import '/src/foundation/platform_widget_base.dart';
import '/src/layout/scaffold/platform_scaffold_data.dart';
import '/src/layout/tab_scaffold/platform_tab_scaffold_data.dart';
import '/src/utils/design_language.dart';
import '/src/utils/internal/less_motion.dart';

/// `Scaffold` and `NavigationBar` on Material, `CupertinoTabScaffold` and `CupertinoTabBar`
/// on Cupertino.
///
/// The body you give it says who switches tabs. Pass exactly 1 of these:
///
/// - **A `view` on every [TabDestination]:** the scaffold switches. On Cupertino each tab also gets
///   its own navigator.
/// - **[tabBody]:** the app switches, and the body keeps the tabs.
/// - **[tabBodyBuilder]:** the app switches, and the scaffold keeps the tabs.
///
/// When the app switches, a tap only asks. Nothing moves until [selectedIndex] does, so the app can
/// ask for a login first.
///
/// A 2nd tap on the open tab scrolls its page to the top. On Cupertino it closes pushed pages instead, if
/// there are any.
///
/// A tab can't be off. The HIG wants it open, with the page saying why it's empty
/// ([HIG tab bars](https://developer.apple.com/design/human-interface-guidelines/tab-bars#Best-practices)).
///
/// Each tab brings its own app bar, like a `PlatformScaffold`'s. Material also takes a single bar above
/// all the tabs, through [MaterialTabScaffoldData.appBar].
///
/// Known Flutter gap: on Cupertino, coming back to a tab with a focused field opens the keyboard again
/// ([flutter/flutter#199509](https://github.com/flutter/flutter/issues/199509)).
///
/// Guidelines: [M3 navigation bar](https://m3.material.io/components/navigation-bar/guidelines),
/// [HIG tab bars](https://developer.apple.com/design/human-interface-guidelines/tab-bars).
///
/// Example, with go_router:
/// {@example /example/lib/snippets/layout/tab_scaffold/platform_tab_scaffold_snippet.dart#platform_tab_scaffold}
class const PlatformTabScaffold({
  /// 2 or more, since Material's bar refuses fewer.
  required final List<TabDestination> tabDestinations,

  /// The open tab, or the one to start on when the scaffold switches. Changing it opens that tab
  /// either way, so keep it in step with [onTabDestinationTap].
  final int selectedIndex = 0,

  /// Forwards to [NavigationBar.onDestinationSelected] on Material and [CupertinoTabBar.onTap] on Cupertino,
  /// the open tab included. A [tabBody] or [tabBodyBuilder] needs one.
  ///
  /// To focus a field in the tab it opens, wait a frame. A hidden tab can't take the focus yet.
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
          const Scaffold().bottomSheetScrimBuilder,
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
          IndexedStack(
            index: selectedIndex,
            sizing: .expand,
            children: [
              for (final (index, tabDestination) in tabDestinations.indexed)
                _MaterialTab(
                  isOpen: index == selectedIndex,
                  builder: (context) =>
                      tabBodyBuilder?.call(context, index) ?? tabDestination.view!,
                ),
            ],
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

  // Per build rather than in a constructor assert, so callers keep their `const`.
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
          ].where((isPassedIn) => isPassedIn).length ==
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
    widget.platformTabScaffold._debugAssertUsage();

    return ListenableBuilder(
      listenable: _restorableIndex,
      builder: (_, _) => widget.builder(_selectedIndex, _onTabDestinationTap),
    );
  }

  int get _selectedIndex {
    final platformTabScaffold = widget.platformTabScaffold;

    return platformTabScaffold._isSwitchedByApp
        ? platformTabScaffold.selectedIndex
        // The open tab may be gone. Then it's the last one, as in cupertino_ui.
        : min(_restorableIndex.value, platformTabScaffold.tabDestinations.length - 1);
  }

  void _onTabDestinationTap(int index) {
    final platformTabScaffold = widget.platformTabScaffold;
    final isOpenTab = index == _selectedIndex;

    if (!platformTabScaffold._isSwitchedByApp) _restorableIndex.value = index;
    platformTabScaffold.onTabDestinationTap?.call(index);

    // After the app's turn, or go_router's goBranch puts the old address back.
    if (isOpenTab) _OpenPage.find(context).onTabTap();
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
    final tabBody = widget.platformTabScaffold.tabBody;

    return CupertinoTabScaffold(
      key: widget.platformTabScaffold.widgetKey,
      controller: _controller,
      backgroundColor: widget.platformTabScaffold.backgroundColor,
      resizeToAvoidBottomInset: widget.platformTabScaffold.resizeToAvoidBottomInset,
      tabBar: CupertinoTabBar(
        currentIndex: widget.selectedIndex,
        onTap: _onTap,
        items: [
          for (final tabDestination in widget.platformTabScaffold.tabDestinations)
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
          return index != widget.selectedIndex
              ? const SizedBox.shrink()
              : KeyedSubtree(key: _tabBodyKey, child: tabBody);
        }

        final tabBodyBuilder = widget.platformTabScaffold.tabBodyBuilder;
        if (tabBodyBuilder != null) {
          return _TabPage(builder: (context) => tabBodyBuilder(context, index));
        }

        return CupertinoTabView(
          // Reads the widget late, since the navigator keeps its 1st builder.
          builder: (_) => widget.platformTabScaffold.tabDestinations[index].view!,
        );
      },
    );
  }

  void _onTap(int index) {
    // cupertino_ui has moved already, before anyone could say no.
    _controller.index = widget.selectedIndex;
    widget.onTabDestinationTap(index);
  }
}

/// Builds on its 1st visit and stays, so it keeps its scroll position and what was typed.
class const _MaterialTab({required final bool isOpen, required final WidgetBuilder builder})
    extends StatefulWidget {
  @override
  State<_MaterialTab> createState() => _MaterialTabState();
}

class _MaterialTabState() extends State<_MaterialTab> {
  late var _wasOpened = widget.isOpen;

  @override
  void didUpdateWidget(_MaterialTab oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isOpen) _wasOpened = true;
  }

  // IndexedStack hides a tab, but leaves its animations and heroes on.
  @override
  Widget build(BuildContext context) => HeroMode(
    enabled: widget.isOpen,
    child: TickerMode(
      enabled: widget.isOpen,
      child: !_wasOpened ? const SizedBox.shrink() : _TabPage(builder: widget.builder),
    ),
  );
}

/// Gives a tab without a route a scroll controller of its own, as a route would. Tabs share one otherwise.
class const _TabPage({required final WidgetBuilder builder}) extends StatefulWidget {
  @override
  State<_TabPage> createState() => _TabPageState();
}

class _TabPageState() extends State<_TabPage> {
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PrimaryScrollController(
    controller: _scrollController,
    child: Builder(builder: widget.builder),
  );
}

/// The page on screen in the open tab.
class const _OpenPage({
  /// What it scrolls with, if it scrolls.
  required final ScrollController? scrollController,

  /// The tab's navigator, unless this is its 1st page.
  required final NavigatorState? navigatorToGoBackIn,
}) {
  /// The time cupertino_ui gives a tap on the status bar.
  static const _kScrollToTopDuration = Duration(milliseconds: 500);

  /// Has to look for it, since go_router's shell brings navigators of its own.
  factory find(BuildContext context) {
    ScrollController? scrollController;
    NavigatorState? navigatorState;

    void visit(Element element) {
      final widget = element.widget;
      // Hidden tabs and covered pages have their animations off.
      if (scrollController != null || widget is TickerMode && !widget.enabled) return;

      final foundScrollController = switch (widget) {
        PrimaryScrollController(:final controller?) when controller.hasClients => controller,
        // A list that brought its own. A picker's wheel is neither, so it keeps its value.
        ScrollView(scrollDirection: .vertical, :final controller) => controller,
        SingleChildScrollView(scrollDirection: .vertical, :final controller) => controller,
        _ => null,
      };
      // An IndexedStack only marks what it hides.
      if (foundScrollController != null && Visibility.of(element)) {
        scrollController = foundScrollController;

        return;
      }
      if (element case StatefulElement(:final NavigatorState state) when Visibility.of(element)) {
        navigatorState ??= state;
      }
      element.visitChildElements(visit);
    }

    context.visitChildElements(visit);

    return _OpenPage(
      scrollController: scrollController,
      navigatorToGoBackIn: navigatorState?.canPop() ?? false ? navigatorState : null,
    );
  }

  /// The platforms differ on a pushed page. See `APPENDIX.md#tap-on-the-open-tab`.
  void onTabTap() {
    switch (designLanguage) {
      case .material:
        _scrollToTop();
      case .cupertino:
        navigatorToGoBackIn == null ? _scrollToTop() : _goBack();
    }
  }

  void _scrollToTop() => asksForLessMotion
      ? scrollController?.jumpTo(0)
      : scrollController
            ?.animateTo(0, duration: _kScrollToTopDuration, curve: Curves.linearToEaseOut)
            .ignore();

  void _goBack() {
    Route<Object?>? lastRoute;
    navigatorToGoBackIn?.popUntil((route) {
      // A page that won't close stays, along with what was typed in it. The same one twice is go_router's
      // onExit, which answers later. Asking on would hang the app.
      final isStaying = route.popDisposition == .doNotPop || route == lastRoute;
      lastRoute = route;

      return route.isFirst || isStaying;
    });
  }
}
