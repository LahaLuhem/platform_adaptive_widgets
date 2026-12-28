/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
/// @docImport 'package:material_ui/material_ui.dart';
/// @docImport '/src/interaction/switch/platform_switch.dart';
library;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show MaterialTapTargetSize;

/// What both records take, by `APPENDIX.md#field-classification`.
abstract class const _PlatformSwitchData({
  /// Cupertino calls this [CupertinoSwitch.thumbColor], which despite the plain name only covers the
  /// switched-on thumb. See `APPENDIX.md#cross-platform-field-mappings`.
  final Color? activeThumbColor,

  /// Forwards to [Switch.activeTrackColor] on Material and [CupertinoSwitch.activeTrackColor] on Cupertino.
  final Color? activeTrackColor,

  /// Forwards to [Switch.inactiveThumbColor] on Material and [CupertinoSwitch.inactiveThumbColor] on
  /// Cupertino.
  final Color? inactiveThumbColor,

  /// Forwards to [Switch.inactiveTrackColor] on Material and [CupertinoSwitch.inactiveTrackColor] on
  /// Cupertino.
  final Color? inactiveTrackColor,

  /// Forwards to [Switch.focusColor] on Material and [CupertinoSwitch.focusColor] on Cupertino.
  final Color? focusColor,

  /// {@macro cupertino_ui.switch.activeThumbImage}
  final ImageProvider? activeThumbImage,

  /// {@macro cupertino_ui.switch.onActiveThumbImageError}
  final ImageErrorListener? onActiveThumbImageError,

  /// {@macro cupertino_ui.switch.inactiveThumbImage}
  final ImageProvider? inactiveThumbImage,

  /// {@macro cupertino_ui.switch.onInactiveThumbImageError}
  final ImageErrorListener? onInactiveThumbImageError,

  /// Forwards to [Switch.trackOutlineColor] on Material and [CupertinoSwitch.trackOutlineColor] on Cupertino.
  final WidgetStateProperty<Color?>? trackOutlineColor,

  /// Forwards to [Switch.trackOutlineWidth] on Material and [CupertinoSwitch.trackOutlineWidth] on Cupertino.
  final WidgetStateProperty<double?>? trackOutlineWidth,

  /// Forwards to [Switch.thumbIcon] on Material and [CupertinoSwitch.thumbIcon] on Cupertino.
  final WidgetStateProperty<Icon?>? thumbIcon,

  /// Forwards to [Switch.mouseCursor] on Material and [CupertinoSwitch.mouseCursor] on Cupertino.
  final WidgetStateProperty<MouseCursor>? mouseCursor,
});

/// [PlatformSwitch]'s settings for Material only. They win over the widget's own.
// Named after what it configures, like every data file.
// ignore: prefer-match-file-name
final class const MaterialSwitchData({
  super.activeThumbColor,
  super.activeTrackColor,
  super.inactiveThumbColor,
  super.inactiveTrackColor,
  super.focusColor,
  super.activeThumbImage,
  super.onActiveThumbImageError,
  super.inactiveThumbImage,
  super.onInactiveThumbImageError,
  super.trackOutlineColor,
  super.trackOutlineWidth,
  super.thumbIcon,
  super.mouseCursor,

  /// The thumb across every state, where the inherited `activeThumbColor` only covers the on state.
  final WidgetStateProperty<Color?>? thumbColor,

  /// Forwards to [Switch.trackColor].
  final WidgetStateProperty<Color?>? trackColor,

  /// Forwards to [Switch.overlayColor].
  final WidgetStateProperty<Color?>? overlayColor,

  /// Forwards to [Switch.materialTapTargetSize].
  final MaterialTapTargetSize? materialTapTargetSize,

  /// Forwards to [Switch.hoverColor].
  final Color? hoverColor,

  /// Forwards to [Switch.splashRadius].
  final double? splashRadius,

  /// Forwards to [Switch.padding].
  final EdgeInsetsGeometry? padding,
}) extends _PlatformSwitchData {
  /// Creates Material-side settings for [PlatformSwitch].
  this;
}

/// [PlatformSwitch]'s settings for Cupertino only. They win over the widget's own.
final class const CupertinoSwitchData({
  super.activeThumbColor,
  super.activeTrackColor,
  super.inactiveThumbColor,
  super.inactiveTrackColor,
  super.focusColor,
  super.activeThumbImage,
  super.onActiveThumbImageError,
  super.inactiveThumbImage,
  super.onInactiveThumbImageError,
  super.trackOutlineColor,
  super.trackOutlineWidth,
  super.thumbIcon,
  super.mouseCursor,

  /// Takes colours from the ambient [CupertinoTheme] rather than the switch's own defaults.
  final bool? applyTheme,

  /// Colours the "on" accessibility label, which Cupertino only draws when the on/off labels setting
  /// is on.
  final Color? onLabelColor,

  /// Forwards to [CupertinoSwitch.offLabelColor].
  final Color? offLabelColor,
}) extends _PlatformSwitchData {
  /// Creates Cupertino-side settings for [PlatformSwitch].
  this;
}
