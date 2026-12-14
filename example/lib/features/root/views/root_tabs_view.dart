import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '/app/root_tab.dart';
import '/features/core/data/models/app_args.dart';

/// Managed-mode tab shell (the `main.dart` entry point): [PlatformTabScaffold] owns the selected-tab
/// state and caches each tab's `view`.
class const RootTabsView({super.key}) extends StatelessWidget {
  static const _args = AppArgs();

  @override
  Widget build(BuildContext context) => PlatformTabScaffold(
    tabDestinations: [
      for (final tab in RootTab.values)
        TabDestination(
          inactiveIcon: tab.inactiveIcon,
          activeIcon: tab.activeIcon,
          label: tab.label,
          view: tab.view(_args),
        ),
    ],
  );
}
