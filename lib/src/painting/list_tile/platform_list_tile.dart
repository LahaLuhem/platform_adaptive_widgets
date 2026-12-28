/// @docImport '/src/interaction/action_tile/platform_action_tile.dart';
library;

import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoListTile;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ListTile;

import '/src/foundation/platform_widget_base.dart';
import '/src/painting/list_tile/platform_list_tile_data.dart';

/// [ListTile] on Material, [CupertinoListTile] on Cupertino. A row that does something, like Delete Contact,
/// is a [PlatformActionTile].
///
/// Per-platform tuning lives in [materialListTileData] / [cupertinoListTileData], and Cupertino's notched
/// variant is [CupertinoListTileData.isNotched]. See `APPENDIX.md#field-classification`, and `APPENDIX.md#cross-platform-field-mappings`
/// for the fields named differently underneath.
///
/// {@macro platform_adaptive_widgets.disabled_focus_gaps}
///
/// Guidelines: [M3 lists](https://m3.material.io/components/lists/guidelines),
/// [HIG lists and tables](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/painting/list_tile/platform_list_tile_snippet.dart#platform_list_tile}
class const PlatformListTile({
  /// Required, because Cupertino's is.
  required final Widget title,

  /// Below the title.
  final Widget? subtitle,

  /// Before the title.
  final Widget? leading,

  /// After the title.
  final Widget? trailing,

  /// Optional, since a tile can be there to look at. Cupertino awaits a returned future, Material drops it.
  /// See `APPENDIX.md#callback-nullability`.
  // Needed for CupertinoListTile compatibility.
  // ignore: avoid_futureor_void
  final FutureOr<void> Function()? onTap,

  /// Disables the tile, not a control inside it. Material greys it out. Cupertino can't yet
  /// ([flutter/flutter#195327](https://github.com/flutter/flutter/issues/195327)), but VoiceOver reads it as dimmed.
  /// There, a tappable tile also resets the widgets in it ([flutter/flutter#199394](https://github.com/flutter/flutter/issues/199394)).
  ///
  /// In a [MergeSemantics] with its switch, disable both, or it isn't read as disabled.
  final bool isEnabled = true,

  /// [ListTile.minLeadingWidth] on Material, [CupertinoListTile.leadingSize] on Cupertino, where it
  /// can't be null and the default depends on the variant.
  final double? leadingWidth,

  /// [ListTile.tileColor] on Material, [CupertinoListTile.backgroundColor] on Cupertino.
  final Color? color,

  /// [ListTile.contentPadding] on Material, [CupertinoListTile.padding] on Cupertino.
  final EdgeInsetsGeometry? padding,

  /// Material-branch overrides, plus the knobs Cupertino has no answer for.
  final MaterialListTileData materialListTileData = const MaterialListTileData(),

  /// Cupertino-branch overrides, plus the knobs Material has no answer for.
  final CupertinoListTileData cupertinoListTileData = const CupertinoListTileData(),
  super.widgetKey,
  super.key,
}) extends PlatformWidgetKeyedBase {
  /// Creates a platform-adaptive list tile.
  this;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) => ListTile(
    key: widgetKey,
    title: title,
    subtitle: subtitle,
    leading: leading,
    trailing: trailing,
    onTap: isEnabled ? onTap : null,
    enabled: isEnabled,
    minLeadingWidth: materialListTileData.leadingWidth ?? leadingWidth,
    tileColor: materialListTileData.color ?? color,
    contentPadding: materialListTileData.padding ?? padding,
    statesController: materialListTileData.statesController,
    mouseCursor: materialListTileData.mouseCursor,
    autofocus: materialListTileData.autofocus,
    enableFeedback: materialListTileData.enableFeedback,
    focusColor: materialListTileData.focusColor,
    focusNode: materialListTileData.focusNode,
    horizontalTitleGap: materialListTileData.horizontalTitleGap,
    hoverColor: materialListTileData.hoverColor,
    iconColor: materialListTileData.iconColor,
    isThreeLine: materialListTileData.isThreeLine,
    leadingAndTrailingTextStyle: materialListTileData.leadingAndTrailingTextStyle,
    minTileHeight: materialListTileData.minTileHeight,
    minVerticalPadding: materialListTileData.minVerticalPadding,
    onFocusChange: materialListTileData.onFocusChange,
    onLongPress: materialListTileData.onLongPress,
    selected: materialListTileData.selected,
    selectedColor: materialListTileData.selectedColor,
    selectedTileColor: materialListTileData.selectedTileColor,
    shape: materialListTileData.shape,
    splashColor: materialListTileData.splashColor,
    style: materialListTileData.style,
    subtitleTextStyle: materialListTileData.subtitleTextStyle,
    textColor: materialListTileData.textColor,
    titleAlignment: materialListTileData.titleAlignment,
    titleTextStyle: materialListTileData.titleTextStyle,
    visualDensity: materialListTileData.visualDensity,
  );

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) {
    final isNotched = cupertinoListTileData.isNotched;
    final leadingSize = cupertinoListTileData.leadingWidth ?? leadingWidth;
    final leadingToTitle = cupertinoListTileData.leadingToTitle;
    final resolvedOnTap = isEnabled ? onTap : null;
    final resolvedColor = cupertinoListTileData.color ?? color;
    final resolvedPadding = cupertinoListTileData.padding ?? padding;

    return Semantics(
      // Not DisabledSemantics, which would block a switch in the row. Goes once CupertinoListTile takes
      // `enabled` (https://github.com/flutter/flutter/issues/195327).
      enabled: isEnabled,
      child: isNotched
          ? CupertinoListTile.notched(
              key: widgetKey,
              title: title,
              subtitle: subtitle,
              leading: leading,
              trailing: trailing,
              onTap: resolvedOnTap,
              backgroundColor: resolvedColor,
              padding: resolvedPadding,
              leadingSize: leadingSize ?? kDefaultCupertinoNotchedListTileLeadingSize,
              leadingToTitle: leadingToTitle ?? kDefaultCupertinoNotchedListTileLeadingToTitle,
              additionalInfo: cupertinoListTileData.additionalInfo,
              backgroundColorActivated: cupertinoListTileData.backgroundColorActivated,
            )
          : CupertinoListTile(
              key: widgetKey,
              title: title,
              subtitle: subtitle,
              leading: leading,
              trailing: trailing,
              onTap: resolvedOnTap,
              backgroundColor: resolvedColor,
              padding: resolvedPadding,
              leadingSize: leadingSize ?? kDefaultCupertinoListTileLeadingSize,
              leadingToTitle: leadingToTitle ?? kDefaultCupertinoListTileLeadingToTitle,
              additionalInfo: cupertinoListTileData.additionalInfo,
              backgroundColorActivated: cupertinoListTileData.backgroundColorActivated,
            ),
    );
  }
}
