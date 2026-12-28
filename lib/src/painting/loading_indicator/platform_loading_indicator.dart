/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
/// @docImport 'package:material_ui/material_ui.dart';
///
/// @docImport '/src/layout/app_bar/platform_bar_action.dart';
/// @docImport '/src/layout/bottom_actions/platform_bottom_action.dart';
/// @docImport '/src/painting/progress_bar/platform_progress_bar.dart';
/// @docImport '/src/painting/progress_indicator/platform_progress_indicator.dart';
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

import '/src/painting/internal/short_wait_spinner.dart';

/// A spinner for a short wait, like an inbox opening: [LoadingIndicator] on Material,
/// [CupertinoActivityIndicator] on Cupertino. It stays hidden for the first 200 ms, so a quick load doesn't flash.
///
/// What to reach for, by the wait you expect:
///
/// - Up to 5 seconds: this, in the middle of what's loading.
/// - Up to 5 seconds, after a tap on a bar or pinned button: [PlatformBarAction.debounced] or
///   [PlatformBottomAction.debounced], which spin in the button.
/// - Longer: [PlatformProgressBar], or [PlatformProgressIndicator] if you can't tell how far along it is.
///
/// Don't swap it halfway, even when the wait runs long.
///
/// Guidelines: [M3 loading indicator](https://m3.material.io/components/loading-indicator/guidelines),
/// [HIG progress indicators](https://developer.apple.com/design/human-interface-guidelines/progress-indicators#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/painting/loading_indicator/platform_loading_indicator_snippet.dart#platform_loading_indicator}
///
/// Next to text:
/// {@example /example/lib/snippets/painting/loading_indicator/platform_loading_indicator_snippet.dart#platform_loading_indicator_beside_text}
///
/// Over a photo or other content:
/// {@example /example/lib/snippets/painting/loading_indicator/platform_loading_indicator_snippet.dart#platform_loading_indicator_over_content}
class const PlatformLoadingIndicator({
  required super.semanticsLabel,
  super.indicatorSize,
  super.color,
  super.isOverContent,
  super.widgetKey,
  super.key,
}) extends ShortWaitSpinner {
  /// Creates a platform-adaptive loading indicator.
  this;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) =>
      _AfterShortWait(child: super.buildMaterial(context));

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) =>
      _AfterShortWait(child: super.buildCupertino(context));
}

/// Keeps [child]'s place, and shows it after [kShortWaitDelay].
class const _AfterShortWait({required final Widget child}) extends StatefulWidget {
  @override
  State<_AfterShortWait> createState() => _AfterShortWaitState();
}

class _AfterShortWaitState() extends State<_AfterShortWait> {
  // On for the rest of the frame a shown spinner leaves in, so its replacement shows at once.
  static var _isHandingOver = false;

  final _isShownNotifier = ValueNotifier(_isHandingOver);
  Timer? _timer;

  @override
  void initState() {
    super.initState();

    if (!_isShownNotifier.value) {
      _timer = Timer(kShortWaitDelay, () => _isShownNotifier.value = true);
    }
  }

  @override
  void deactivate() {
    if (_isShownNotifier.value) {
      _isHandingOver = true;
      SchedulerBinding.instance.addPostFrameCallback((_) => _isHandingOver = false);
    }

    super.deactivate();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _isShownNotifier.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _isShownNotifier,
    builder: (_, isShown, _) => Visibility(
      visible: isShown,
      maintainState: true,
      maintainAnimation: true,
      maintainSize: true,
      // Or a parent that forces a size would stretch it.
      child: Center(widthFactor: 1, heightFactor: 1, child: widget.child),
    ),
  );
}
