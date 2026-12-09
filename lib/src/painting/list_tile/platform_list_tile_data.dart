// Multiple data classes in one file. Private base + per-platform records.
// ignore_for_file: prefer-match-file-name

/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
/// @docImport 'package:material_ui/material_ui.dart';
/// @docImport '/src/painting/list_tile/platform_list_tile.dart';
library;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show ListTileStyle, ListTileTitleAlignment, VisualDensity;

/// Default value for [MaterialListTileData.autofocus].
const kDefaultListTileAutofocus = false;

/// Default value for [MaterialListTileData.selected].
const kDefaultListTileSelected = false;

/// Leading size for the base Cupertino [PlatformListTile], used when `leadingWidth` is `null`.
///
/// Mirrors Flutter's private `_kLeadingSize`. Recheck on SDK bumps, nothing warns us when it moves.
const kDefaultCupertinoListTileLeadingSize = 28.0;

/// Leading-to-title gap for the base Cupertino [PlatformListTile].
///
/// Mirrors Flutter's private `_kLeadingToTitle`. Recheck on SDK bumps.
const kDefaultCupertinoListTileLeadingToTitle = 16.0;

/// Leading size for the notched Cupertino [PlatformListTile] ([CupertinoListTile.notched]).
///
/// Mirrors Flutter's private `_kNotchedLeadingSize`. Recheck on SDK bumps. Notched and base differ here,
/// and an older version of this package used base's numbers for both, quietly breaking the notched look.
const kDefaultCupertinoNotchedListTileLeadingSize = 30.0;

/// Leading-to-title gap for the notched Cupertino [PlatformListTile].
///
/// Mirrors Flutter's private `_kNotchedLeadingToTitle`. Recheck on SDK bumps.
const kDefaultCupertinoNotchedListTileLeadingToTitle = 12.0;

/// Shared-visual fields for [PlatformListTile], forwarded into both records via `super.x`. Private,
/// never exported. The names diverge across platforms, so see `APPENDIX.md#field-classification` and
/// `APPENDIX.md#cross-platform-field-mappings`.
abstract class const _PlatformListTileData({
  /// [ListTile.minLeadingWidth] on Material, [CupertinoListTile.leadingSize] on Cupertino, where it
  /// can't be null and the default depends on the variant.
  final double? leadingWidth,

  /// [ListTile.tileColor] on Material, [CupertinoListTile.backgroundColor] on Cupertino.
  final Color? color,

  /// [ListTile.contentPadding] on Material, [CupertinoListTile.padding] on Cupertino.
  final EdgeInsetsGeometry? padding,
});

/// Material-side settings for [PlatformListTile], passed as `materialListTileData`. The inherited shared-visual
/// fields override the widget's flat ones on this branch, and everything declared here has no Cupertino
/// counterpart at all.
final class const MaterialListTileData({
  super.leadingWidth,
  super.color,
  super.padding,

  /// {@macro material_ui.inkwell.statesController}
  final WidgetStatesController? statesController,

  /// Forwards to [ListTile.mouseCursor].
  final MouseCursor? mouseCursor,

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus = kDefaultListTileAutofocus,

  /// Haptic feedback on tap.
  final bool? enableFeedback,

  /// Forwards to [ListTile.focusColor].
  final Color? focusColor,

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode,

  /// Measured from the leading content's edge. [CupertinoListTileData.leadingToTitle] looks like the
  /// same thing but measures from the leading edge and defaults per variant, so the 2 stay separate.
  /// See `APPENDIX.md#field-classification`.
  final double? horizontalTitleGap,

  /// Forwards to [ListTile.hoverColor].
  final Color? hoverColor,

  /// Colours the leading and trailing icons.
  final Color? iconColor,

  /// Forwards to [ListTile.isThreeLine].
  final bool? isThreeLine,

  /// Forwards to [ListTile.leadingAndTrailingTextStyle].
  final TextStyle? leadingAndTrailingTextStyle,

  /// {@macro material_ui.ListTile.minTileHeight}
  final double? minTileHeight,

  /// {@macro material_ui.ListTile.minVerticalPadding}
  final double? minVerticalPadding,

  /// {@macro cupertino_ui.inkwell.onFocusChange}
  final ValueChanged<bool>? onFocusChange,

  /// Forwards to [ListTile.onLongPress].
  final VoidCallback? onLongPress,

  /// Forwards to [ListTile.selected].
  final bool selected = kDefaultListTileSelected,

  /// Colours the selected tile's text and icons. [selectedTileColor] does its background.
  final Color? selectedColor,

  /// Forwards to [ListTile.selectedTileColor].
  final Color? selectedTileColor,

  /// Forwards to [ListTile.shape].
  final ShapeBorder? shape,

  /// Colours the ink splash.
  final Color? splashColor,

  /// Material's text styling preset.
  final ListTileStyle? style,

  /// Forwards to [ListTile.subtitleTextStyle].
  final TextStyle? subtitleTextStyle,

  /// Forwards to [ListTile.textColor].
  final Color? textColor,

  /// Left out, upstream reads `ListTileTheme`.
  final ListTileTitleAlignment? titleAlignment,

  /// Forwards to [ListTile.titleTextStyle].
  final TextStyle? titleTextStyle,

  /// Forwards to [ListTile.visualDensity].
  final VisualDensity? visualDensity,
}) extends _PlatformListTileData {
  /// Creates Material-side settings for [PlatformListTile].
  this;
}

/// Cupertino-side settings for [PlatformListTile], passed as `cupertinoListTileData`. The inherited
/// shared-visual fields override the widget's flat ones on this branch, and everything declared here
/// has no Material counterpart at all.
///
/// [isNotched] lives here rather than as a `.notched()` constructor on the widget, since Material renders
/// the same either way and a named constructor would imply the choice means something on both platforms.
final class const CupertinoListTileData({
  super.leadingWidth,
  super.color,
  super.padding,

  /// An extra widget in the trailing area. Material's tile has no such slot.
  final Widget? additionalInfo,

  /// Background colour while a tap is in flight.
  final Color? backgroundColorActivated,

  /// Measured from the leading edge, unlike [MaterialListTileData.horizontalTitleGap]. Leave it `null`
  /// and [isNotched] picks between [kDefaultCupertinoListTileLeadingToTitle] and [kDefaultCupertinoNotchedListTileLeadingToTitle]
  /// at build time.
  final double? leadingToTitle,

  /// Renders [CupertinoListTile.notched] instead of the plain [CupertinoListTile], which mostly changes
  /// the default geometry.
  final bool isNotched = false,
}) extends _PlatformListTileData {
  /// Creates Cupertino-side settings for [PlatformListTile].
  this;
}
