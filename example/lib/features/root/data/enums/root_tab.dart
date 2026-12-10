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

  IconData _iconData({required bool isActive}) => switch (designLanguage) {
    .material => switch (this) {
      .catalog => isActive ? Icons.widgets : Icons.widgets_outlined,
      .showcase => isActive ? Icons.engineering : Icons.engineering_outlined,
      .about => isActive ? Icons.info : Icons.info_outline,
    },
    .cupertino => switch (this) {
      .catalog => CupertinoIcons.square_grid_2x2,
      .showcase => CupertinoIcons.gear,
      .about => CupertinoIcons.info_circle,
    },
  };
}
