import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoScrollbar;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Scrollbar;

import '/src/foundation/platform_widget_base.dart';
import '/src/interaction/scrollbar/platform_scrollbar_data.dart';

/// [Scrollbar] on Material, [CupertinoScrollbar] on Cupertino.
///
/// Wraps a [child] scroll view and rides its [ScrollController]. Per-platform tuning lives in [materialScrollbarData]
/// / [cupertinoScrollbarData]. See `APPENDIX.md#field-classification`.
///
/// Guidelines: [HIG scroll views](https://developer.apple.com/design/human-interface-guidelines/scroll-views#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/interaction/scrollbar/platform_scrollbar_snippet.dart#platform_scrollbar}
class const PlatformScrollbar({
  required super.child,

  /// {@macro flutter.widgets.Scrollbar.controller}
  ///
  /// On Material, forwards to [Scrollbar.controller].
  final ScrollController? controller,

  /// Pins the thumb on screen. Left out, it fades away like the platform normally does.
  final bool? thumbVisibility,

  /// Which scroll notifications the bar reacts to. Left out, each platform brings its own rule.
  final ScrollNotificationPredicate? notificationPredicate,

  /// Forwards to [Scrollbar.thickness] on Material and [RawScrollbar.thickness] on Cupertino, where a
  /// drag takes [CupertinoScrollbarData.thicknessWhileDragging] instead.
  final double? thickness,

  /// Rounds the thumb's ends.
  final Radius? radius,

  /// {@macro flutter.widgets.Scrollbar.scrollbarOrientation}
  final ScrollbarOrientation? scrollbarOrientation,

  /// Material-branch overrides, plus the knobs Cupertino has no answer for.
  final MaterialScrollbarData materialScrollbarData = const MaterialScrollbarData(),

  /// Cupertino-branch overrides, plus the knobs Material has no answer for.
  final CupertinoScrollbarData cupertinoScrollbarData = const CupertinoScrollbarData(),
  super.widgetKey,
  super.key,
}) extends PlatformWidgetKeyedBuilderBase {
  /// Creates a platform-adaptive scrollbar.
  this;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) => Scrollbar(
    key: widgetKey,
    controller: controller,
    thumbVisibility: thumbVisibility,
    notificationPredicate: notificationPredicate,
    thickness: materialScrollbarData.thickness ?? thickness,
    radius: materialScrollbarData.radius ?? radius,
    scrollbarOrientation: materialScrollbarData.scrollbarOrientation ?? scrollbarOrientation,
    trackVisibility: materialScrollbarData.trackVisibility,
    interactive: materialScrollbarData.interactive,
    child: child,
  );

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) => CupertinoScrollbar(
    key: widgetKey,
    controller: controller,
    thumbVisibility: thumbVisibility,
    notificationPredicate: notificationPredicate,
    thickness: cupertinoScrollbarData.thickness ?? thickness ?? CupertinoScrollbar.defaultThickness,
    radius: cupertinoScrollbarData.radius ?? radius ?? CupertinoScrollbar.defaultRadius,
    scrollbarOrientation: cupertinoScrollbarData.scrollbarOrientation ?? scrollbarOrientation,
    thicknessWhileDragging: cupertinoScrollbarData.thicknessWhileDragging,
    radiusWhileDragging: cupertinoScrollbarData.radiusWhileDragging,
    mainAxisMargin: cupertinoScrollbarData.mainAxisMargin,
    child: child,
  );
}
