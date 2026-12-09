import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The section sits in a page, whose own title is the level 1 heading.
const _kHeadingLevel = 2;

/// A section's header, which screen readers read as a heading.
@internal
final class const SectionHeader({required final Widget child, super.key}) extends StatelessWidget {
  /// Creates a section's header.
  this;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    // iOS and Android take a heading from its level, not from `header`.
    headingLevel: _kHeadingLevel,
    child: child,
  );
}
