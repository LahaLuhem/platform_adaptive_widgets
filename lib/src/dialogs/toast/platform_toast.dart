// Named after its function, not the private banner below.
// ignore_for_file: prefer-match-file-name

/// @docImport '/src/layout/app/platform_app.dart';
library;

import 'dart:async' show Timer, unawaited;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoButton, CupertinoDynamicColor, CupertinoTheme;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ScaffoldMessenger, SnackBar, SnackBarAction;

import '/src/dialogs/internal/cupertino_toast_messenger.dart';
import '/src/dialogs/toast/platform_toast_data.dart';
import '/src/utils/design_language.dart';

/// Shows a short message with at most one [action], like Undo. A [SnackBar] along the bottom on Material,
/// and on Cupertino a banner that slides down from under the status bar. The returned future completes
/// once it's gone.
///
/// Without an action it leaves after [duration]. With one it stays until someone taps the action or
/// dismisses the toast, since a timer could take the action away before they get to it
/// ([HIG accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility#Cognitive)).
///
/// Needs a [PlatformApp] above [context]. The next toast waits until this one is gone
/// ([M3 snackbar](https://m3.material.io/components/snackbar/guidelines)).
///
/// **On Cupertino, prefer showing the change itself**, like a row that goes away or a label that updates.
/// iOS has no toast, so the package draws this one
/// ([HIG feedback](https://developer.apple.com/design/human-interface-guidelines/feedback#Best-practices)).
///
/// For something people have to acknowledge, use `showPlatformAcknowledge`.
///
/// For Material's `SnackBarClosedReason`, use `ScaffoldMessenger` itself.
///
/// Guidelines: [M3 snackbar](https://m3.material.io/components/snackbar/guidelines),
/// [HIG feedback](https://developer.apple.com/design/human-interface-guidelines/feedback#Best-practices).
Future<void> showPlatformToast({
  required BuildContext context,
  required String message,
  Duration duration = kDefaultPlatformToastDuration,
  PlatformToastAction? action,
  MaterialToastData materialToastData = const MaterialToastData(),
  CupertinoToastData cupertinoToastData = const CupertinoToastData(),
}) => switch (designLanguage) {
  .material =>
    ScaffoldMessenger.of(context)
        .showSnackBar(
          SnackBar(
            content: Text(message),
            duration: duration,
            backgroundColor: materialToastData.backgroundColor,
            elevation: materialToastData.elevation,
            margin: materialToastData.margin,
            padding: materialToastData.padding,
            width: materialToastData.width,
            shape: materialToastData.shape,
            hitTestBehavior: materialToastData.hitTestBehavior,
            behavior: materialToastData.snackBarBehavior,
            action: action == null
                ? null
                : SnackBarAction(label: action.label, onPressed: action.onPressed),
            actionOverflowThreshold: materialToastData.actionOverflowThreshold,
            showCloseIcon: materialToastData.showCloseIcon,
            closeIconColor: materialToastData.closeIconColor,
            clipBehavior: materialToastData.clipBehavior,
            animation: materialToastData.animation,
            onVisible: materialToastData.onVisible,
            dismissDirection: materialToastData.dismissDirection,
          ),
        )
        .closed,
  .cupertino => CupertinoToastMessenger.of(context).show(
    (onGone) => _CupertinoToastBanner(
      message: message,
      duration: duration,
      action: action,
      data: cupertinoToastData,
      onGone: onGone,
    ),
  ),
};

class const _CupertinoToastBanner({
  required final String message,
  required final Duration duration,
  required final PlatformToastAction? action,
  required final CupertinoToastData data,
  required final VoidCallback onGone,
}) extends StatefulWidget {
  @override
  State<_CupertinoToastBanner> createState() => _CupertinoToastBannerState();
}

class _CupertinoToastBannerState()
    extends State<_CupertinoToastBanner>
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

    _controller = AnimationController(vsync: this, duration: widget.data.transitionDuration);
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
    final resolvedBackground = CupertinoDynamicColor.resolve(widget.data.backgroundColor, context);
    final resolvedForeground = CupertinoDynamicColor.resolve(widget.data.foregroundColor, context);
    final textTheme = CupertinoTheme.of(context).textTheme;
    final padding = widget.data.padding.resolve(Directionality.of(context));

    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: widget.data.outerMargin,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: widget.data.maxWidth),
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
                      borderRadius: widget.data.borderRadius,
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
                                  .merge(widget.data.textStyle),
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
                                                  .merge(widget.data.textStyle),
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
