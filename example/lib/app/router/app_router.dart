import 'package:go_router/go_router.dart';

import '/app/root_tab.dart';
import '/features/core/data/models/app_args.dart';
import '/features/error/views/error_view.dart';
import '/features/root/views/root_tabs_router_view.dart';

/// One [StatefulShellRoute] branch per [RootTab], wrapped in [RootTabsRouterView], with anything
/// unmatched falling through to [ErrorView].
final class AppRouter() {
  static const _args = AppArgs(isUsingGoRouter: true);

  static final router = GoRouter(
    initialLocation: RootTab.catalog.path,
    errorBuilder: (_, state) => ErrorView(error: state.error),
    routes: [
      StatefulShellRoute(
        builder: (_, _, navigationShell) => navigationShell,
        navigatorContainerBuilder: (_, navigationShell, children) =>
            RootTabsRouterView(navigationShell: navigationShell, children: children),
        branches: [
          for (final tab in RootTab.values)
            StatefulShellBranch(
              routes: [GoRoute(name: tab.name, path: tab.path, builder: (_, _) => tab.view(_args))],
            ),
        ],
      ),
    ],
  );
}
