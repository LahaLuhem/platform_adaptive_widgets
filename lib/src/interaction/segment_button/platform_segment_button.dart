/// @docImport '/src/interaction/multi_select_list/platform_multi_select_list.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSlidingSegmentedControl;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ButtonSegment, SegmentedButton;

import '/src/foundation/platform_widget_base.dart';
import '/src/interaction/segment_button/platform_segment_button_data.dart';

const _kTooFewChoicesMessage =
    'Pass at least 2 choices. With 1 there is nothing to switch between.';

const _kSelectedMissingMessage = 'Pass one of the choices as selectedChoice, or null for none.';

/// [SegmentedButton] on Material, [CupertinoSlidingSegmentedControl] on Cupertino.
///
/// Per-platform tuning lives in [materialSegmentButtonData] / [cupertinoSegmentButtonData]. See `APPENDIX.md#field-classification`.
///
/// Picks 1 at a time, since Cupertino can't do more. For several, use [PlatformMultiSelectList].
///
/// {@macro platform_adaptive_widgets.disabled_focus_gaps}
///
/// Guidelines: [M3 segmented buttons](https://m3.material.io/components/segmented-buttons/guidelines),
/// [HIG segmented controls](https://developer.apple.com/design/human-interface-guidelines/segmented-controls#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/interaction/segment_button/platform_segment_button.dart#platform_segment_button}
class const PlatformSegmentButton<T extends Object>({
  /// Shown in the set's order. Needs at least 2.
  required final Set<T> choices,

  /// Usually a [Text] or an [Icon].
  required final Widget Function(T choice) segmentBuilder,

  /// One of [choices], or `null` for nothing selected, which on Material needs [MaterialSegmentButtonData.emptySelectionAllowed]
  /// or [SegmentedButton] trips an assert.
  required final T? selectedChoice,

  /// Stays required and non-null, since Cupertino won't construct without it. It can still hand you
  /// `null` when a Material tap clears the selection. See `APPENDIX.md#callback-nullability`.
  required final ValueChanged<T?> onSelectionChanged,

  /// Which segments can't be tapped. Pass every choice to disable the whole control.
  final Set<T> disabledChildren = kDefaultPlatformSegmentButtonDisabledChildren,

  /// Material-branch overrides, plus the knobs Cupertino has no answer for.
  final MaterialSegmentButtonData materialSegmentButtonData = const MaterialSegmentButtonData(),

  /// Cupertino-branch overrides, plus the knobs Material has no answer for.
  final CupertinoSegmentButtonData cupertinoSegmentButtonData = const CupertinoSegmentButtonData(),
  super.widgetKey,
  super.key,
}) extends PlatformWidgetKeyedBase {
  /// Creates a platform-adaptive segmented button.
  this;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) {
    _assertChoices();

    return SegmentedButton<T>(
      key: widgetKey,
      segments: [
        for (final choice in choices)
          ButtonSegment(
            value: choice,
            label: segmentBuilder(choice),
            enabled: !disabledChildren.contains(choice),
          ),
      ],
      selected: {?selectedChoice},
      onSelectionChanged: (set) => onSelectionChanged(set.firstOrNull),
      emptySelectionAllowed: materialSegmentButtonData.emptySelectionAllowed,
      expandedInsets: materialSegmentButtonData.expandedInsets,
      style: materialSegmentButtonData.style,
      showSelectedIcon: materialSegmentButtonData.showSelectedIcon,
      selectedIcon: materialSegmentButtonData.selectedIcon,
      direction: materialSegmentButtonData.direction,
    );
  }

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) {
    _assertChoices();

    return CupertinoSlidingSegmentedControl<T>(
      key: widgetKey,
      children: {
        for (final choice in choices)
          choice: Semantics(
            // Not "enabled" too, which would split every segment once upstream says it
            // (https://github.com/flutter/flutter/issues/195515).
            enabled: !disabledChildren.contains(choice) ? null : false,
            child: segmentBuilder(choice),
          ),
      },
      groupValue: selectedChoice,
      onValueChanged: onSelectionChanged,
      disabledChildren: disabledChildren,
      thumbColor: cupertinoSegmentButtonData.thumbColor,
      padding: cupertinoSegmentButtonData.padding,
      backgroundColor: cupertinoSegmentButtonData.backgroundColor,
      proportionalWidth: cupertinoSegmentButtonData.proportionalWidth,
      isMomentary: cupertinoSegmentButtonData.isMomentary,
    );
  }

  // Both looks reject these alike. Cupertino would assert anyway, and Material would draw them silently.
  void _assertChoices() {
    assert(choices.length >= 2, _kTooFewChoicesMessage);
    assert(selectedChoice == null || choices.contains(selectedChoice), _kSelectedMissingMessage);
  }
}
