import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

class const PlatformScaffoldSnippet({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      // #region platform_scaffold
      const PlatformScaffold(
        appBarData: PlatformAppBar(title: Text('My App')),
        body: Center(child: Text('Hello World')),
      );
  // #endregion
}
