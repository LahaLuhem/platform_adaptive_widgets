/// @docImport '/src/painting/loading_indicator/platform_loading_indicator.dart';
library;

import 'dart:ui' show SemanticsRole;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoActivityIndicator, CupertinoColors, CupertinoPopupSurface;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show LoadingIndicator;

import '/src/foundation/platform_widget_base.dart';
import '/src/painting/loading_indicator/platform_indicator_size.dart';
import '/src/painting/progress_indicator/platform_progress_indicator_data.dart'
    show kDefaultProgressIndicatorRadius;

/// [M3's line](https://m3.material.io/components/loading-indicator/guidelines) for showing a wait at all. The
/// HIG gives none.
@internal
const kShortWaitDelay = Duration(milliseconds: 200);

/// Each look's spinner for a short wait. Busy buttons draw it as is, and [PlatformLoadingIndicator] waits out
/// [kShortWaitDelay] first.
@internal
class const ShortWaitSpinner({
  /// What's loading, like "Loading inbox"
  /// ([M3 accessibility](https://m3.material.io/components/loading-indicator/accessibility)). Null only when
  /// the page already says it, as a screen reader then skips the spinner.
  final String? semanticsLabel,

  /// How big it is on each look.
  final PlatformIndicatorSize indicatorSize = .medium,

  /// [LoadingIndicator.color] on Material, [CupertinoActivityIndicator.color] on Cupertino.
  final Color? color,

  /// For over a photo or other content, where a bare spinner gets lost. Puts M3's
  /// [container](https://m3.material.io/components/loading-indicator/guidelines) or an iOS
  /// [standard material](https://developer.apple.com/design/human-interface-guidelines/materials#Standard-materials)
  /// behind it.
  final bool isOverContent = false,
  super.widgetKey,
  super.key,
}) extends PlatformWidgetKeyedBase {
  // M3's smallest, and the size it draws on a setup page.
  static const _smallMaterialConstraints = BoxConstraints.tightFor(width: 24, height: 24);
  static const _largeMaterialConstraints = BoxConstraints.tightFor(width: 96, height: 96);

  // SwiftUI's 14 and 37, halved.
  static const _smallCupertinoRadius = 7.0;
  static const _largeCupertinoRadius = 18.5;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) {
    final constraints = switch (indicatorSize) {
      .small => _smallMaterialConstraints,
      .medium => null,
      .large => _largeMaterialConstraints,
    };

    return isOverContent
        ? LoadingIndicator.contained(
            key: widgetKey,
            color: color,
            constraints: constraints,
            semanticsLabel: semanticsLabel,
          )
        : LoadingIndicator(
            key: widgetKey,
            color: color,
            constraints: constraints,
            semanticsLabel: semanticsLabel,
          );
  }

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) {
    final radius = switch (indicatorSize) {
      .small => _smallCupertinoRadius,
      .medium => kDefaultProgressIndicatorRadius,
      .large => _largeCupertinoRadius,
    };
    final cupertinoActivityIndicator = CupertinoActivityIndicator(
      key: widgetKey,
      // The HIG's colour on a material, where the spinner's own grey is too faint.
      color: color ?? (!isOverContent ? null : CupertinoColors.label.resolveFrom(context)),
      radius: radius,
    );

    return Semantics(
      // Material's spinner sets these itself, cupertino_ui's doesn't.
      label: semanticsLabel,
      role: SemanticsRole.loadingSpinner,
      child: !isOverContent
          ? cupertinoActivityIndicator
          : CupertinoPopupSurface(
              child: Padding(padding: .all(radius), child: cupertinoActivityIndicator),
            ),
    );
  }
}
