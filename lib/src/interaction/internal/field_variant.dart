import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show
        InputBorder,
        InputDecorationTheme,
        InputDecorationThemeData,
        OutlineInputBorder,
        UnderlineInputBorder;

/// Whether [theme] leaves a field's variant to the package. A theme that draws any state as an
/// underline has picked Flutter's own look.
@internal
bool leavesVariantOpen(InputDecorationThemeData theme) =>
    !theme.filled &&
    theme.border == null &&
    ![
      theme.enabledBorder,
      theme.focusedBorder,
      theme.errorBorder,
      theme.focusedErrorBorder,
      theme.disabledBorder,
    ].any((border) => border is UnderlineInputBorder);

/// M3's outlined field where the app's theme leaves the variant open. Flutter's own fallback, an
/// underline, is neither M3 variant.
@internal
InputBorder? fallbackBorder(BuildContext context) =>
    leavesVariantOpen(InputDecorationTheme.of(context)) ? const OutlineInputBorder() : null;
