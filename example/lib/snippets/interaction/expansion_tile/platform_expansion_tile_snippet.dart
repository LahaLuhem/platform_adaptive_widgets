import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

class const PlatformExpansionTileSnippet({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      // #region platform_expansion_tile
      const PlatformExpansionTile(title: Text('Settings'), child: Text('Settings content'));
  // #endregion
}
