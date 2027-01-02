import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import 'app/app.dart';
import 'app/app_view.dart';
import 'features/root/views/root_tabs_view.dart';

void main() => runApp(const _ExampleApp());

/// The plain entry point: `PlatformApp`, with tabs the scaffold manages by itself.
class const _ExampleApp() extends StatelessWidget {
  @override
  Widget build(BuildContext context) => AppView(
    appBuilder: (materialAppData, cupertinoAppData) => PlatformApp(
      title: 'Platform Adaptive Widgets',
      materialAppData: materialAppData,
      cupertinoAppData: cupertinoAppData,
      localizationsDelegates: App.localizationsDelegates,
      home: const RootTabsView(),
    ),
  );
}
