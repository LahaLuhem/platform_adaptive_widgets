/// @docImport 'package:material_ui/material_ui.dart';
/// @docImport '/src/interaction/scrollbar/platform_scrollbar.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoScrollbar;
import 'package:flutter/widgets.dart';

/// The default for [CupertinoScrollbarData.mainAxisMargin], copied since upstream keeps this one private.
const kDefaultCupertinoScrollbarMainAxisMargin = 3.0;

/// What both records take, by `APPENDIX.md#field-classification`.
abstract class const _PlatformScrollbarData({
  /// Forwards to [Scrollbar.thickness] on Material and [RawScrollbar.thickness] on Cupertino, where a
  /// drag takes [CupertinoScrollbarData.thicknessWhileDragging] instead.
  final double? thickness,

  /// Forwards to [Scrollbar.radius] on Material and [RawScrollbar.radius] on Cupertino, where a drag
  /// takes [CupertinoScrollbarData.radiusWhileDragging] instead.
  final Radius? radius,

  /// {@macro flutter.widgets.Scrollbar.scrollbarOrientation}
  final ScrollbarOrientation? scrollbarOrientation,
});

/// [PlatformScrollbar]'s settings for Material only. They win over the widget's own.
// Named after what it configures, like every data file.
// ignore: prefer-match-file-name
final class const MaterialScrollbarData({
  super.thickness,
  super.radius,
  super.scrollbarOrientation,

  /// {@macro flutter.widgets.Scrollbar.trackVisibility}
  final bool? trackVisibility,

  /// {@macro flutter.widgets.Scrollbar.interactive}
  final bool? interactive,
}) extends _PlatformScrollbarData {
  /// Creates Material-side settings for [PlatformScrollbar].
  this;
}

/// [PlatformScrollbar]'s settings for Cupertino only. They win over the widget's own.
final class const CupertinoScrollbarData({
  super.thickness,
  super.radius,
  super.scrollbarOrientation,

  /// Forwards to [CupertinoScrollbar.thicknessWhileDragging].
  final double thicknessWhileDragging = CupertinoScrollbar.defaultThicknessWhileDragging,

  /// Forwards to [CupertinoScrollbar.radiusWhileDragging].
  final Radius radiusWhileDragging = CupertinoScrollbar.defaultRadiusWhileDragging,

  /// Forwards to [RawScrollbar.mainAxisMargin].
  final double mainAxisMargin = kDefaultCupertinoScrollbarMainAxisMargin,
}) extends _PlatformScrollbarData {
  /// Creates Cupertino-side settings for [PlatformScrollbar].
  this;
}
