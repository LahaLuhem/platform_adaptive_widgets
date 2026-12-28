/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
/// @docImport 'package:material_ui/material_ui.dart';
/// @docImport '/src/painting/progress_indicator/platform_progress_indicator.dart';
library;

import 'package:flutter/widgets.dart';

/// Default value for [CupertinoProgressIndicatorData.animating].
const kDefaultProgressIndicatorAnimating = true;

/// Default value for [CupertinoProgressIndicatorData.radius].
const kDefaultProgressIndicatorRadius = 10.0;

/// What both records take, by `APPENDIX.md#field-classification`.
abstract class const _PlatformProgressIndicatorData({
  /// {@macro material_ui.progress_indicator.ProgressIndicator.color}
  ///
  /// On Cupertino, forwards to [CupertinoActivityIndicator.color].
  final Color? color,
});

/// [PlatformProgressIndicator]'s settings for Material only. They win over the widget's own.
// Named after what it configures, like every data file.
// ignore: prefer-match-file-name
final class const MaterialProgressIndicatorData({
  super.color,

  /// Fills the track behind the ring.
  final Color? backgroundColor,

  /// Animates the ring's own colour, overriding [color] while it runs.
  final Animation<Color?>? valueColor,

  /// Forwards to [CircularProgressIndicator.strokeWidth].
  final double? strokeWidth,

  /// Whether the stroke sits inside, outside or centred on the indicator's edge.
  final double? strokeAlign,

  /// Rounds or squares off the ends of the stroke.
  final StrokeCap? strokeCap,

  /// Forwards to [CircularProgressIndicator.constraints].
  final BoxConstraints? constraints,

  /// Space between the filled part and the track behind it.
  final double? trackGap,

  /// Forwards to [CircularProgressIndicator.padding].
  final EdgeInsetsGeometry? padding,

  /// Drives the animation yourself instead of letting it run free.
  final AnimationController? controller,
}) extends _PlatformProgressIndicatorData {
  /// Creates Material-side settings for [PlatformProgressIndicator].
  this;
}

/// [PlatformProgressIndicator]'s settings for Cupertino only. They win over the widget's own.
final class const CupertinoProgressIndicatorData({
  super.color,

  /// Freezes the spinner mid-turn when off. Material's has no such switch.
  final bool animating = kDefaultProgressIndicatorAnimating,

  /// Forwards to [CupertinoActivityIndicator.radius].
  final double radius = kDefaultProgressIndicatorRadius,
}) extends _PlatformProgressIndicatorData {
  /// Creates Cupertino-side settings for [PlatformProgressIndicator].
  this;
}
