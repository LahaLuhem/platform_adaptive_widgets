/// @docImport '/src/dialogs/toast/platform_toast.dart';
library;

import 'dart:async' show Timer, unawaited;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoButton, CupertinoDynamicColor, CupertinoTheme;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/src/dialogs/toast/platform_toast_data.dart';

/// [showPlatformToast] on Cupertino: a banner that slides down, and away again by itself, on a tap, on a
/// swipe up or through its action.
@internal
class const CupertinoToastBanner({
  required final String message,
  required final Duration duration,
  required final PlatformToastAction? action,
  required final CupertinoToastData cupertinoToastData,

  /// Runs once it has slid away.
  required final VoidCallback onGone,
  super.key,
}) extends StatefulWidget {
  @override
  State<CupertinoToastBanner> createState() => _CupertinoToastBannerState();
}

class _CupertinoToastBannerState()
    extends State<CupertinoToastBanner>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final CurvedAnimation _slideAnimation;
  late final CurvedAnimation _fadeAnimation;
  Timer? _dismissTimer;

  /// iOS's Subhead, with the letter spacing Flutter leaves out.
  static const _kSubheadTextStyle = TextStyle(fontSize: 15, letterSpacing: -0.23);
  static const _kBackdropBlurSigma = 20.0;
  static final _slideTween = Tween<Offset>(begin: const Offset(0, -1), end: .zero);

  /// Between the message and the action.
  static const _kActionGap = 16.0;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: widget.cupertinoToastData.transitionDuration,
    );
    _slideAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
      reverseCurve: Curves.easeIn,
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _controller.forward();
    if (widget.action == null) _dismissTimer = Timer(widget.duration, _startDismiss);
  }

  @override
  void dispose() {
    _dismissTimer?.cancel();
    _slideAnimation.dispose();
    _fadeAnimation.dispose();
    _controller.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // resolve() hands a plain Color straight back, so no need to check first.
    final resolvedBackground = CupertinoDynamicColor.resolve(
      widget.cupertinoToastData.backgroundColor,
      context,
    );
    final resolvedForeground = CupertinoDynamicColor.resolve(
      widget.cupertinoToastData.foregroundColor,
      context,
    );
    final textTheme = CupertinoTheme.of(context).textTheme;
    final padding = widget.cupertinoToastData.padding.resolve(Directionality.of(context));

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: widget.cupertinoToastData.outerMargin,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: widget.cupertinoToastData.maxWidth),
            child: SlideTransition(
              position: _slideAnimation.drive(_slideTween),
              child: FadeTransition(
                opacity: _fadeAnimation,
                child: Semantics(
                  container: true,
                  liveRegion: true,
                  // VoiceOver's escape gesture, the way out once an action stops the timer.
                  onDismiss: () => unawaited(_startDismiss()),
                  child: GestureDetector(
                    onTap: () => unawaited(_startDismiss()),
                    // Up, like iOS's own banners.
                    onVerticalDragEnd: (details) {
                      if (details.velocity.pixelsPerSecond.dy < 0) unawaited(_startDismiss());
                    },
                    // Opaque, so a tap anywhere on the banner counts, not just on the glyphs.
                    behavior: .opaque,
                    child: ClipRRect(
                      borderRadius: widget.cupertinoToastData.borderRadius,
                      // iOS's frosted glass.
                      child: BackdropFilter(
                        filter: .blur(sigmaX: _kBackdropBlurSigma, sigmaY: _kBackdropBlurSigma),
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: resolvedBackground),
                          child: Padding(
                            // With an action, the top and bottom go inside it, so taps reach the banner's
                            // edges without making the banner taller.
                            padding: widget.action == null
                                ? padding
                                : padding.copyWith(top: 0, bottom: 0),
                            child: DefaultTextStyle(
                              style: textTheme.textStyle
                                  .merge(_kSubheadTextStyle)
                                  .copyWith(color: resolvedForeground)
                                  .merge(widget.cupertinoToastData.textStyle),
                              textAlign: widget.action == null ? .center : .start,
                              child: widget.action == null
                                  ? Text(widget.message)
                                  // Fits its content, or the stretch would fill the screen.
                                  : IntrinsicHeight(
                                      child: Row(
                                        crossAxisAlignment: .stretch,
                                        children: [
                                          Expanded(
                                            child: Padding(
                                              padding: .only(
                                                top: padding.top,
                                                bottom: padding.bottom,
                                              ),
                                              child: Align(
                                                alignment: .centerStart,
                                                child: Text(widget.message),
                                              ),
                                            ),
                                          ),
                                          CupertinoButton(
                                            padding: EdgeInsetsDirectional.only(
                                              start: _kActionGap,
                                              top: padding.top,
                                              bottom: padding.bottom,
                                            ),
                                            onPressed: () {
                                              // Already sliding away, so a 2nd tap can't run the action twice.
                                              if (!_controller.isForwardOrCompleted) return;
                                              widget.action!.onPressed();
                                              unawaited(_startDismiss());
                                            },
                                            // The banner's own colour, since iOS blue is too dark to read on it.
                                            child: Text(
                                              widget.action!.label,
                                              style: textTheme.actionSmallTextStyle
                                                  .copyWith(
                                                    color: resolvedForeground,
                                                    fontWeight: .w600,
                                                  )
                                                  .merge(widget.cupertinoToastData.textStyle),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _startDismiss() async {
    _dismissTimer?.cancel();
    if (!mounted) return;

    await _controller.reverse();
    widget.onGone();
  }
}
