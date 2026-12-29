/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
///
/// @docImport '/src/interaction/platform_label_position.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A label in a [CupertinoFormRow]'s prefix, as [PlatformLabelPosition.outside] puts it on Cupertino.
/// APPENDIX.md#outside-label has its sources.
@internal
final class const CupertinoOutsideLabel({
  /// Names the row's field.
  required final String label,

  /// Whether the row sits in a section, where the field's own inset leaves the gap.
  required final bool isInSection,
  super.key,
}) extends StatelessWidget {
  /// SwiftUI's, between a label and its field.
  static const _kFieldGap = 8.0;

  @override
  Widget build(BuildContext context) => Padding(
    // Off a section the row's field has a border, and the row adds no gap before it.
    padding: isInSection ? .zero : const EdgeInsetsDirectional.only(end: _kFieldGap),
    // The field carries it as its own name, so a screen reader hears it once. The row folds its prefix in
    // only by chance: through a form field's wrapper, or inside a section.
    child: ExcludeSemantics(child: Text(label)),
  );
}
