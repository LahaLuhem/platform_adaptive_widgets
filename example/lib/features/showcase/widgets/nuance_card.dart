import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '/features/core/widgets/demo_card.dart';

/// One entry in the Under-the-hood tour.
class const NuanceCard({
  required final String title,

  /// What a naive wrapper gets wrong, and what this one does instead.
  required final String body,

  /// Rendered in a monospace block.
  final String? code,
  final Widget? demo,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => DemoCard(
    title: title,
    description: body,
    child: Column(
      crossAxisAlignment: .start,
      spacing: 8,
      children: [
        if (code != null) _CodeBlock(code: code!),
        ?demo,
      ],
    ),
  );
}

/// The tinted monospace block inside a [NuanceCard].
class const _CodeBlock({required final String code}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    // 12: code-block inset (between the 8 and 16 steps).
    padding: const .all(12),
    decoration: BoxDecoration(
      color: PlatformTheme.of(context).primaryColor.withValues(alpha: 0.1),
      borderRadius: const .all(.circular(8)),
    ),
    child: Text(code, style: const TextStyle(fontFamily: 'monospace', fontSize: 13)),
  );
}
