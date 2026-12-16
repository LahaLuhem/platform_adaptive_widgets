import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A [ListenableBuilder] when there's a [listenable] to follow, and a plain build when there isn't, so a
/// caller who passes none pays for nothing.
@internal
class const OptionalListenableBuilder({
  /// What [builder] reruns on, or null to build once.
  required final Listenable? listenable,

  /// Forwards to [ListenableBuilder.builder].
  required final TransitionBuilder builder,

  /// Forwards to [ListenableBuilder.child].
  final Widget? child,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final listenable = this.listenable;

    return listenable == null
        ? builder(context, child)
        : ListenableBuilder(listenable: listenable, builder: builder, child: child);
  }
}
