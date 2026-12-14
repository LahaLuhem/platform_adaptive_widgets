import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

/// The demo's top-level tabs. Both shells read this, so labels and icons are written once.
enum RootTab({
  /// Shown under the icon.
  required final String label,
}) {
  /// Browse the widget catalog by category.
  catalog(label: 'Catalog'),

  /// The deliberate, easy-to-get-wrong details the library handles for you.
  showcase(label: 'Under the hood'),

  /// Library info and the appearance (theme-mode) control.
  about(label: 'About');

  /// While selected.
  Icon get activeIcon => Icon(_iconData(isActive: true));

  /// The rest of the time.
  Icon get inactiveIcon => Icon(_iconData(isActive: false));

  // The catalog and showcase icons are this app's own metaphors, which `PlatformIcons` doesn't pair.
  IconData _iconData({required bool isActive}) => switch (this) {
    .catalog => switch (designLanguage) {
      .material => isActive ? Icons.widgets : Icons.widgets_outlined,
      .cupertino => CupertinoIcons.square_grid_2x2,
    },
    .showcase => switch (designLanguage) {
      .material => isActive ? Icons.engineering : Icons.engineering_outlined,
      .cupertino => CupertinoIcons.gear,
    },
    .about => isActive ? PlatformIcons.infoFill : PlatformIcons.info,
  };
}
