// Named after the widget file it mirrors, not after its first host class.
// ignore_for_file: prefer-match-file-name

import 'package:flutter/foundation.dart' show AsyncCallback;
import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

class const PlatformBottomActionsSnippet({
  required final List<Widget> plans,
  required final AsyncCallback onContinuePressed,
  required final VoidCallback onNotNowPressed,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) =>
      // #region platform_bottom_actions
      PlatformBottomActions(
        primaryAction: .debounced(label: 'Continue', onPressed: onContinuePressed),
        secondaryAction: PlatformBottomAction(label: 'Not Now', onPressed: onNotNowPressed),
        child: ListView(children: plans),
      );
  // #endregion
}
