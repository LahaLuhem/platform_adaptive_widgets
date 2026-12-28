import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoExpansionTile;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ExpansionTile;

import '/src/foundation/platform_widget_base.dart';
import '/src/interaction/expansion_tile/platform_expansion_tile_data.dart';

/// [ExpansionTile] on Material, [CupertinoExpansionTile] on Cupertino.
///
/// One child, not a list of them, because [CupertinoExpansionTile] takes exactly one. Wrap it in a `Column`
/// yourself for Material's multi-child look. Per-platform tuning lives in [materialExpansionTileData]
/// / [cupertinoExpansionTileData]. See `APPENDIX.md#field-classification`.
///
/// No `isEnabled` here either, since Cupertino has no disabled state for this. Material's `enabled`
/// sits on [MaterialExpansionTileData], and on Cupertino an [IgnorePointer] does the job, with an [Opacity]
/// if you want it to look the part too.
///
/// Guidelines: [M3 lists](https://m3.material.io/components/lists/specs),
/// [HIG disclosure controls](https://developer.apple.com/design/human-interface-guidelines/disclosure-controls#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/interaction/expansion_tile/platform_expansion_tile_snippet.dart#platform_expansion_tile}
class const PlatformExpansionTile({
  /// The always-visible header.
  required final Widget title,

  /// What the tile reveals when it opens.
  required final Widget child,

  /// Expand and collapse from code, and watch the state. Same type on both platforms.
  final ExpansibleController? controller,

  /// Material-branch overrides, plus the knobs Cupertino has no answer for.
  final MaterialExpansionTileData materialExpansionTileData = const MaterialExpansionTileData(),

  /// Cupertino-branch overrides, plus the knobs Material has no answer for.
  final CupertinoExpansionTileData cupertinoExpansionTileData = const CupertinoExpansionTileData(),
  super.widgetKey,
  super.key,
}) extends PlatformWidgetKeyedBase {
  /// Creates a platform-adaptive expansion tile.
  this;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) => ExpansionTile(
    key: widgetKey,
    title: title,
    controller: controller,
    onExpansionChanged: materialExpansionTileData.onExpansionChanged,
    leading: materialExpansionTileData.leading,
    subtitle: materialExpansionTileData.subtitle,
    trailing: materialExpansionTileData.trailing,
    showTrailingIcon: materialExpansionTileData.showTrailingIcon,
    initiallyExpanded: materialExpansionTileData.initiallyExpanded,
    maintainState: materialExpansionTileData.maintainState,
    tilePadding: materialExpansionTileData.tilePadding,
    expandedCrossAxisAlignment: materialExpansionTileData.expandedCrossAxisAlignment,
    expandedAlignment: materialExpansionTileData.expandedAlignment,
    childrenPadding: materialExpansionTileData.childrenPadding,
    backgroundColor: materialExpansionTileData.backgroundColor,
    collapsedBackgroundColor: materialExpansionTileData.collapsedBackgroundColor,
    textColor: materialExpansionTileData.textColor,
    collapsedTextColor: materialExpansionTileData.collapsedTextColor,
    iconColor: materialExpansionTileData.iconColor,
    collapsedIconColor: materialExpansionTileData.collapsedIconColor,
    shape: materialExpansionTileData.shape,
    collapsedShape: materialExpansionTileData.collapsedShape,
    clipBehavior: materialExpansionTileData.clipBehavior,
    controlAffinity: materialExpansionTileData.controlAffinity,
    splashColor: materialExpansionTileData.splashColor,
    visualDensity: materialExpansionTileData.visualDensity,
    minTileHeight: materialExpansionTileData.minTileHeight,
    enableFeedback: materialExpansionTileData.enableFeedback,
    enabled: materialExpansionTileData.enabled,
    expansionAnimationStyle: materialExpansionTileData.expansionAnimationStyle,
    internalAddSemanticForOnTap: materialExpansionTileData.internalAddSemanticForOnTap,
    statesController: materialExpansionTileData.statesController,
    children: [child],
  );

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) => CupertinoExpansionTile(
    key: widgetKey,
    title: title,
    controller: controller,
    transitionMode: cupertinoExpansionTileData.transitionMode,
    child: child,
  );
}
