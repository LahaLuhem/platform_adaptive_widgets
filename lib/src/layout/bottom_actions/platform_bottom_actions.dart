/// @docImport '/src/interaction/action_tile/platform_action_tile.dart';
/// @docImport '/src/layout/app_bar/platform_app_bar.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoActivityIndicator, CupertinoButtonSize;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ModalBottomSheetRoute;
import 'package:smooth_sheets/smooth_sheets.dart' show ModalSheetRoute;

import '/src/foundation/platform_widget_base.dart';
import '/src/interaction/button/platform_button.dart';
import '/src/interaction/button/platform_button_data.dart';
import '/src/interaction/button/platform_button_emphasis.dart';
import '/src/layout/bottom_actions/platform_bottom_action.dart';
import '/src/layout/internal/action_base.dart';
import '/src/layout/internal/cupertino_held_input.dart';
import '/src/layout/internal/debounced_action.dart';
import '/src/utils/design_language.dart';

/// Pins a way on, like Continue, under the content above it, with a 2nd one like Not Now if there is
/// one. For the body of a sheet or a page. It stays put as the content scrolls, and rises with the
/// keyboard.
///
/// Other actions go elsewhere:
///
/// - Finishing the screen, like Save: [PlatformAppBar.primaryAction]. Don't repeat it here.
/// - Backing out, like Cancel: nowhere, since a sheet's bar adds its own.
/// - Acting on the thing shown, like Delete Contact: [PlatformActionTile].
///
/// Guidelines: [M3 side sheets](https://m3.material.io/components/side-sheets/guidelines),
/// [M3 buttons](https://m3.material.io/components/buttons/guidelines),
/// [HIG buttons](https://developer.apple.com/design/human-interface-guidelines/buttons#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/layout/bottom_actions/platform_bottom_actions.dart#platform_bottom_actions}
class const PlatformBottomActions({
  /// The way on, filled on both. It leads: on top on Cupertino, at the start on Material.
  required final PlatformBottomAction primaryAction,

  /// What the buttons sit under. It scrolls by itself, so put this around the scroll view, not in it.
  required super.child,

  /// The other way on, outlined on Material and grey on Cupertino.
  final PlatformBottomAction? secondaryAction,
  super.key,
}) extends PlatformWidgetBuilderBase {
  // M3's side sheet.
  static const _materialMargin = EdgeInsets.fromLTRB(24, 16, 24, 24);
  // SwiftUI's gap above, and its margin elsewhere.
  static const _cupertinoMargin = EdgeInsets.fromLTRB(16, 8, 16, 16);
  static const _spacing = 8.0;

  /// Pins 1 or 2 buttons under [child].
  this;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) => _PinnedLayout(
    this,
    isHugging: ModalRoute.of(context) is ModalBottomSheetRoute,
    margin: _materialMargin,
    arrange: (buttons) => Align(
      alignment: AlignmentDirectional.centerStart,
      heightFactor: 1,
      // Stacks them when they don't fit side by side.
      child: OverflowBar(spacing: _spacing, overflowSpacing: _spacing, children: buttons),
    ),
  );

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) => _PinnedLayout(
    this,
    isHugging: ModalRoute.of(context) is ModalSheetRoute,
    margin: _cupertinoMargin,
    arrange: (buttons) => Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      spacing: _spacing,
      children: buttons,
    ),
  );
}

class const _PinnedLayout(
  final PlatformBottomActions actions, {
  // A sheet as tall as its content stays that way. Anything else gets filled.
  required final bool isHugging,
  required final EdgeInsets margin,
  required final Widget Function(List<Widget> buttons) arrange,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      assert(
        constraints.hasBoundedHeight,
        'Put PlatformBottomActions around the scroll view, not in it, or its buttons scroll away.',
      );

      return Column(
        mainAxisSize: isHugging ? .min : .max,
        crossAxisAlignment: .stretch,
        children: [
          Flexible(
            fit: isHugging ? .loose : .tight,
            // The buttons clear the bottom bar, so a list above them needn't.
            child: MediaQuery.removePadding(
              context: context,
              removeBottom: true,
              child: actions.child,
            ),
          ),
          SafeArea(
            top: false,
            minimum: margin,
            child: arrange([
              _BottomButton(actions.primaryAction, emphasis: .high),
              if (actions.secondaryAction case final secondary?)
                _BottomButton(secondary, emphasis: .mediumNeutral),
            ]),
          ),
        ],
      );
    },
  );
}

class const _BottomButton(
  final PlatformBottomAction action, {
  required final PlatformButtonEmphasis emphasis,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => switch (action) {
    PlainBottomAction(:final onPressed) => _HeldButton(
      action,
      emphasis: emphasis,
      onPressed: tapFor(action, onPressed),
      child: Text(action.label),
    ),
    DebouncedBottomAction(:final onPressed) => DebouncedAction(
      action: action,
      work: onPressed,
      transitionBuilder: null,
      buttonBuilder: (onPressed, swap) => _HeldButton(
        action,
        emphasis: emphasis,
        onPressed: onPressed,
        isBusy: swap.isBusy,
        child: ActionSwapContent(
          Text(action.label),
          // Built only here, so an app with no debounced action ships no spinner.
          spinner: !swap.hasSpinner ? null : const _Spinner(),
          swap: swap,
          semanticLabel: action.label,
        ),
      ),
    ),
  };
}

class const _HeldButton(
  final PlatformBottomAction action, {
  required final PlatformButtonEmphasis emphasis,
  required final VoidCallback? onPressed,
  required final Widget child,
  final bool isBusy = false,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => CupertinoHeldInput(
    // Material keeps its button on and answers a tap instead, so it has nothing to hold.
    requiredInput: switch (designLanguage) {
      .material => null,
      .cupertino => action.requiredInput,
    },
    onPressed: onPressed,
    child: child,
    builder: (onPressed, childWidget) => Semantics(
      button: isBusy ? true : null,
      enabled: isBusy ? false : null,
      label: isBusy ? action.label : null,
      excludeSemantics: isBusy,
      child: IgnorePointer(
        ignoring: isBusy,
        child: PlatformButton(
          emphasis: emphasis,
          // On while busy, since a disabled button would turn grey.
          isEnabled: isBusy || onPressed != null,
          onPressed: () => onPressed?.call(),
          // As SwiftUI's own full-width buttons.
          cupertinoButtonData: const CupertinoButtonData(sizeStyle: CupertinoButtonSize.large),
          child: childWidget,
        ),
      ),
    ),
  );
}

class const _Spinner() extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final labelColour = DefaultTextStyle.of(context).style.color;

    return switch (designLanguage) {
      .material => MaterialActionSpinner(color: labelColour),
      .cupertino => CupertinoActivityIndicator(color: labelColour),
    };
  }
}
