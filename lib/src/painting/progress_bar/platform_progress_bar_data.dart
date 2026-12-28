/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
/// @docImport 'package:material_ui/material_ui.dart';
/// @docImport '/src/painting/progress_bar/platform_progress_bar.dart';
library;

import 'package:flutter/widgets.dart';

/// Height of the Cupertino bar, used when `height` is `null`. Matches upstream
/// `CupertinoLinearActivityIndicator`'s default.
const kDefaultCupertinoProgressBarHeight = 4.5;

/// What both records take, by `APPENDIX.md#field-classification` and `#cross-platform-field-mappings`.
abstract class const _PlatformProgressBarData({
  /// {@macro material_ui.progress_indicator.ProgressIndicator.color}
  ///
  /// On Cupertino, forwards to [CupertinoLinearActivityIndicator.color].
  final Color? color,

  /// [LinearProgressIndicator.minHeight] on Material, [CupertinoLinearActivityIndicator.height] on
  /// Cupertino, where it can't be null.
  final double? height,
});

/// [PlatformProgressBar]'s settings for Material only. They win over the widget's own.
// Named after what it configures, like every data file.
// ignore: prefer-match-file-name
final class const MaterialProgressBarData({
  super.color,
  super.height,

  /// Fills the track behind the bar.
  final Color? backgroundColor,

  /// Animates the bar's own colour, overriding [color] while it runs.
  final Animation<Color?>? valueColor,

  /// Forwards to [LinearProgressIndicator.borderRadius].
  final BorderRadiusGeometry? borderRadius,

  /// The dot at the end of the track, which M3 wants when the track is hard to see.
  final Color? stopIndicatorColor,

  /// Forwards to [LinearProgressIndicator.stopIndicatorRadius].
  final double? stopIndicatorRadius,

  /// Space between the filled part and the track behind it.
  final double? trackGap,
}) extends _PlatformProgressBarData {
  /// Creates Material-side settings for [PlatformProgressBar].
  this;
}

/// [PlatformProgressBar]'s settings for Cupertino only. They win over the widget's own.
final class const CupertinoProgressBarData({super.color, super.height})
    extends _PlatformProgressBarData {
  /// Creates Cupertino-side settings for [PlatformProgressBar].
  this;
}
