import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show kThemeChangeDuration;

import '/src/interaction/button/platform_button_data.dart' show kDefaultButtonIconLabelGap;
import '/src/painting/internal/short_wait_spinner.dart';
import '/src/utils/design_language.dart';
import '/src/utils/internal/less_motion.dart';

typedef _SwapStyle = ({
  Duration duration,
  Curve curve,
  Duration reverseDuration,
  Curve reverseCurve,
});

/// Builds a button that swaps its [content] for each look's spinner, once [isBusy] has lasted [kShortWaitDelay].
@internal
class const BusyStateBuilder({
  required final bool isBusy,

  /// The button's text or icon. Hidden, it still sizes the button.
  required final Widget content,

  /// Gets whether to turn the button off, and what to draw in it. It goes off with the spinner and not
  /// sooner, or quick work costs it the keyboard's focus, and its hover on Material.
  required final Widget Function(bool isOff, Widget child) builder,

  /// Whether [content] is an icon, whose colour a theme can set apart from the text's.
  final bool isIcon = false,

  /// Whether [content] stays, with the spinner before it, as iOS draws text.
  final bool keepsContent = false,

  /// Animates the swap. Null swaps at once.
  final AnimatedSwitcherTransitionBuilder? transitionBuilder,
  super.key,
}) extends StatefulWidget {
  @override
  State<BusyStateBuilder> createState() => _BusyStateBuilderState();
}

class _BusyStateBuilderState() extends State<BusyStateBuilder> with SingleTickerProviderStateMixin {
  // Material's own buttons change state over this.
  static const _SwapStyle _materialSwapStyle = (
    duration: kThemeChangeDuration,
    curve: Curves.fastOutSlowIn,
    reverseDuration: kThemeChangeDuration,
    reverseCurve: Curves.fastOutSlowIn,
  );

  // CupertinoButton's press and release fades, which it keeps private.
  static const _SwapStyle _cupertinoSwapStyle = (
    duration: Duration(milliseconds: 120),
    curve: Curves.easeInOutCubicEmphasized,
    reverseDuration: Duration(milliseconds: 180),
    reverseCurve: Curves.easeOutCubic,
  );

  // 0 shows the content, 1 the spinner.
  late final _swapAnimationController = AnimationController(vsync: this);
  late final _contentSwapAnimation = ReverseAnimation(_swapAnimationController);
  // Equal records don't notify, so the button rebuilds as a swap starts and settles, not every frame.
  final _swapStageNotifier = ValueNotifier((isOff: false, hasSpinner: false));
  Timer? _waitTimer;
  Widget? _spinner;
  var _isPressed = false;

  @override
  void initState() {
    super.initState();

    _swapAnimationController.addStatusListener((_) => _updateSwapStage());
    if (widget.isBusy) _waitForSpinner();
  }

  @override
  void didUpdateWidget(BusyStateBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isBusy == oldWidget.isBusy) return;

    if (widget.isBusy) {
      _waitForSpinner();
    } else {
      _waitTimer?.cancel();
      _swapTo(isBusy: false);
    }
  }

  @override
  void dispose() {
    _waitTimer?.cancel();
    _swapAnimationController.dispose();
    _swapStageNotifier.dispose();

    super.dispose();
  }

  void _waitForSpinner() => _waitTimer = Timer(kShortWaitDelay, () {
    // Made here and not in build, or an app that's never busy ships it: APPENDIX.md#busy-button.
    _spinner = _ContentSpinner(isIcon: widget.isIcon);
    _swapTo(isBusy: true);
  });

  void _updateSwapStage() => _swapStageNotifier.value = (
    // Off once the spinner has taken over, so the button doesn't change in the middle of a fade. Not back on
    // under a finger, or that press would run the work again.
    isOff: _swapAnimationController.isCompleted || (_isPressed && _swapStageNotifier.value.isOff),
    hasSpinner: !_swapAnimationController.isDismissed,
  );

  void _onLift(PointerEvent _) {
    _isPressed = false;
    // The work may have closed the screen under the press.
    if (mounted) _updateSwapStage();
  }

  void _swapTo({required bool isBusy}) {
    if (widget.transitionBuilder == null || asksForLessMotion) {
      _swapAnimationController.value = isBusy ? 1 : 0;

      return;
    }
    final swapStyle = switch (designLanguage) {
      .material => _materialSwapStyle,
      .cupertino => _cupertinoSwapStyle,
    };
    unawaited(
      isBusy
          ? _swapAnimationController.animateTo(
              1,
              duration: swapStyle.duration,
              curve: swapStyle.curve,
            )
          : _swapAnimationController.animateBack(
              0,
              duration: swapStyle.reverseDuration,
              curve: swapStyle.reverseCurve,
            ),
    );
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (_) => _isPressed = true,
    onPointerUp: _onLift,
    onPointerCancel: _onLift,
    child: ValueListenableBuilder(
      valueListenable: _swapStageNotifier,
      builder: (_, stage, _) => widget.builder(
        stage.isOff,
        _SwapContent(
          widget.content,
          spinner: !stage.hasSpinner ? null : _spinner,
          keepsContent: widget.keepsContent,
          transitionBuilder:
              widget.transitionBuilder ??
              (child, animation) => FadeTransition(
                opacity: animation,
                // Hidden content still names its button.
                alwaysIncludeSemantics: true,
                child: child,
              ),
          contentAnimation: _contentSwapAnimation,
          spinnerAnimation: _swapAnimationController,
        ),
      ),
    ),
  );
}

// A widget of its own, to read the size its button sets for what's in it.
class const _SwapContent(
  final Widget content, {
  required final Widget? spinner,
  required final bool keepsContent,
  required final AnimatedSwitcherTransitionBuilder transitionBuilder,
  required final Animation<double> contentAnimation,
  required final Animation<double> spinnerAnimation,
}) extends StatelessWidget {
  // M3's smallest loading indicator.
  static const _smallestMaterialSpinner = 24.0;

  @override
  Widget build(BuildContext context) {
    final spinner = this.spinner;
    // The icon fits its button, whatever the size, so this does too.
    final iconSize = IconTheme.of(context).size ?? 0;
    final spinnerSize = switch (designLanguage) {
      .material => math.max(_smallestMaterialSpinner, iconSize),
      .cupertino => iconSize,
    };

    return keepsContent
        ? Row(
            mainAxisSize: .min,
            spacing: kDefaultButtonIconLabelGap,
            children: [
              if (spinner != null)
                SizedBox(
                  width: spinnerSize,
                  // No height, or a busy button gets taller and moves what's around it.
                  height: 0,
                  child: OverflowBox(maxHeight: spinnerSize, child: spinner),
                ),
              Flexible(child: content),
            ],
          )
        : Stack(
            alignment: .center,
            clipBehavior: .none,
            children: [
              transitionBuilder(content, contentAnimation),
              if (spinner != null)
                // Without a fixed size it would stretch the button.
                Positioned(
                  width: spinnerSize,
                  height: spinnerSize,
                  child: transitionBuilder(spinner, spinnerAnimation),
                ),
            ],
          );
  }
}

// A widget of its own too, for the colour.
class const _ContentSpinner({required final bool isIcon}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final shortWaitSpinner = ShortWaitSpinner(
      color: isIcon ? IconTheme.of(context).color : DefaultTextStyle.of(context).style.color,
    );

    return ExcludeSemantics(
      // The button says it all, and on iOS the spinner's role would replace its own.
      child: switch (designLanguage) {
        .material => shortWaitSpinner,
        // cupertino_ui's keeps its own size, too big for a small button.
        .cupertino => FittedBox(fit: .scaleDown, child: shortWaitSpinner),
      },
    );
  }
}
