import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '/app/root_tab.dart';
import '/features/core/data/models/app_args.dart';

/// The `main.dart` tab shell, where [PlatformTabScaffold] switches the tabs and keeps them.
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
