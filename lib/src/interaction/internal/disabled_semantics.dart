import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Says whether [child] is enabled, which cupertino_ui's
/// [button](https://github.com/flutter/flutter/issues/195514),
/// [slider](https://github.com/flutter/flutter/issues/196279) and
/// [row](https://github.com/flutter/flutter/issues/195327) leave out, and drops a disabled button's dead tap.
///
/// Wrap an enabled [child] too, or disabling it loses its state.
@internal
final class const DisabledSemantics({
  required final bool isEnabled,
  required final Widget child,

  /// Whether an enabled [child] is busy. Read as disabled too, but it keeps its taps to itself.
  final bool isBusy = false,
  super.key,
}) extends StatelessWidget {
  /// Wraps [child] for screen readers.
  this;

  @override
  Widget build(BuildContext context) => Semantics(
    // Null would hand its node to another widget, and VoiceOver loses its place.
    enabled: isEnabled && !isBusy,
    blockUserActions: isBusy,
    child: IgnorePointer(ignoring: !isEnabled, child: child),
  );
}
