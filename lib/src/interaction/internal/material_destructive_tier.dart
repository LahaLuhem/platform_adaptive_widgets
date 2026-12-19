import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show ButtonStyle, ColorScheme, FilledButton, TextButton;

/// M3's error roles for a delete or discard, by how much of the accent the control wears. They go on
/// the control itself, so an app theme that pins its colours can't take the red away.
@internal
enum MaterialDestructiveTier() {
  /// On an error fill, like a filled button.
  filled,

  /// On an error container, like a tonal button.
  tonal,

  /// Error on its label and icon alone, like a text button, a menu item or a list row.
  plain;

  /// The label's and icon's colour.
  Color foregroundOf(ColorScheme scheme) => switch (this) {
    .filled => scheme.onError,
    .tonal => scheme.onErrorContainer,
    .plain => scheme.error,
  };

  /// Sets only the enabled colours, so a disabled button keeps the theme's disabled look. The icon gets
  /// the label's colour by name, since a theme can pin icons apart.
  ButtonStyle buttonStyleOf(ColorScheme scheme) {
    final foreground = foregroundOf(scheme);

    return switch (this) {
      .filled => FilledButton.styleFrom(
        backgroundColor: scheme.error,
        foregroundColor: foreground,
        iconColor: foreground,
      ),
      .tonal => FilledButton.styleFrom(
        backgroundColor: scheme.errorContainer,
        foregroundColor: foreground,
        iconColor: foreground,
      ),
      .plain => TextButton.styleFrom(foregroundColor: foreground, iconColor: foreground),
    };
  }
}
