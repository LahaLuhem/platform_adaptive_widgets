// Named after its function, not the private route below.
// ignore_for_file: prefer-match-file-name

import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:flutter/foundation.dart';

/// [showCupertinoSheet], but a swipe asks the sheet's [PopScope] before closing it. Goes once
/// [flutter/flutter#171878](https://github.com/flutter/flutter/issues/171878) is fixed.
@internal
Future<T?> showAskingCupertinoSheet<T>({
  required BuildContext context,
  required ScrollableWidgetBuilder scrollableBuilder,
  required RouteSettings? settings,
}) => Navigator.of(
  context,
  rootNavigator: true,
).push(_AskingSheetRoute(scrollableBuilder: scrollableBuilder, settings: settings));

class _AskingSheetRoute<T>({required super.scrollableBuilder, required super.settings})
    extends CupertinoSheetRoute<T> {
  // cupertino_ui's own.
  static const _settleDuration = Duration(milliseconds: 300);
  static const Curve _settleCurve = Curves.easeOut;

  var _isLifting = false;

  // Around the whole sheet, since its content takes no touches while it settles.
  @override
  Widget buildTransitions(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) => Listener(
    behavior: .translucent,
    onPointerUp: _onLift,
    onPointerCancel: _onLift,
    child: super.buildTransitions(context, animation, secondaryAnimation, child),
  );

  // A swipe pops as its finger lifts. A Save landing mid-drag doesn't.
  void _onLift(PointerEvent _) {
    _isLifting = true;
    scheduleMicrotask(() => _isLifting = false);
  }

  @override
  bool didPop(T? result) {
    final isInSwipe = navigator!.userGestureInProgress;

    if (_isLifting && isInSwipe && popDisposition == .doNotPop) {
      // The navigator takes no new page until this pop is refused.
      scheduleMicrotask(() {
        controller!
            .animateTo(1, duration: _settleDuration, curve: _settleCurve)
            .whenCompleteOrCancel(_holdSwipe());
        // Last, so an app's PopScope can't leave the sheet halfway.
        onPopInvokedWithResult(false, null);
      });

      return false;
    }

    final isSettling = isInSwipe && controller!.isAnimating;
    // Starts a closing animation, which the one below replaces.
    final didPop = super.didPop(result);
    if (isSettling) {
      controller!
          .animateBack(0, duration: _settleDuration, curve: _settleCurve)
          .whenCompleteOrCancel(_holdSwipe());
    }

    return didPop;
  }

  // Keeps the swipe on until released, or both pages change curve and jump.
  VoidCallback _holdSwipe() {
    final navigator = this.navigator!..didStartUserGesture();

    return () {
      if (navigator.mounted) navigator.didStopUserGesture();
    };
  }
}
