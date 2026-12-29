/// @docImport '/src/dialogs/confirm/platform_confirm.dart';
/// @docImport '/src/interaction/action_tile/platform_action_tile.dart';
library;

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Theme;

import '/src/dialogs/choices/platform_choice.dart';
import '/src/dialogs/internal/cupertino_choices_sheet.dart';
import '/src/dialogs/internal/sheet_routes.dart';
import '/src/dialogs/modal_bottom_sheet/platform_modal_bottom_sheet_data.dart';
import '/src/interaction/internal/material_action_row.dart';
import '/src/utils/design_language.dart';

/// Lines the header up with the rows' content.
const _kMaterialChoicesHeaderPadding = EdgeInsetsDirectional.fromSTEB(16, 16, 24, 8);

/// Offers a few choices, as an action sheet on Cupertino and a bottom sheet of rows on Material.
///
/// Leave Cancel out of [choices], since each sheet has its own way out. For a single choice, use [showPlatformConfirm].
/// One action on the thing shown, like Delete Contact, is a [PlatformActionTile].
///
/// Choices show in the set's order, except that iOS moves destructive ones to the top.
///
/// Returns the picked [PlatformChoice.value], or null for any other way out. It completes while the
/// sheet is still closing.
///
/// Known Flutter gaps:
///
/// - Desktop gets a bottom sheet, since Flutter has no side sheet yet
///   ([flutter/flutter#119328](https://github.com/flutter/flutter/issues/119328)).
/// - On Material a long list stops at 9/16 of the screen, where M3 opens at half and pulls to full
///   ([flutter/flutter#195041](https://github.com/flutter/flutter/issues/195041)).
/// - On iPad and Mac the action sheet spans the window
///   ([flutter/flutter#195042](https://github.com/flutter/flutter/issues/195042)).
/// - On Cupertino, VoiceOver calls the area around it "Dismiss" in every language
///   ([flutter/flutter#199563](https://github.com/flutter/flutter/issues/199563)).
///
/// Guidelines: [M3 bottom sheets](https://m3.material.io/components/bottom-sheets/guidelines),
/// [HIG action sheets](https://developer.apple.com/design/human-interface-guidelines/action-sheets#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/dialogs/choices/platform_choices_snippet.dart#platform_choices}
Future<T?> showPlatformChoices<T extends Object>({
  required BuildContext context,
  required Set<PlatformChoice<T>> choices,
  String? title,
  String? message,
  Offset? anchorPoint,
  Color? barrierColor,
  RouteSettings? routeSettings,
  bool? useRootNavigator,
  bool? requestFocus,
  ScrollController? scrollController,
  MaterialModalBottomSheetData materialModalBottomSheetData = const MaterialModalBottomSheetData(),
  CupertinoModalPopupData cupertinoModalPopupData = const CupertinoModalPopupData(),
}) {
  assert(
    choices.length >= 2,
    'Pass at least 2 choices. For a single one, use showPlatformConfirm.',
  );
  assert(
    choices.map((choice) => choice.value).toSet().length == choices.length,
    'Give each choice its own value, or the answer cannot tell them apart.',
  );

  return switch (designLanguage) {
    .material => _showMaterialChoices(
      context: context,
      choices: choices,
      title: title,
      message: message,
      scrollController: scrollController,
      materialModalBottomSheetData: materialModalBottomSheetData,
      anchorPoint: anchorPoint,
      barrierColor: barrierColor,
      routeSettings: routeSettings,
      useRootNavigator: useRootNavigator,
      requestFocus: requestFocus,
    ),
    .cupertino => showCupertinoChoicesSheet(
      context: context,
      choices: choices,
      title: title,
      message: message,
      scrollController: scrollController,
      cupertinoModalPopupData: cupertinoModalPopupData,
      anchorPoint: anchorPoint,
      barrierColor: barrierColor,
      routeSettings: routeSettings,
      useRootNavigator: useRootNavigator,
      requestFocus: requestFocus,
    ),
  };
}

Future<T?> _showMaterialChoices<T extends Object>({
  required BuildContext context,
  required Set<PlatformChoice<T>> choices,
  required String? title,
  required String? message,
  required ScrollController? scrollController,
  required MaterialModalBottomSheetData materialModalBottomSheetData,
  required Offset? anchorPoint,
  required Color? barrierColor,
  required RouteSettings? routeSettings,
  required bool? useRootNavigator,
  required bool? requestFocus,
}) {
  final hasAnyIcon = choices.any((choice) => choice.materialIcon != null);

  return showMaterialSheetRoute(
    context: context,
    builder: (context) {
      final themeData = Theme.of(context);

      return Column(
        mainAxisSize: .min,
        crossAxisAlignment: .stretch,
        children: [
          if (title != null || message != null)
            Padding(
              padding: _kMaterialChoicesHeaderPadding,
              child: Column(
                crossAxisAlignment: .start,
                children: [
                  if (title != null) Text(title, style: themeData.textTheme.titleMedium),
                  if (message != null)
                    Text(
                      message,
                      style: themeData.textTheme.bodyMedium?.copyWith(
                        color: themeData.colorScheme.onSurfaceVariant,
                      ),
                    ),
                ],
              ),
            ),
          Flexible(
            child: ListView(
              controller: scrollController,
              shrinkWrap: true,
              children: [
                for (final choice in choices)
                  MaterialActionRow(
                    // An empty Icon keeps an icon's space, so the labels line up.
                    leading: choice.materialIcon ?? (!hasAnyIcon ? null : const Icon(null)),
                    label: choice.label,
                    actionKind: choice.actionKind,
                    onTap: () => Navigator.maybeOf(context)?.pop(choice.value),
                  ),
              ],
            ),
          ),
        ],
      );
    },
    materialModalBottomSheetData: materialModalBottomSheetData,
    anchorPoint: anchorPoint,
    barrierColor: barrierColor,
    // With no Cancel row, a tap outside is the way out.
    barrierDismissible: true,
    routeSettings: routeSettings,
    useRootNavigator: useRootNavigator,
    requestFocus: requestFocus,
  );
}
