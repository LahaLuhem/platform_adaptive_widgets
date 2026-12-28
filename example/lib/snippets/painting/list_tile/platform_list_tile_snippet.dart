import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

class const PlatformListTileSnippet({required final VoidCallback onSettingsPressed, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      // #region platform_list_tile
      PlatformListTile(
        title: const Text('Settings'),
        leading: Icon(PlatformIcons.settings),
        onTap: onSettingsPressed,
      );
  // #endregion
}
