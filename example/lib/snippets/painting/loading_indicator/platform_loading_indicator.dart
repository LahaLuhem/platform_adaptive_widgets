// Named after the widget file it mirrors, not after its first host class.
// ignore_for_file: prefer-match-file-name

import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

class const PlatformLoadingIndicatorSnippet({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      // #region platform_loading_indicator
      const Center(child: PlatformLoadingIndicator(semanticsLabel: 'Loading inbox'));
  // #endregion
}

class const PlatformLoadingIndicatorBesideTextSnippet({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      // #region platform_loading_indicator_beside_text
      const Row(
        mainAxisAlignment: .center,
        spacing: 8,
        children: [
          // No label, since the text says it.
          PlatformLoadingIndicator(indicatorSize: .small, semanticsLabel: null),
          Text('Loading more'),
        ],
      );
  // #endregion
}

class const PlatformLoadingIndicatorOverContentSnippet({
  required final Widget photoWidget,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      // #region platform_loading_indicator_over_content
      Stack(
        alignment: .center,
        children: [
          photoWidget,
          const PlatformLoadingIndicator(semanticsLabel: 'Loading photo', isOverContent: true),
        ],
      );
  // #endregion
}
