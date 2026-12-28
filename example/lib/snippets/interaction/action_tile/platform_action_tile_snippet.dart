import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

class const PlatformActionTileSnippet({
  required final VoidCallback onDeleteContactPressed,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      // #region platform_action_tile
      PlatformFormSection(
        children: [
          PlatformActionTile.delete(
            label: 'Delete Contact',
            confirmMessage: 'Delete this contact?',
            onPressed: onDeleteContactPressed,
          ),
        ],
      );
  // #endregion
}
