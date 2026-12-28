import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

class const PlatformTabScaffoldSnippet({
  required final StatefulNavigationShell navigationShell,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      // #region platform_tab_scaffold
      PlatformTabScaffold(
        // What a StatefulShellRoute.indexedStack hands its builder.
        tabBody: navigationShell,
        selectedIndex: navigationShell.currentIndex,
        onTabDestinationTap: navigationShell.goBranch,
        tabDestinations: [
          TabDestination(inactiveIcon: Icon(PlatformIcons.home), label: 'Home'),
          TabDestination(inactiveIcon: Icon(PlatformIcons.search), label: 'Search'),
        ],
      );
  // #endregion
}
