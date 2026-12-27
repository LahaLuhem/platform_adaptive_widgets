import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '/app/root_tab.dart';

/// The `main_go_router.dart` tab shell, where go_router switches the tabs and keeps them.
class const RootTabsRouterView({
  /// go_router's shell, which shows the open tab.
  required final StatefulNavigationShell navigationShell,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PlatformTabScaffold(
    selectedIndex: navigationShell.currentIndex,
    onTabDestinationTap: navigationShell.goBranch,
    tabBody: navigationShell,
    tabDestinations: [
      for (final tab in RootTab.values)
        TabDestination(
          inactiveIcon: tab.inactiveIcon,
          activeIcon: tab.activeIcon,
          label: tab.label,
        ),
    ],
  );
}
