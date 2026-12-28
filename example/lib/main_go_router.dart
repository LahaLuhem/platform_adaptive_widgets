import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import 'app/app_view.dart';
import 'app/router/app_router.dart';

void main() => runApp(const _ExampleGoRouterApp());

/// The go_router entry point: `PlatformApp.router`, with tabs [AppRouter] manages.
// An entry point, named after main.dart.
// ignore: prefer-match-file-name
class const _ExampleGoRouterApp() extends StatelessWidget {
  @override
  Widget build(BuildContext context) => AppView(
    appBuilder: (materialAppData, cupertinoAppData) => PlatformApp.router(
      title: 'Platform Adaptive Widgets (go_router)',
      routerConfig: AppRouter.router,
      materialAppData: materialAppData,
      cupertinoAppData: cupertinoAppData,
    ),
  );
}
