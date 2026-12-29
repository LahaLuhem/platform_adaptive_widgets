import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoColors, CupertinoDynamicColor;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// The panel under a wheel.
@internal
final class const CupertinoWheelPanel({
  required final Widget child,

  /// Above the wheel.
  final Widget? bar,

  /// Left out, it's the system background.
  final Color? backgroundColor,
  super.key,
}) extends StatelessWidget {
  /// iOS's own wheel height.
  static const _kHeight = 216.0;

  /// What Flutter's own samples leave above the wheel.
  static const _kTopPadding = 6.0;

  @override
  Widget build(BuildContext context) => Container(
    // Keeps the wheel above the keyboard, if one's up.
    margin: .only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    color: CupertinoDynamicColor.resolve(
      backgroundColor ?? CupertinoColors.systemBackground,
      context,
    ),
    child: Column(
      mainAxisSize: .min,
      children: [
        ?bar,
        SizedBox(
          height: _kHeight,
          child: SafeArea(
            top: false,
            minimum: const .only(top: _kTopPadding),
            child: child,
          ),
        ),
      ],
    ),
  );
}
