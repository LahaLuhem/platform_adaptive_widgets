/// @docImport '/src/layout/bottom_actions/platform_bottom_actions.dart';
/// @docImport '/src/layout/scaffold/platform_scaffold.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoButton,
        CupertinoLocalizations,
        CupertinoNavigationBar,
        CupertinoSheetRoute,
        CupertinoTheme,
        ObstructingPreferredSizeWidget;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show
        AppBar,
        CloseButton,
        IconButton,
        IconButtonTheme,
        ModalBottomSheetRoute,
        TextButton,
        TextButtonTheme,
        Theme;

import '/src/interaction/internal/disabled_semantics.dart';
import '/src/layout/app_bar/platform_app_bar_data.dart';
import '/src/layout/app_bar/platform_bar_action.dart';
import '/src/layout/internal/action_base.dart';
import '/src/layout/internal/debounced_action.dart';
import '/src/layout/internal/held_input.dart';
import '/src/painting/internal/short_wait_spinner.dart';

// Fixed, unlike _keyOf's, since its label can change while it runs.
const _primaryActionKey = ValueKey(#primaryAction);

/// `AppBar` on Material, `CupertinoNavigationBar` on Cupertino.
///
/// [materialAppBarData] and [cupertinoNavigationBarData] tune one side, [backgroundColor] included,
/// since Cupertino bars are often translucent where Material's are opaque.
///
/// Not a widget itself, since a scaffold's bar slot wants a `PreferredSizeWidget`. [PlatformScaffold]
/// builds it.
///
/// Known gap: on Cupertino, a long title wraps and gets cut off
/// ([flutter/flutter#196774](https://github.com/flutter/flutter/issues/196774)). A `Text` with
/// `maxLines: 1` and `TextOverflow.ellipsis` avoids it.
///
/// Guidelines: [M3 app bars](https://m3.material.io/components/app-bars/guidelines),
/// [HIG toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars).
///
/// Example:
/// {@example /example/lib/snippets/layout/app_bar/platform_app_bar.dart#platform_app_bar}
class const PlatformAppBar({
  /// The bar's own key, since this isn't a widget.
  final Key? widgetKey,

  /// Material-branch overrides, plus the knobs Cupertino has no answer for.
  final MaterialAppBarData materialAppBarData = const MaterialAppBarData(),

  /// Cupertino-branch overrides, plus the knobs Material has no answer for.
  final CupertinoNavigationBarData cupertinoNavigationBarData = const CupertinoNavigationBarData(),

  /// Forwards to [AppBar.title] on Material. On Cupertino it's [CupertinoNavigationBar.middle], or [CupertinoNavigationBar.largeTitle]
  /// on a large bar.
  final Widget? title,

  /// Forwards to [AppBar.backgroundColor] on Material and [CupertinoNavigationBar.backgroundColor] on
  /// Cupertino.
  final Color? backgroundColor,

  /// Lets each bar add its own way out before the title: back, close or Cancel, or Material's drawer
  /// button. Either side's `leading` replaces it.
  final bool automaticallyImplyLeading = true,

  /// Each platform's own bar buttons, at the trailing edge. M3 asks for 2 at most on a phone, the HIG
  /// for few. `materialAppBarData.actions` or `cupertinoNavigationBarData.trailing` replace these and
  /// [primaryAction] on their side.
  final List<PlatformBarAction> actions = const [],

  /// The action that finishes the screen, like Done or Save. It goes last, and Cupertino sets its text
  /// semibold, as iOS does. One that moves on, like Continue, goes in a [PlatformBottomActions].
  final PlatformBarAction? primaryAction,

  /// Under the bar, usually tabs.
  final PreferredSizeWidget? bottom,
}) implements PlatformAppBarData {
  /// Creates a platform-adaptive app bar.
  this;

  @override
  PreferredSizeWidget materialBuilder(BuildContext context) {
    final primaryAction = this.primaryAction;

    return AppBar(
      key: widgetKey,
      leading:
          materialAppBarData.leading ??
          // AppBar swaps its back arrow for a close button only in a full-screen dialog.
          (automaticallyImplyLeading && ModalRoute.of(context) is ModalBottomSheetRoute
              ? const CloseButton()
              : null),
      title: title,
      backgroundColor: materialAppBarData.backgroundColor ?? backgroundColor,
      automaticallyImplyLeading: automaticallyImplyLeading,
      bottom: bottom,
      actions:
          materialAppBarData.actions ??
          [
            for (final action in actions) _MaterialBarAction(action, key: _keyOf(action)),
            if (primaryAction != null) _MaterialBarAction(primaryAction, key: _primaryActionKey),
          ],
      automaticallyImplyActions: materialAppBarData.automaticallyImplyActions,
      flexibleSpace: materialAppBarData.flexibleSpace,
      elevation: materialAppBarData.elevation,
      scrolledUnderElevation: materialAppBarData.scrolledUnderElevation,
      notificationPredicate: materialAppBarData.notificationPredicate,
      shadowColor: materialAppBarData.shadowColor,
      surfaceTintColor: materialAppBarData.surfaceTintColor,
      shape: materialAppBarData.shape,
      foregroundColor: materialAppBarData.foregroundColor,
      iconTheme: materialAppBarData.iconTheme,
      actionsIconTheme: materialAppBarData.actionsIconTheme,
      primary: materialAppBarData.primary,
      centerTitle: materialAppBarData.centerTitle,
      excludeHeaderSemantics: materialAppBarData.excludeHeaderSemantics,
      titleSpacing: materialAppBarData.titleSpacing,
      toolbarOpacity: materialAppBarData.toolbarOpacity,
      bottomOpacity: materialAppBarData.bottomOpacity,
      toolbarHeight: materialAppBarData.toolbarHeight,
      leadingWidth: materialAppBarData.leadingWidth,
      toolbarTextStyle: materialAppBarData.toolbarTextStyle,
      titleTextStyle: materialAppBarData.titleTextStyle,
      systemOverlayStyle: materialAppBarData.systemOverlayStyle,
      forceMaterialTransparency: materialAppBarData.forceMaterialTransparency,
      useDefaultSemanticsOrder: materialAppBarData.useDefaultSemanticsOrder,
      clipBehavior: materialAppBarData.clipBehavior,
      actionsPadding: materialAppBarData.actionsPadding,
      animateColor: materialAppBarData.animateColor,
    );
  }

  @override
  ObstructingPreferredSizeWidget cupertinoBuilder(BuildContext context) {
    final primaryAction = this.primaryAction;
    final resolvedBackgroundColor = cupertinoNavigationBarData.backgroundColor ?? backgroundColor;
    final automaticallyImplyMiddle = cupertinoNavigationBarData.automaticallyImplyMiddle;
    final automaticBackgroundVisibility = cupertinoNavigationBarData.automaticBackgroundVisibility;
    final enableBackgroundFilterBlur = cupertinoNavigationBarData.enableBackgroundFilterBlur;
    final transitionBetweenRoutes = cupertinoNavigationBarData.transitionBetweenRoutes;
    final heroTag = cupertinoNavigationBarData.heroTag;
    final leading =
        cupertinoNavigationBarData.leading ??
        // cupertino_ui gives a full-screen dialog's bar a Cancel, but leaves a sheet's empty.
        (automaticallyImplyLeading && ModalRoute.of(context) is CupertinoSheetRoute
            ? _CupertinoBarAction(
                PlatformBarAction(
                  label: CupertinoLocalizations.of(context).cancelButtonLabel,
                  onPressed: () => Navigator.maybePop(context),
                ),
              )
            : null);
    final trailing =
        cupertinoNavigationBarData.trailing ??
        (actions.isEmpty && primaryAction == null
            ? null
            : Row(
                mainAxisSize: .min,
                // UIKit's gap between bar items.
                spacing: 8,
                children: [
                  for (final action in actions) _CupertinoBarAction(action, key: _keyOf(action)),
                  if (primaryAction != null)
                    _CupertinoBarAction(primaryAction, isPrimary: true, key: _primaryActionKey),
                ],
              ));

    if (cupertinoNavigationBarData.large) {
      return heroTag == null
          ? CupertinoNavigationBar.large(
              key: widgetKey,
              largeTitle: title,
              leading: leading,
              automaticallyImplyLeading: automaticallyImplyLeading,
              automaticallyImplyTitle: automaticallyImplyMiddle,
              previousPageTitle: cupertinoNavigationBarData.previousPageTitle,
              trailing: trailing,
              border: cupertinoNavigationBarData.border,
              backgroundColor: resolvedBackgroundColor,
              automaticBackgroundVisibility: automaticBackgroundVisibility,
              enableBackgroundFilterBlur: enableBackgroundFilterBlur,
              brightness: cupertinoNavigationBarData.brightness,
              padding: cupertinoNavigationBarData.padding,
              transitionBetweenRoutes: transitionBetweenRoutes,
              bottom: bottom,
            )
          : CupertinoNavigationBar.large(
              key: widgetKey,
              largeTitle: title,
              leading: leading,
              automaticallyImplyLeading: automaticallyImplyLeading,
              automaticallyImplyTitle: automaticallyImplyMiddle,
              previousPageTitle: cupertinoNavigationBarData.previousPageTitle,
              trailing: trailing,
              border: cupertinoNavigationBarData.border,
              backgroundColor: resolvedBackgroundColor,
              automaticBackgroundVisibility: automaticBackgroundVisibility,
              enableBackgroundFilterBlur: enableBackgroundFilterBlur,
              brightness: cupertinoNavigationBarData.brightness,
              padding: cupertinoNavigationBarData.padding,
              transitionBetweenRoutes: transitionBetweenRoutes,
              bottom: bottom,
              heroTag: heroTag,
            );
    }

    return heroTag == null
        ? CupertinoNavigationBar(
            key: widgetKey,
            leading: leading,
            middle: title,
            backgroundColor: resolvedBackgroundColor,
            automaticallyImplyLeading: automaticallyImplyLeading,
            bottom: bottom,
            automaticallyImplyMiddle: automaticallyImplyMiddle,
            previousPageTitle: cupertinoNavigationBarData.previousPageTitle,
            trailing: trailing,
            border: cupertinoNavigationBarData.border,
            automaticBackgroundVisibility: automaticBackgroundVisibility,
            enableBackgroundFilterBlur: enableBackgroundFilterBlur,
            brightness: cupertinoNavigationBarData.brightness,
            padding: cupertinoNavigationBarData.padding,
            transitionBetweenRoutes: transitionBetweenRoutes,
          )
        : CupertinoNavigationBar(
            key: widgetKey,
            leading: leading,
            middle: title,
            backgroundColor: resolvedBackgroundColor,
            automaticallyImplyLeading: automaticallyImplyLeading,
            bottom: bottom,
            automaticallyImplyMiddle: automaticallyImplyMiddle,
            previousPageTitle: cupertinoNavigationBarData.previousPageTitle,
            trailing: trailing,
            border: cupertinoNavigationBarData.border,
            automaticBackgroundVisibility: automaticBackgroundVisibility,
            enableBackgroundFilterBlur: enableBackgroundFilterBlur,
            brightness: cupertinoNavigationBarData.brightness,
            padding: cupertinoNavigationBarData.padding,
            transitionBetweenRoutes: transitionBetweenRoutes,
            heroTag: heroTag,
          );
  }
}

class const _MaterialBarAction(final PlatformBarAction action, {super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => switch (action) {
    PlainBarAction(:final onPressed) => _MaterialBarButton(
      action,
      onPressed: tapFor(action, onPressed),
    ),
    DebouncedBarAction(:final onPressed, :final transitionBuilder) => DebouncedAction(
      action: action,
      work: onPressed,
      transitionBuilder: transitionBuilder,
      buttonBuilder: (onPressed, swap) => _MaterialBarButton(
        action,
        onPressed: onPressed,
        swap: swap,
        // Built only here, so an app with no debounced action ships no spinner.
        spinner: !swap.hasSpinner
            ? null
            : ShortWaitSpinner(
                color: action.icon == null
                    ? _textActionColour(context)
                    : _iconActionColour(context),
              ),
      ),
    ),
  };
}

// Each platform's own bar button, not a PlatformButton, which is sized to stand alone.
class const _MaterialBarButton(
  final PlatformBarAction action, {
  required final VoidCallback? onPressed,
  final ActionSwap? swap,
  final Widget? spinner,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final icon = action.icon;
    final busySwap = swap;
    // Material fades a button's colour between states, so a busy one keeps its own rather than grey.
    final isBusy = busySwap != null && busySwap.isBusy;
    final content = icon ?? Text(action.label);
    final shownContent = busySwap == null
        ? content
        : ActionSwapContent(
            content,
            spinner: spinner,
            swap: busySwap,
            // An icon button names itself through its tooltip.
            semanticLabel: icon != null ? null : action.label,
          );

    return icon == null
        ? TextButton(
            onPressed: onPressed,
            style: isBusy
                ? TextButton.styleFrom(disabledForegroundColor: _textActionColour(context))
                : null,
            child: shownContent,
          )
        : IconButton(
            onPressed: onPressed,
            tooltip: action.label,
            disabledColor: isBusy ? _iconActionColour(context) : null,
            icon: shownContent,
          );
  }
}

Color _textActionColour(BuildContext context) =>
    TextButtonTheme.of(context).style?.foregroundColor?.resolve(const {}) ??
    Theme.of(context).colorScheme.primary;

Color? _iconActionColour(BuildContext context) =>
    IconButtonTheme.of(context).style?.foregroundColor?.resolve(const {}) ??
    IconTheme.of(context).color;

class const _CupertinoBarAction(
  final PlatformBarAction action, {
  final bool isPrimary = false,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => switch (action) {
    PlainBarAction(:final onPressed) => _CupertinoBarButton(
      action,
      isPrimary: isPrimary,
      onPressed: tapFor(action, onPressed),
    ),
    DebouncedBarAction(:final onPressed, :final transitionBuilder) => DebouncedAction(
      action: action,
      work: onPressed,
      transitionBuilder: transitionBuilder,
      buttonBuilder: (onPressed, swap) => _CupertinoBarButton(
        action,
        isPrimary: isPrimary,
        onPressed: onPressed,
        swap: swap,
        // Built only here, so an app with no debounced action ships no spinner.
        spinner: !swap.hasSpinner
            ? null
            // A plain CupertinoButton's colour, not the grey of a busy, disabled one.
            : ShortWaitSpinner(color: CupertinoTheme.of(context).primaryColor),
      ),
    ),
  };
}

class const _CupertinoBarButton(
  final PlatformBarAction action, {
  required final VoidCallback? onPressed,
  final bool isPrimary = false,
  final ActionSwap? swap,
  final Widget? spinner,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final icon = action.icon;
    final busySwap = swap;
    final content = icon == null
        ? Text(action.label, style: !isPrimary ? null : const TextStyle(fontWeight: .w600))
        // The label names it, in place of anything the icon says about itself.
        : Semantics(label: action.label, excludeSemantics: true, child: icon);

    return HeldInput(
      requiredInput: action.requiredInput,
      onPressed: onPressed,
      child: busySwap == null
          ? content
          : ActionSwapContent(
              content,
              spinner: spinner,
              swap: busySwap,
              semanticLabel: action.label,
            ),
      builder: (onPressed, swapContentWidget) => DisabledSemantics(
        isEnabled: onPressed != null,
        // Left at large, whose 44pt minimum is native bar items' tap height.
        child: CupertinoButton(
          // Flush, like cupertino_ui's own bar buttons. Any padding squeezes the content in a 44pt bar.
          padding: .zero,
          onPressed: onPressed,
          child: swapContentWidget,
        ),
      ),
    );
  }
}

// Keeps a running action's state with it as the actions before it change. By place, an action that replaced
// a busy one would get its spinner. Plain ones stay unkeyed, so 2 can share a label.
Key? _keyOf(PlatformBarAction action) =>
    action is! DebouncedBarAction ? null : ValueKey(action.label);
