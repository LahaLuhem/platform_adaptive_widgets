/// @docImport '/src/layout/app/platform_app.dart';
library;

import 'dart:async' show Completer;

import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/widgets.dart';

/// Draws the first toast over the app and holds the ones that wait. [PlatformApp] puts it in.
@internal
class const CupertinoToastMessenger({
  required final TransitionBuilder? appBuilder,

  /// The app's navigator, `null` when it has none.
  required final Widget? child,
  super.key,
}) extends StatefulWidget {
  this
    : assert(
        appBuilder != null || child != null,
        'Nothing to show. Give PlatformApp a home, a route or a builder.',
      );

  static CupertinoToastMessengerState of(BuildContext context) {
    final messengerState = context.findAncestorStateOfType<CupertinoToastMessengerState>();
    assert(messengerState != null, 'No PlatformApp above this context. A toast shows inside one.');

    return messengerState!;
  }

  @override
  State<CupertinoToastMessenger> createState() => CupertinoToastMessengerState();
}

@internal
class CupertinoToastMessengerState() extends State<CupertinoToastMessenger> {
  final _bannersNotifier = ValueNotifier<List<Widget>>(const []);

  /// Completes once the banner says it's gone.
  Future<void> show(Widget Function(VoidCallback onGone) bannerBuilder) {
    assert(widget.child != null, 'This PlatformApp has no navigator to show a toast over.');
    final goneCompleter = Completer<void>();
    final banner = bannerBuilder(() {
      if (goneCompleter.isCompleted) return;

      goneCompleter.complete();
      // Only the first is ever up, so it's the one that left.
      _bannersNotifier.value = _bannersNotifier.value.sublist(1);
    });
    // Keyed, or the next banner takes over this one's finished animation.
    _bannersNotifier.value = [
      ..._bannersNotifier.value,
      KeyedSubtree(key: UniqueKey(), child: banner),
    ];

    return goneCompleter.future;
  }

  @override
  void dispose() {
    _bannersNotifier.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appBuilder = widget.appBuilder;
    final child = widget.child;
    if (child == null) return Builder(builder: (context) => appBuilder!(context, null));

    // Goes inside the app's builder, so a toast follows the theme and text size set there.
    final app = ValueListenableBuilder(
      valueListenable: _bannersNotifier,
      builder: (_, banners, _) => Stack(fit: .passthrough, children: [child, ?banners.firstOrNull]),
    );
    if (appBuilder == null) return app;

    // A context below this state, so the app's builder can send a toast too.
    return Builder(builder: (context) => appBuilder(context, app));
  }
}
