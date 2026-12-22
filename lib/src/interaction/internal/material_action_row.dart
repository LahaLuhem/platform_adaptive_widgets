import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ListTile, Theme;

import '/src/dialogs/platform_action_kind.dart';
import '/src/interaction/internal/material_destructive_tier.dart';

/// One action as M3's list item, red for a delete or discard.
@internal
final class const MaterialActionRow({
  required final String label,
  required final PlatformActionKind actionKind,
  required final VoidCallback onTap,
  final Widget? leading,
  final bool isEnabled = true,
  super.key,
}) extends StatelessWidget {
  /// Creates a row for one action.
  this;

  @override
  Widget build(BuildContext context) {
    final destructiveColor = actionKind == .normal
        ? null
        : MaterialDestructiveTier.plain.foregroundOf(Theme.of(context).colorScheme);

    return ListTile(
      leading: leading,
      title: Text(label),
      iconColor: destructiveColor,
      textColor: destructiveColor,
      enabled: isEnabled,
      // Set while disabled too, or TalkBack hears no button.
      onTap: onTap,
    );
  }
}
