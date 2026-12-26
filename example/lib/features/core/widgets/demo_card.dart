import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

/// A labelled frame around one demo. Outlined rather than filled, so it fits both platforms and can't
/// hide a Material child's own background and ink.
class const DemoCard({
  required final String title,
  required final Widget child,

  /// Under the title.
  required final String description,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final primaryColor = PlatformTheme.of(context).primaryColor;

    return Container(
      padding: const .all(16),
      decoration: BoxDecoration(
        border: Border.all(color: primaryColor.withValues(alpha: 0.25)),
        // 12: conventional card corner radius (between the 8 and 16 steps).
        borderRadius: const .all(.circular(12)),
      ),
      child: Column(
        crossAxisAlignment: .start,
        spacing: 8,
        children: [
          Text(title, style: const TextStyle(fontSize: 16, fontWeight: .w600)),
          Text(description),
          child,
        ],
      ),
    );
  }
}
