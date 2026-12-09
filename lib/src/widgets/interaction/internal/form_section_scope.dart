import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Marks a section's content, so a field inside takes the section's look, as in a SwiftUI `Form`.
@internal
final class const FormSectionScope({required super.child, super.key}) extends InheritedWidget {
  /// Marks [child] as a section's content.
  this;

  /// Whether [context] sits in a section.
  static bool contains(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<FormSectionScope>() != null;

  // Only its presence counts.
  @override
  bool updateShouldNotify(FormSectionScope oldWidget) => false;
}
