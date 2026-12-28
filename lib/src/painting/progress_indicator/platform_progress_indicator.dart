/// @docImport '/src/painting/loading_indicator/platform_loading_indicator.dart';
/// @docImport '/src/painting/progress_bar/platform_progress_bar.dart';
library;

import 'dart:ui' show SemanticsRole;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show CircularProgressIndicator;

import '/src/foundation/platform_widget_base.dart';
import '/src/painting/progress_indicator/platform_progress_indicator_data.dart';

/// A spinner for longer work with no known end: [CircularProgressIndicator] on Material,
/// [CupertinoActivityIndicator] on Cupertino. For up to 5 seconds, use [PlatformLoadingIndicator], and where
/// you know how far along it is, [PlatformProgressBar].
///
/// Guidelines: [M3 progress indicators](https://m3.material.io/components/progress-indicators/guidelines),
/// [HIG progress indicators](https://developer.apple.com/design/human-interface-guidelines/progress-indicators#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/painting/progress_indicator/platform_progress_indicator_snippet.dart#platform_progress_indicator}
class const PlatformProgressIndicator({
  /// {@macro material_ui.progress_indicator.ProgressIndicator.color}
  ///
  /// On Cupertino, forwards to [CupertinoActivityIndicator.color].
  final Color? color,

  /// What's loading, like "Loading inbox"
  /// ([M3 accessibility](https://m3.material.io/components/progress-indicators/accessibility)). Null only when
  /// the page already says it, as a screen reader then skips the spinner. Required from the next major.
  // The analyzer's check misses primary constructors.
  // ignore: invalid_deprecated_optional_annotation
  @Deprecated.optional() final String? semanticsLabel,

  /// Material-branch overrides, plus the knobs Cupertino has no answer for.
  final MaterialProgressIndicatorData materialProgressIndicatorData =
      const MaterialProgressIndicatorData(),

  /// Cupertino-branch overrides, plus the knobs Material has no answer for.
  final CupertinoProgressIndicatorData cupertinoProgressIndicatorData =
      const CupertinoProgressIndicatorData(),
  super.widgetKey,
  super.key,
}) extends PlatformWidgetKeyedBase {
  /// Creates a platform-adaptive progress indicator.
  this;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) => CircularProgressIndicator(
    key: widgetKey,
    color: materialProgressIndicatorData.color ?? color,
    backgroundColor: materialProgressIndicatorData.backgroundColor,
    valueColor: materialProgressIndicatorData.valueColor,
    strokeWidth: materialProgressIndicatorData.strokeWidth,
    strokeAlign: materialProgressIndicatorData.strokeAlign,
    semanticsLabel: semanticsLabel,
    strokeCap: materialProgressIndicatorData.strokeCap,
    constraints: materialProgressIndicatorData.constraints,
    trackGap: materialProgressIndicatorData.trackGap,
    padding: materialProgressIndicatorData.padding,
    controller: materialProgressIndicatorData.controller,
  );

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) => Semantics(
    // Material's spinner sets these itself, cupertino_ui's doesn't.
    label: semanticsLabel,
    role: SemanticsRole.loadingSpinner,
    child: CupertinoActivityIndicator(
      key: widgetKey,
      color: cupertinoProgressIndicatorData.color ?? color,
      animating: cupertinoProgressIndicatorData.animating,
      radius: cupertinoProgressIndicatorData.radius,
    ),
  );
}
