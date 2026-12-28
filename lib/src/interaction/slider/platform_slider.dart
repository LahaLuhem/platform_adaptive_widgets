import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSlider;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Slider;

import '/src/foundation/platform_widget_base.dart';
import '/src/interaction/internal/disabled_semantics.dart';
import '/src/interaction/slider/platform_slider_data.dart';

/// [Slider] on Material, [CupertinoSlider] on Cupertino.
///
/// Per-platform tuning lives in [materialSliderData] / [cupertinoSliderData]. See `APPENDIX.md#field-classification`,
/// and `APPENDIX.md#cross-platform-field-mappings` where the type underneath diverges, [thumbColor]
/// most of all.
///
/// Guidelines: [M3 sliders](https://m3.material.io/components/sliders/guidelines),
/// [HIG sliders](https://developer.apple.com/design/human-interface-guidelines/sliders#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/interaction/slider/platform_slider_snippet.dart#platform_slider}
class const PlatformSlider({
  /// Forwards to [Slider.value] on Material and [CupertinoSlider.value] on Cupertino.
  required final double value,

  /// Stays required and non-null even for a disabled slider. That's [isEnabled]'s job, not a null callback's.
  /// See `APPENDIX.md#callback-nullability`.
  required final ValueChanged<double> onChanged,

  /// The way to disable a slider.
  final bool isEnabled = true,

  /// Fires once as the drag begins, where [onChanged] fires all the way through it.
  final ValueChanged<double>? onChangeStart,

  /// Fires once as the drag ends.
  final ValueChanged<double>? onChangeEnd,

  /// Forwards to [Slider.min] on Material and [CupertinoSlider.min] on Cupertino.
  final double min = 0.0,

  /// Forwards to [Slider.max] on Material and [CupertinoSlider.max] on Cupertino.
  final double max = 1.0,

  /// Snaps the slider to this many steps instead of sliding freely.
  final int? divisions,

  /// Colours the filled part of the track, not the thumb.
  final Color? activeColor,

  /// [Slider.thumbColor] on Material falls through to the theme when `null`. [CupertinoSlider.thumbColor]
  /// can't be null, so Cupertino swaps in [kDefaultCupertinoSliderThumbColor]. See `APPENDIX.md#cross-platform-field-mappings`.
  final Color? thumbColor,

  /// Material-branch overrides, plus the knobs Cupertino has no answer for.
  final MaterialSliderData materialSliderData = const MaterialSliderData(),

  /// Cupertino-branch overrides. Thin, since [CupertinoSlider] has nothing of its own beyond the shared
  /// fields, but here so you can retune those on Cupertino alone.
  final CupertinoSliderData cupertinoSliderData = const CupertinoSliderData(),
  super.widgetKey,
  super.key,
}) extends PlatformWidgetKeyedBase {
  /// Creates a platform-adaptive slider. Disable it with [isEnabled] rather than a null callback.
  this;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) => Slider(
    key: widgetKey,
    value: value,
    onChanged: isEnabled ? onChanged : null,
    onChangeStart: onChangeStart,
    onChangeEnd: onChangeEnd,
    min: min,
    max: max,
    divisions: divisions,
    activeColor: materialSliderData.activeColor ?? activeColor,
    thumbColor: materialSliderData.thumbColor ?? thumbColor,
    secondaryTrackValue: materialSliderData.secondaryTrackValue,
    label: materialSliderData.label,
    inactiveColor: materialSliderData.inactiveColor,
    secondaryActiveColor: materialSliderData.secondaryActiveColor,
    overlayColor: materialSliderData.overlayColor,
    mouseCursor: materialSliderData.mouseCursor,
    semanticFormatterCallback: materialSliderData.semanticFormatterCallback,
    focusNode: materialSliderData.focusNode,
    autofocus: materialSliderData.autofocus,
    allowedInteraction: materialSliderData.allowedInteraction,
    padding: materialSliderData.padding,
    showValueIndicator: materialSliderData.showValueIndicator,
  );

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) => DisabledSemantics(
    isEnabled: isEnabled,
    child: CupertinoSlider(
      key: widgetKey,
      value: value,
      onChanged: isEnabled ? onChanged : null,
      onChangeStart: onChangeStart,
      onChangeEnd: onChangeEnd,
      min: min,
      max: max,
      divisions: divisions,
      activeColor: cupertinoSliderData.activeColor ?? activeColor,
      thumbColor: cupertinoSliderData.thumbColor ?? thumbColor ?? kDefaultCupertinoSliderThumbColor,
    ),
  );
}
