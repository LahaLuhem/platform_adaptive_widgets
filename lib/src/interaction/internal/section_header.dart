import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A section's header, which screen readers read as a heading.
@internal
final class const SectionHeader({
  required final Widget child,

  /// Heads a group inside another section, a level under that one's header.
  final bool isInSection = false,
  super.key,
}) extends StatelessWidget {
  /// The section sits in a page, whose own title is the level 1 heading.
  static const _kHeadingLevel = 2;

  @override
  Widget build(BuildContext context) => Semantics(
    header: true,
    // iOS and Android take a heading from its level, not from `header`.
    headingLevel: isInSection ? _kHeadingLevel + 1 : _kHeadingLevel,
    child: child,
  );
}
