// Named after the widget file it mirrors, not after its first host class.
// ignore_for_file: prefer-match-file-name

import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

class const PlatformButtonSnippet({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      // #region platform_button
      PlatformButton(
        onPressed: () => Navigator.maybeOf(context)?.pop(),
        emphasis: .low,
        child: const Text('Dismiss'),
      );
  // #endregion
}

class const PlatformButtonIconSnippet({required final VoidCallback onAddPressed, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      // #region platform_button_icon
      PlatformButton.icon(
        onPressed: onAddPressed,
        emphasis: .high,
        icon: Icon(PlatformIcons.add),
        label: const Text('Add'),
      );
  // #endregion
}

class const PlatformButtonIconOnlySnippet({required final VoidCallback onSharePressed, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      // #region platform_button_icon_only
      PlatformButton.iconOnly(
        onPressed: onSharePressed,
        emphasis: .low,
        icon: Icon(PlatformIcons.share),
        label: 'Share',
      );
  // #endregion
}

class const PlatformButtonBusySnippet({
  required final bool isPrinting,
  required final VoidCallback onPrintPressed,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      // #region platform_button_busy
      PlatformButton.icon(
        isBusy: isPrinting,
        onPressed: onPrintPressed,
        emphasis: .medium,
        icon: Icon(PlatformIcons.printFill),
        label: const Text('Print'),
      );
  // #endregion
}
