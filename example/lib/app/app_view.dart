import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';
import 'package:pmvvm/pmvvm.dart';

import '/features/core/data/constants/const_theme.dart';
import 'app_view_model.dart';

/// What both entry points share: the theme, and an [AppViewModel] above the app for the About tab.
class const AppView({
  /// The entry point's own app, built again on every theme or platform change.
  required final Widget Function(MaterialAppData, CupertinoAppData) appBuilder,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MVVM.builder(
    viewModel: AppViewModel(),
    viewBuilder: (_, viewModel) => ValueListenableBuilder(
      valueListenable: viewModel.themeModeListenable,
      builder: (_, themeMode, _) => appBuilder(
        MaterialAppData(
          theme: ConstTheme.materialLightThemeData,
          darkTheme: ConstTheme.materialDarkThemeData,
          themeMode: themeMode,
        ),
        CupertinoAppData(
          theme: ConstTheme.cupertinoThemeData(switch (themeMode) {
            .system => null,
            .light => .light,
            .dark => .dark,
          }),
        ),
      ),
    ),
  );
}
