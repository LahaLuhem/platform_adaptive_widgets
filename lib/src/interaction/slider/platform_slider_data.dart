/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
/// @docImport 'package:material_ui/material_ui.dart';
/// @docImport '/src/interaction/slider/platform_slider.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoColors;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show SemanticFormatterCallback, ShowValueIndicator, SliderInteraction;

/// Default value for [MaterialSliderData.autofocus].
const kDefaultSliderAutofocus = false;

/// Thumb colour the Cupertino branch falls back to.
///
/// `CupertinoSlider.thumbColor` can't be null and hard-codes this value, without exposing a constant
/// for it, so we keep our own copy.
const kDefaultCupertinoSliderThumbColor = CupertinoColors.white;

/// What both records take, by `APPENDIX.md#field-classification`.
abstract class const _PlatformSliderData({
  /// Colours the filled part of the track, not the thumb.
  final Color? activeColor,

  /// [Slider.thumbColor] on Material falls through to the theme when `null`. [CupertinoSlider.thumbColor]
  /// can't be null, so Cupertino swaps in [kDefaultCupertinoSliderThumbColor]. See `APPENDIX.md#cross-platform-field-mappings`.
  final Color? thumbColor,
});

/// [PlatformSlider]'s settings for Material only. They win over the widget's own.
// Named after what it configures, like every data file.
// ignore: prefer-match-file-name
final class const MaterialSliderData({
  super.activeColor,
  super.thumbColor,

  /// A second track drawn behind the first, for things like buffered progress.
  final double? secondaryTrackValue,

  /// Shown above the thumb while dragging.
  final String? label,

  /// Colours the unfilled part of the track.
  final Color? inactiveColor,

  /// Forwards to [Slider.secondaryActiveColor].
  final Color? secondaryActiveColor,

  /// Forwards to [Slider.overlayColor].
  final WidgetStateProperty<Color?>? overlayColor,

  /// Forwards to [Slider.mouseCursor].
  final MouseCursor? mouseCursor,

  /// Rewrites the value screen readers announce.
  final SemanticFormatterCallback? semanticFormatterCallback,

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode,

  /// {@macro flutter.widgets.Focus.autofocus}
  final bool autofocus = kDefaultSliderAutofocus,

  /// Whether the slider takes drags, taps, or both.
  final SliderInteraction? allowedInteraction,

  /// Forwards to [Slider.padding].
  final EdgeInsetsGeometry? padding,

  /// When the [label] above the thumb shows up. `null` leaves it to the theme.
  final ShowValueIndicator? showValueIndicator,
}) extends _PlatformSliderData {
  /// Creates Material-side settings for [PlatformSlider].
  this;
}

/// [PlatformSlider]'s settings for Cupertino only. They win over the widget's own.
final class const CupertinoSliderData({super.activeColor, super.thumbColor})
    extends _PlatformSliderData {
  /// Creates Cupertino-side settings for [PlatformSlider].
  this;
}
