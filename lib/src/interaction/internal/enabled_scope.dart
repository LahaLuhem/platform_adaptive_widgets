import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Hands a text field's enabled state to what sits in it, like SwiftUI's `isEnabled` environment value.
@internal
final class const EnabledScope({required final bool isEnabled, required super.child, super.key})
    extends InheritedWidget {
  /// Tells [child] whether it's enabled.
  this;

  /// Whether the field around [context] is enabled, `true` outside one.
  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<EnabledScope>()?.isEnabled ?? true;

  @override
  bool updateShouldNotify(EnabledScope oldWidget) => isEnabled != oldWidget.isEnabled;
}
