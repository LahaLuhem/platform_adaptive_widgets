import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoColors, CupertinoDynamicColor;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// iOS's own wheel height.
const _kHeight = 216.0;

/// What Flutter's own samples leave above the wheel.
const _kTopPadding = 6.0;

/// The panel under a wheel.
@internal
final class const CupertinoWheelPanel({
  required final Widget child,

  /// Left out, it's the system background.
  final Color? backgroundColor,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    height: _kHeight,
    padding: const .only(top: _kTopPadding),
    // Keeps the wheel above the keyboard, if one's up.
    margin: .only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    color: CupertinoDynamicColor.resolve(
      backgroundColor ?? CupertinoColors.systemBackground,
      context,
    ),
    child: SafeArea(top: false, child: child),
  );
}
