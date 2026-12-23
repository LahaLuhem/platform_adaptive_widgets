import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show CircularProgressIndicator, Colors, kThemeChangeDuration;

import '/src/layout/internal/action_base.dart';
import '/src/utils/design_language.dart';
import '/src/utils/internal/less_motion.dart';

/// How long the work runs before its button shows it. M3's line between instant and short waits
/// ([M3 loading indicator](https://m3.material.io/components/loading-indicator/guidelines)), and the
/// package's own pick on iOS, where the HIG gives none.
@internal
const kActionBusyDelay = Duration(milliseconds: 200);

/// How far a button is between its content and its spinner.
@internal
typedef ActionSwap = ({
  AnimatedSwitcherTransitionBuilder transitionBuilder,
  Animation<double> content,
  Animation<double> spinner,
  bool hasSpinner,
  bool isBusy,
});

typedef _SwapStyle = ({
  Duration duration,
  Curve curve,
  Duration reverseDuration,
  Curve reverseCurve,
});

// Material's own buttons change state over this.
const _SwapStyle _materialSwapStyle = (
  duration: kThemeChangeDuration,
  curve: Curves.fastOutSlowIn,
  reverseDuration: kThemeChangeDuration,
  reverseCurve: Curves.fastOutSlowIn,
);

// CupertinoButton's press and release fades, which it keeps private.
const _SwapStyle _cupertinoSwapStyle = (
  duration: Duration(milliseconds: 120),
  curve: Curves.easeInOutCubicEmphasized,
  reverseDuration: Duration(milliseconds: 180),
  reverseCurve: Curves.easeOutCubic,
);

/// Runs an action's [work] one tap at a time, and has [buttonBuilder] show it once it lasts.
@internal
class const DebouncedAction({
  required final ActionBase action,

  /// The action's own `onPressed`, whose future says when it's done.
  required final AsyncCallback work,

  /// Animates the swap. Null swaps at once.
  required final AnimatedSwitcherTransitionBuilder? transitionBuilder,
  required final Widget Function(VoidCallback? onPressed, ActionSwap swap) buttonBuilder,
  super.key,
}) extends StatefulWidget {
  @override
  State<DebouncedAction> createState() => _DebouncedActionState();
}

class _DebouncedActionState() extends State<DebouncedAction> with SingleTickerProviderStateMixin {
  // 0 shows the content, 1 the spinner. Without a transition it jumps between the 2.
  late final _swapAnimationController = AnimationController(vsync: this);
  late final _contentSwapAnimation = ReverseAnimation(_swapAnimationController);
  // Equal records don't notify, so the button rebuilds as a swap starts and settles, not every frame.
  final _swapStageNotifier = ValueNotifier((isBusy: false, hasSpinner: false));
  // Set from the first tap, before anything shows, so a quick 2nd tap is dropped too.
  var _isRunning = false;
  Timer? _busyTimer;

  @override
  void initState() {
    super.initState();

    _swapAnimationController.addStatusListener(
      // Busy once the spinner has taken over, so the content fades out in its own colour.
      (status) =>
          _swapStageNotifier.value = (isBusy: status.isCompleted, hasSpinner: !status.isDismissed),
    );
  }

  @override
  void dispose() {
    _busyTimer?.cancel();
    _swapAnimationController.dispose();
    _swapStageNotifier.dispose();

    super.dispose();
  }

  void _onPressed() {
    if (!_isRunning) unawaited(_run());
  }

  // Left uncaught, so a failure lands where an unawaited future's would.
  Future<void> _run() async {
    _isRunning = true;
    _busyTimer = Timer(kActionBusyDelay, () => _swapTo(isBusy: true));
    try {
      await widget.work();
    } finally {
      _busyTimer?.cancel();
      _isRunning = false;
      // The work may have closed the screen, and the swap with it.
      if (mounted) _swapTo(isBusy: false);
    }
  }

  void _swapTo({required bool isBusy}) {
    if (widget.transitionBuilder == null || asksForLessMotion) {
      _swapAnimationController.value = isBusy ? 1 : 0;

      return;
    }
    final style = switch (designLanguage) {
      .material => _materialSwapStyle,
      .cupertino => _cupertinoSwapStyle,
    };
    unawaited(
      isBusy
          ? _swapAnimationController.animateTo(1, duration: style.duration, curve: style.curve)
          : _swapAnimationController.animateBack(
              0,
              duration: style.reverseDuration,
              curve: style.reverseCurve,
            ),
    );
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _swapStageNotifier,
    builder: (_, stage, _) =>
        widget.buttonBuilder(stage.isBusy ? null : tapFor(widget.action, _onPressed), (
          transitionBuilder: widget.transitionBuilder ?? AnimatedSwitcher.defaultTransitionBuilder,
          content: _contentSwapAnimation,
          spinner: _swapAnimationController,
          hasSpinner: stage.hasSpinner,
          isBusy: stage.isBusy,
        )),
  );
}

/// A button's [content] and the [spinner] over it, mid-swap. The content keeps sizing the button, and
/// screen readers keep its name, whatever the transition does.
@internal
class const ActionSwapContent(
  final Widget content, {
  required final Widget? spinner,
  required final ActionSwap swap,

  /// Null when the button names itself.
  required final String? semanticLabel,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    child: ExcludeSemantics(
      child: Stack(
        alignment: .center,
        clipBehavior: .none,
        children: [
          swap.transitionBuilder(content, swap.content),
          if (spinner case final busySpinner?)
            Positioned(child: swap.transitionBuilder(busySpinner, swap.spinner)),
        ],
      ),
    ),
  );
}

/// The spinner in a Material button.
@internal
class const MaterialActionSpinner({
  /// The content's own, as M3 wants.
  required final Color? color,
  super.key,
}) extends StatelessWidget {
  // M3's smallest circular indicator, the size of the icon it stands in for.
  static const _size = 24.0;

  @override
  Widget build(BuildContext context) => CircularProgressIndicator(
    color: color,
    // M3 wants no track.
    backgroundColor: Colors.transparent,
    constraints: .tight(const .square(_size)),
  );
}
