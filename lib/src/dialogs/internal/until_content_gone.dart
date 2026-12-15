// Named after its function, not the private widget below.
// ignore_for_file: prefer-match-file-name

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Hands [pushRoute] a wrapped [builder], then completes with what its route pops once that content
/// is gone rather than at the pop, so whatever the content uses can be disposed right after the `await`.
@internal
Future<T?> untilContentGone<T>(
  WidgetBuilder builder,
  Future<T?> Function(WidgetBuilder builder) pushRoute,
) {
  final goneCompleter = Completer<T?>();
  T? poppedValue;
  var hasContent = false;

  unawaited(
    pushRoute(
      (context) => _RouteReader(
        onRoute: (route) {
          if (hasContent) return;
          hasContent = true;
          // A removal leaves `completed` null, so the value comes from the pop, which lands frames
          // earlier. It stays null when the navigator goes without one.
          unawaited(route.completed.then((_) => goneCompleter.complete(poppedValue)));
        },
        child: builder(context),
      ),
    ).then((value) {
      poppedValue = value;
      // A route popped before its first frame never builds its content.
      if (!hasContent) goneCompleter.complete(value);
    }),
  );

  return goneCompleter.future;
}

// Upstream's show functions hand back the pop's future but not the route, so the content looks it up.
class const _RouteReader({
  required final ValueSetter<ModalRoute<Object?>> onRoute,
  required final Widget child,
}) extends StatefulWidget {
  @override
  State<_RouteReader> createState() => _RouteReaderState();
}

class _RouteReaderState() extends State<_RouteReader> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    widget.onRoute(ModalRoute.of(context)!);
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
