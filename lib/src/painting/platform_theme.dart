import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTheme;
import 'package:material_ui/material_ui.dart';

import '/src/utils/design_language.dart';

/// The colours of the platform's own theme, [Theme] or [CupertinoTheme].
final class const PlatformTheme.of(
  /// Where each getter reads the theme from.
  final BuildContext context,
) {
  /// Creates a [PlatformTheme] with the given [context].
  this;

  /// The bar's own colour, before anything scrolls under it.
  Color get barBackgroundColor => switch (designLanguage) {
    .material => AppBarTheme.of(context).backgroundColor ?? Theme.of(context).colorScheme.surface,
    .cupertino => CupertinoTheme.of(context).barBackgroundColor,
  };

  /// The theme's primary colour.
  Color get primaryColor => switch (designLanguage) {
    // Not `ThemeData.primaryColor`, which is the page's colour in a dark theme.
    .material => Theme.of(context).colorScheme.primary,
    .cupertino => CupertinoTheme.of(context).primaryColor,
  };

  /// Reads against [primaryColor].
  Color get primaryContrastingColor => switch (designLanguage) {
    .material => Theme.of(context).colorScheme.onPrimary,
    .cupertino => CupertinoTheme.of(context).primaryContrastingColor,
  };

  /// The page's own colour.
  Color get scaffoldBackgroundColor => switch (designLanguage) {
    .material => Theme.of(context).scaffoldBackgroundColor,
    .cupertino => CupertinoTheme.of(context).scaffoldBackgroundColor,
  };

  /// Colours the text selection's handles.
  Color get selectionHandleColor => switch (designLanguage) {
    .material =>
      TextSelectionTheme.of(context).selectionHandleColor ?? Theme.of(context).colorScheme.primary,
    .cupertino => CupertinoTheme.of(context).selectionHandleColor,
  };
}
