/// @docImport '/src/painting/progress_indicator/platform_progress_indicator.dart';
library;

import 'dart:ui' show SemanticsRole;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoLinearActivityIndicator;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show LinearProgressIndicator;

import '/src/foundation/platform_widget_base.dart';
import '/src/painting/progress_bar/platform_progress_bar_data.dart';

/// Shows how far along a task is, as a bar: [LinearProgressIndicator] on Material,
/// [CupertinoLinearActivityIndicator] on Cupertino. For work with no known end, use [PlatformProgressIndicator].
///
/// A bar on both platforms, since Cupertino draws known progress only as a bar
/// ([HIG](https://developer.apple.com/design/human-interface-guidelines/progress-indicators#Best-practices)).
/// It spans its parent's width, so inside a [Row] it wants an [Expanded].
///
/// Guidelines: [M3 progress indicators](https://m3.material.io/components/progress-indicators/guidelines),
/// [HIG progress indicators](https://developer.apple.com/design/human-interface-guidelines/progress-indicators).
///
/// Example:
/// {@example /example/lib/snippets/painting/progress_bar/platform_progress_bar_snippet.dart#platform_progress_bar}
class const PlatformProgressBar({
  /// How far along, from 0 to 1.
  required final double value,

  /// {@macro material_ui.progress_indicator.ProgressIndicator.color}
  ///
  /// On Cupertino, forwards to [CupertinoLinearActivityIndicator.color].
  final Color? color,

  /// The bar's thickness: [LinearProgressIndicator.minHeight] on Material, [CupertinoLinearActivityIndicator.height]
  /// on Cupertino. Left out, each look keeps its own default.
  final double? height,

  /// What's loading, like "Loading inbox"
  /// ([M3 accessibility](https://m3.material.io/components/progress-indicators/accessibility)). Null only when
  /// the page already says it. Required from the next major.
  // The analyzer's check misses primary constructors.
  // ignore: invalid_deprecated_optional_annotation
  @Deprecated.optional() final String? semanticsLabel,

  /// Read out instead of the percent, like "3 of 10 files".
  final String? semanticsValue,

  /// Material-branch overrides, plus the knobs Cupertino has no answer for.
  final MaterialProgressBarData materialProgressBarData = const MaterialProgressBarData(),

  /// Cupertino-branch overrides.
  final CupertinoProgressBarData cupertinoProgressBarData = const CupertinoProgressBarData(),
  super.widgetKey,
  super.key,
}) extends PlatformWidgetKeyedBase {
  /// Creates a platform-adaptive progress bar.
  this : assert(value >= 0 && value <= 1, 'value must be between 0 and 1');

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) => LinearProgressIndicator(
    key: widgetKey,
    value: value,
    color: materialProgressBarData.color ?? color,
    minHeight: materialProgressBarData.height ?? height,
    semanticsLabel: semanticsLabel,
    semanticsValue: semanticsValue,
    backgroundColor: materialProgressBarData.backgroundColor,
    valueColor: materialProgressBarData.valueColor,
    borderRadius: materialProgressBarData.borderRadius,
    stopIndicatorColor: materialProgressBarData.stopIndicatorColor,
    stopIndicatorRadius: materialProgressBarData.stopIndicatorRadius,
    trackGap: materialProgressBarData.trackGap,
  );

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) => Semantics(
    // cupertino_ui's bar sets none of these. The role needs its range, but iOS doesn't read that out,
    // so the percent goes in the value too.
    label: semanticsLabel,
    value: semanticsValue ?? '${(value * 100).round()}%',
    minValue: '0',
    maxValue: '100',
    role: SemanticsRole.progressBar,
    child: CupertinoLinearActivityIndicator(
      key: widgetKey,
      progress: value,
      height: cupertinoProgressBarData.height ?? height ?? kDefaultCupertinoProgressBarHeight,
      color: cupertinoProgressBarData.color ?? color,
    ),
  );
}
