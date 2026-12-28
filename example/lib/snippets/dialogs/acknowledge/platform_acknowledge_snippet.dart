import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

class const PlatformAcknowledgeSnippet({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PlatformButton(
    onPressed: () => _notifyPressed(context),
    emphasis: .medium,
    child: const Text('Notify'),
  );

  Future<void> _notifyPressed(BuildContext context) async {
    // #region platform_acknowledge
    await showPlatformAcknowledge(
      context: context,
      title: 'Upload failed',
      message: 'Check your connection and try again.',
    );
    // #endregion
  }
}
