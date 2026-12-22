// Named after the widget file it mirrors, not after its first host class.
// ignore_for_file: prefer-match-file-name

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
