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
  /// Creates a label for a form row's prefix.
  this;

  @override
  Widget build(BuildContext context) => Padding(
    // Off a section the row's field has a border, and the row adds no gap before it. SwiftUI's is 8.
    padding: isInSection ? .zero : const EdgeInsetsDirectional.only(end: 8),
    // The field carries it as its own name, so a screen reader hears it once. The row folds its prefix in
    // only by chance: through a form field's wrapper, or inside a section.
    child: ExcludeSemantics(child: Text(label)),
  );
}
