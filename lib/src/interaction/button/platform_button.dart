// `this._child` would leak the underscore into the public parameter name, so the slot fields are
// assigned in the initializer list instead.
// ignore_for_file: prefer_initializing_formals

/// @docImport '/src/interaction/action_tile/platform_action_tile.dart';
/// @docImport '/src/interaction/form_section/platform_form_section.dart';
/// @docImport '/src/layout/app_bar/platform_bar_action.dart';
/// @docImport '/src/layout/bottom_actions/platform_bottom_actions.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoButton, CupertinoColors, CupertinoTheme;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show ButtonStyle, FilledButton, IconButton, OutlinedButton, TextButton, Theme;

import '/src/dialogs/platform_action_kind.dart';
import '/src/foundation/platform_widget_base.dart';
import '/src/interaction/button/platform_button_data.dart';
import '/src/interaction/button/platform_button_emphasis.dart';
import '/src/interaction/internal/disabled_semantics.dart';
import '/src/interaction/internal/enabled_scope.dart';
import '/src/interaction/internal/material_destructive_tier.dart';

/// One of Material's buttons or one of Cupertino's, at the rank [emphasis] asks for. In a [PlatformFormSection],
/// use a [PlatformActionTile]. To keep one at the bottom, use [PlatformBottomActions].
///
/// 3 shapes to build one. [PlatformButton.new] takes a free-form `child`. [PlatformButton.icon] takes
/// an icon and a label, which Material renders through each button's icon factory and Cupertino,
/// having none, renders as a [Row] spaced by [kDefaultButtonIconLabelGap]. [PlatformButton.iconOnly]
/// takes just an icon, and a label for screen readers and Material's tooltip.
///
/// Per-platform tuning lives in [materialButtonData] / [cupertinoButtonData]. See `APPENDIX.md#field-classification`.
///
/// Guidelines: [M3 buttons](https://m3.material.io/components/buttons/guidelines),
/// [HIG buttons](https://developer.apple.com/design/human-interface-guidelines/buttons#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/interaction/button/platform_button.dart#platform_button}
///
/// With an icon:
/// {@example /example/lib/snippets/interaction/button/platform_button.dart#platform_button_icon}
///
/// Icon only:
/// {@example /example/lib/snippets/interaction/button/platform_button.dart#platform_button_icon_only}
class PlatformButton extends PlatformWidgetKeyedBase {
  /// Stays required and non-null even for a disabled button. That's [isEnabled]'s job, not a null callback's.
  /// See `APPENDIX.md#callback-nullability`.
  final VoidCallback onPressed;

  /// Optional long-press callback. An icon-only button has none, since Material's tooltip takes the
  /// long press.
  final VoidCallback? onLongPress;

  /// The way to disable a button, passing both branches a `null` callback for their standard disabled
  /// look.
  final bool isEnabled;

  /// Focus node for the button.
  final FocusNode? focusNode;

  /// Whether the button grabs focus when mounted.
  final bool autofocus;

  /// Fires on focus gained and lost. An icon-only button has none, since Material's icon button takes
  /// no such callback.
  final ValueChanged<bool>? onFocusChange;

  /// How much attention the button asks for, the same on both platforms.
  final PlatformButtonEmphasis emphasis;

  /// What the action does. A delete or a discard turns red: Cupertino's accent becomes system red, as
  /// SwiftUI draws a destructive button, and Material takes M3's error colours.
  final PlatformActionKind actionKind;

  /// Material-branch overrides, plus the knobs Cupertino has no answer for.
  final MaterialButtonData materialButtonData;

  /// Cupertino-branch overrides, plus the knobs Material has no answer for.
  final CupertinoButtonData cupertinoButtonData;

  // Content slots, filled by the constructor that ran, which also sets `_shape`: `_child` alone,
  // `_icon` with `_label`, or `_icon` with `_iconOnlyLabel`.
  final _Shape _shape;
  final Widget? _child;
  final Widget? _icon;
  final Widget? _label;
  final String? _iconOnlyLabel;

  /// Creates a button around a free-form [child].
  const new({
    required this.onPressed,
    required this.emphasis,
    required Widget child,
    this.actionKind = .normal,
    this.onLongPress,
    this.isEnabled = true,
    this.focusNode,
    this.autofocus = false,
    this.onFocusChange,
    this.materialButtonData = const MaterialButtonData(),
    this.cupertinoButtonData = const CupertinoButtonData(),
    super.widgetKey,
    super.key,
  }) : _shape = .child,
       _child = child,
       _icon = null,
       _label = null,
       _iconOnlyLabel = null;

  /// Creates a button holding an icon before a label, which Material renders through its button's
  /// icon factory and Cupertino, having none, renders as a [Row]. In a right-to-left language the
  /// icon sits right of the label, as both platforms draw it.
  const new icon({
    required this.onPressed,
    required this.emphasis,
    required Widget icon,
    required Widget label,
    this.actionKind = .normal,
    this.onLongPress,
    this.isEnabled = true,
    this.focusNode,
    this.autofocus = false,
    this.onFocusChange,
    this.materialButtonData = const MaterialButtonData(),
    this.cupertinoButtonData = const CupertinoButtonData(),
    super.widgetKey,
    super.key,
  }) : _shape = .iconAndLabel,
       _child = null,
       _icon = icon,
       _label = label,
       _iconOnlyLabel = null;

  /// Creates a button showing only [icon]. [label] names the action: Material shows it as a tooltip,
  /// and screen readers read it on both. In a bar, use a [PlatformBarAction], which fits the bar.
  const new iconOnly({
    required this.onPressed,
    required this.emphasis,
    required Widget icon,
    required String label,
    this.actionKind = .normal,
    this.isEnabled = true,
    this.focusNode,
    this.autofocus = false,
    this.materialButtonData = const MaterialButtonData(),
    this.cupertinoButtonData = const CupertinoButtonData(),
    super.widgetKey,
    super.key,
  }) : onLongPress = null,
       onFocusChange = null,
       _shape = .iconOnly,
       _child = null,
       _icon = icon,
       _label = null,
       _iconOnlyLabel = label;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) {
    final canPress = _canPress(context);
    final pressCallback = !canPress ? null : onPressed;
    final longPressCallback = !canPress ? null : onLongPress;
    final onHover = materialButtonData.onHover;
    final style = switch (actionKind) {
      .normal => materialButtonData.style,
      // A caller's own style wins, field by field.
      .delete || .discard => (materialButtonData.style ?? const ButtonStyle()).merge(
        switch (emphasis) {
          .high => MaterialDestructiveTier.filled,
          .medium => MaterialDestructiveTier.tonal,
          .mediumNeutral || .low => MaterialDestructiveTier.plain,
        }.buttonStyleOf(Theme.of(context).colorScheme),
      ),
    };

    return switch ((emphasis, _shape)) {
      (.high, .child) => FilledButton(
        key: widgetKey,
        onPressed: pressCallback,
        onLongPress: longPressCallback,
        onHover: onHover,
        onFocusChange: onFocusChange,
        style: style,
        focusNode: focusNode,
        autofocus: autofocus,
        clipBehavior: materialButtonData.clipBehavior ?? kDefaultMaterialButtonClipBehavior,
        statesController: materialButtonData.statesController,
        // No bang, since this one's `required super.child` is still nullable upstream. Same for
        // tonal and outlined. Only TextButton narrows it to non-null.
        child: _child,
      ),
      (.high, .iconAndLabel) => FilledButton.icon(
        key: widgetKey,
        onPressed: pressCallback,
        onLongPress: longPressCallback,
        onHover: onHover,
        onFocusChange: onFocusChange,
        style: style,
        focusNode: focusNode,
        autofocus: autofocus,
        clipBehavior: materialButtonData.clipBehavior ?? kDefaultMaterialButtonClipBehavior,
        statesController: materialButtonData.statesController,
        icon: _icon,
        label: _label!,
      ),
      (.high, .iconOnly) => IconButton.filled(
        key: widgetKey,
        onPressed: pressCallback,
        onHover: onHover,
        style: style,
        focusNode: focusNode,
        autofocus: autofocus,
        statesController: materialButtonData.statesController,
        tooltip: _iconOnlyLabel,
        icon: _icon!,
      ),
      (.medium, .child) => FilledButton.tonal(
        key: widgetKey,
        onPressed: pressCallback,
        onLongPress: longPressCallback,
        onHover: onHover,
        onFocusChange: onFocusChange,
        style: style,
        focusNode: focusNode,
        autofocus: autofocus,
        clipBehavior: materialButtonData.clipBehavior ?? kDefaultMaterialButtonClipBehavior,
        statesController: materialButtonData.statesController,
        child: _child,
      ),
      (.medium, .iconAndLabel) => FilledButton.tonalIcon(
        key: widgetKey,
        onPressed: pressCallback,
        onLongPress: longPressCallback,
        onHover: onHover,
        onFocusChange: onFocusChange,
        style: style,
        focusNode: focusNode,
        autofocus: autofocus,
        clipBehavior: materialButtonData.clipBehavior ?? kDefaultMaterialButtonClipBehavior,
        statesController: materialButtonData.statesController,
        icon: _icon,
        label: _label!,
      ),
      (.medium, .iconOnly) => IconButton.filledTonal(
        key: widgetKey,
        onPressed: pressCallback,
        onHover: onHover,
        style: style,
        focusNode: focusNode,
        autofocus: autofocus,
        statesController: materialButtonData.statesController,
        tooltip: _iconOnlyLabel,
        icon: _icon!,
      ),
      (.mediumNeutral, .child) => OutlinedButton(
        key: widgetKey,
        onPressed: pressCallback,
        onLongPress: longPressCallback,
        onHover: onHover,
        onFocusChange: onFocusChange,
        style: style,
        focusNode: focusNode,
        autofocus: autofocus,
        clipBehavior: materialButtonData.clipBehavior,
        statesController: materialButtonData.statesController,
        child: _child,
      ),
      (.mediumNeutral, .iconAndLabel) => OutlinedButton.icon(
        key: widgetKey,
        onPressed: pressCallback,
        onLongPress: longPressCallback,
        onHover: onHover,
        onFocusChange: onFocusChange,
        style: style,
        focusNode: focusNode,
        autofocus: autofocus,
        clipBehavior: materialButtonData.clipBehavior,
        statesController: materialButtonData.statesController,
        icon: _icon,
        label: _label!,
      ),
      (.mediumNeutral, .iconOnly) => IconButton.outlined(
        key: widgetKey,
        onPressed: pressCallback,
        onHover: onHover,
        style: style,
        focusNode: focusNode,
        autofocus: autofocus,
        statesController: materialButtonData.statesController,
        tooltip: _iconOnlyLabel,
        icon: _icon!,
      ),
      (.low, .child) => TextButton(
        key: widgetKey,
        onPressed: pressCallback,
        onLongPress: longPressCallback,
        onHover: onHover,
        onFocusChange: onFocusChange,
        style: style,
        focusNode: focusNode,
        autofocus: autofocus,
        clipBehavior: materialButtonData.clipBehavior,
        statesController: materialButtonData.statesController,
        isSemanticButton: materialButtonData.isSemanticButton,
        child: _child!,
      ),
      (.low, .iconAndLabel) => TextButton.icon(
        key: widgetKey,
        onPressed: pressCallback,
        onLongPress: longPressCallback,
        onHover: onHover,
        onFocusChange: onFocusChange,
        style: style,
        focusNode: focusNode,
        autofocus: autofocus,
        clipBehavior: materialButtonData.clipBehavior ?? kDefaultMaterialButtonClipBehavior,
        statesController: materialButtonData.statesController,
        icon: _icon,
        label: _label!,
      ),
      (.low, .iconOnly) => IconButton(
        key: widgetKey,
        onPressed: pressCallback,
        onHover: onHover,
        style: style,
        focusNode: focusNode,
        autofocus: autofocus,
        statesController: materialButtonData.statesController,
        tooltip: _iconOnlyLabel,
        icon: _icon!,
      ),
    };
  }

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) {
    final canPress = _canPress(context);
    final pressCallback = !canPress ? null : onPressed;
    final longPressCallback = !canPress ? null : onLongPress;
    final child = switch (_shape) {
      .child => _child!,
      // Cupertino has no icon factory, so the icon and the label share a Row.
      .iconAndLabel => Row(
        mainAxisSize: .min,
        spacing: kDefaultButtonIconLabelGap,
        children: [_icon!, _label!],
      ),
      // The label names it, in place of anything the icon says about itself.
      .iconOnly => Semantics(label: _iconOnlyLabel, excludeSemantics: true, child: _icon),
    };
    final sizeStyle = cupertinoButtonData.sizeStyle;
    final padding = cupertinoButtonData.padding;
    // cupertino_ui's recipe for iOS's gray button.
    final color =
        cupertinoButtonData.color ??
        (emphasis == .mediumNeutral ? CupertinoColors.systemGrey : null);
    final foregroundColor = cupertinoButtonData.foregroundColor;
    // cupertino_ui won't take a null here, so each constructor gets its own default back.
    final disabledColor =
        cupertinoButtonData.disabledColor ??
        switch (emphasis) {
          .low => CupertinoColors.quaternarySystemFill,
          .high || .medium || .mediumNeutral => CupertinoColors.tertiarySystemFill,
        };
    final minimumSize = cupertinoButtonData.minimumSize;
    final pressedOpacity = cupertinoButtonData.pressedOpacity;
    final borderRadius = cupertinoButtonData.borderRadius;
    final alignment = cupertinoButtonData.alignment;
    final focusColor = cupertinoButtonData.focusColor;
    final mouseCursor = cupertinoButtonData.mouseCursor;

    final button = switch (emphasis) {
      .high => CupertinoButton.filled(
        key: widgetKey,
        onPressed: pressCallback,
        onLongPress: longPressCallback,
        mouseCursor: mouseCursor,
        focusNode: focusNode,
        autofocus: autofocus,
        onFocusChange: onFocusChange,
        sizeStyle: sizeStyle,
        padding: padding,
        color: color,
        foregroundColor: foregroundColor,
        disabledColor: disabledColor,
        minimumSize: minimumSize,
        pressedOpacity: pressedOpacity,
        borderRadius: borderRadius,
        alignment: alignment,
        focusColor: focusColor,
        child: child,
      ),
      .medium || .mediumNeutral => CupertinoButton.tinted(
        key: widgetKey,
        onPressed: pressCallback,
        onLongPress: longPressCallback,
        mouseCursor: mouseCursor,
        focusNode: focusNode,
        autofocus: autofocus,
        onFocusChange: onFocusChange,
        sizeStyle: sizeStyle,
        padding: padding,
        color: color,
        foregroundColor: foregroundColor,
        disabledColor: disabledColor,
        minimumSize: minimumSize,
        pressedOpacity: pressedOpacity,
        borderRadius: borderRadius,
        alignment: alignment,
        focusColor: focusColor,
        child: child,
      ),
      .low => CupertinoButton(
        key: widgetKey,
        onPressed: pressCallback,
        onLongPress: longPressCallback,
        mouseCursor: mouseCursor,
        focusNode: focusNode,
        autofocus: autofocus,
        onFocusChange: onFocusChange,
        sizeStyle: sizeStyle,
        padding: padding,
        color: color,
        foregroundColor: foregroundColor,
        disabledColor: disabledColor,
        minimumSize: minimumSize,
        pressedOpacity: pressedOpacity,
        borderRadius: borderRadius,
        alignment: alignment,
        focusColor: focusColor,
        child: child,
      ),
    };

    return DisabledSemantics(
      isEnabled: canPress,
      child: switch (actionKind) {
        .normal => button,
        // A red accent turns exactly the parts that would wear the accent red, at every rank. A filled
        // one's label goes back to upstream's white, as SwiftUI draws it, whatever the app contrasts.
        .delete || .discard => CupertinoTheme(
          data: CupertinoTheme.of(context).copyWith(
            primaryColor: CupertinoColors.systemRed,
            primaryContrastingColor: CupertinoColors.white,
          ),
          child: button,
        ),
      },
    );
  }

  // A disabled field takes its buttons with it.
  bool _canPress(BuildContext context) => isEnabled && EnabledScope.of(context);
}

// Which constructor ran, and so which content slots are filled.
enum _Shape() {
  child,
  iconAndLabel,
  iconOnly,
}
