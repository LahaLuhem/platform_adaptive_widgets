import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '/features/about/views/about_view.dart';
import '/features/catalog/views/catalog_view.dart';
import '/features/core/data/models/app_args.dart';
import '/features/icons/views/icons_view.dart';
import '/features/showcase/views/showcase_view.dart';

/// The demo's top-level tabs, in order. Both shells and the router build from this alone.
enum RootTab({
  /// Shown under the icon.
  required final String label,
}) {
  /// Browse the widget catalog by category.
  catalog(label: 'Catalog'),

  /// Every icon getter, searchable.
  icons(label: 'Icons'),

  /// The deliberate, easy-to-get-wrong details the library handles for you.
  showcase(label: 'Under the hood'),

  /// Library info and the appearance (theme-mode) control.
  about(label: 'About');

  /// Its go_router path, unique because its name is.
  String get path => '/$name';

  /// While selected.
  Icon get activeIcon => Icon(_iconData(isActive: true));

  /// The rest of the time.
  Icon get inactiveIcon => Icon(_iconData(isActive: false));

  // The catalog tab draws this app's own metaphor, which `PlatformIcons` doesn't pair.
  IconData _iconData({required bool isActive}) => switch (this) {
    .catalog => switch ((designLanguage, isActive)) {
      (.material, true) => Icons.widgets,
      (.material, false) => Icons.widgets_outlined,
      (.cupertino, true) => CupertinoIcons.square_grid_2x2_fill,
      (.cupertino, false) => CupertinoIcons.square_grid_2x2,
    },
    .icons => isActive ? PlatformIcons.categoryFill : PlatformIcons.category,
    .showcase => isActive ? PlatformIcons.wrenchFill : PlatformIcons.wrench,
    .about => isActive ? PlatformIcons.infoFill : PlatformIcons.info,
  };

  /// Its screen, for the entry point [args] describes.
  Widget view(AppArgs args) => switch (this) {
    .catalog => const CatalogView(),
    .icons => const IconsView(),
    .showcase => const ShowcaseView(),
    .about => AboutView(args: args),
  };
}
