import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

/// One expandable section of the Catalog tab. Declaration order is display order.
enum WidgetCategory({
  /// Shown on the section header.
  required final String label,
}) {
  /// Filled, tonal, outlined, text, icon and disabled buttons.
  buttons(label: 'Buttons'),

  /// Multi-select list, switch, slider, segmented button, single-select list, menu picker.
  selection(label: 'Selection controls'),

  /// Text field, form field and search bar.
  text(label: 'Text & search'),

  /// List tile, form section, expansion tile, scrollbar, progress indicator.
  containers(label: 'Lists & containers'),

  /// Dialogs, alerts, toast, bottom sheet, choices, actions menu, date & time pickers.
  dialogs(label: 'Dialogs & pickers');

  /// Adapted per platform.
  Icon get icon => Icon(_iconData);

  // The buttons icon is this app's own metaphor, which `PlatformIcons` doesn't pair.
  IconData get _iconData => switch (this) {
    .buttons => switch (designLanguage) {
      .material => Icons.smart_button,
      .cupertino => CupertinoIcons.hand_draw,
    },
    .selection => PlatformIcons.tune,
    .text => PlatformIcons.textFormat,
    .containers => PlatformIcons.list,
    .dialogs => PlatformIcons.chat,
  };
}
