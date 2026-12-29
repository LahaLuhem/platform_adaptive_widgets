/// @docImport '/src/interaction/platform_label_position.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Theme;

/// A label above [field], as [PlatformLabelPosition.outside] puts it on Material. APPENDIX.md#outside-label
/// has its sources.
@internal
final class const MaterialOutsideLabel({
  /// Names [field].
  required final String label,

  /// Whether [field] is enabled, which the label fades with.
  required final bool isEnabled,

  /// The field below the label.
  required final Widget field,
  super.key,
}) extends StatelessWidget {
  /// M3's figure: 4dp in from the box's edge, 8dp under the label's line box.
  static const _kInset = EdgeInsetsDirectional.only(start: 4, end: 4, bottom: 8);

  /// M3's opacity for disabled content.
  static const _kDisabledOpacity = 0.38;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurface;

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        // The field carries it as its own name, so a screen reader hears it once.
        ExcludeSemantics(
          child: Padding(
            padding: _kInset,
            child: Text(
              label,
              // A separate label in M3's figure, steady through focus. Disabled fades it with the field.
              style: theme.textTheme.bodySmall?.copyWith(
                color: isEnabled ? color : color.withValues(alpha: _kDisabledOpacity),
              ),
            ),
          ),
        ),
        Semantics(label: label, child: field),
      ],
    );
  }
}
