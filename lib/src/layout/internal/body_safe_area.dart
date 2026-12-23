import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A host's body, kept clear of the bars when its `useSafeArea` is on.
@internal
class const BodySafeArea({required final bool isOn, required final Widget child, super.key})
    extends StatelessWidget {
  /// Keeps [child] clear of the bars when [isOn].
  this;

  /// How far this already keeps [context] off the bottom, so pinned buttons don't add it again.
  static double clearedBelow(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ClearedBelow>()?.height ?? 0;

  @override
  Widget build(BuildContext context) => _ClearedBelow(
    // 0 rather than no scope, so a page inside another doesn't read the outer one's.
    height: !isOn ? 0 : MediaQuery.paddingOf(context).bottom,
    child: !isOn ? child : SafeArea(child: child),
  );
}

class const _ClearedBelow({required final double height, required super.child})
    extends InheritedWidget {
  @override
  bool updateShouldNotify(_ClearedBelow oldWidget) => height != oldWidget.height;
}
