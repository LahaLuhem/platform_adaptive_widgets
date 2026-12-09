import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show
        Icons,
        InputDecoration,
        InputDecorationTheme,
        InputDecorationThemeData,
        OutlineInputBorder,
        UnderlineInputBorder;

/// As many lines as a message needs, which M3 allows. Flutter's `null` means 1.
const _noLineCap = 1 << 20;

// M3 names it "Error". material_ui's localizations have no such string.
const _errorIcon = Icon(Icons.error, semanticLabel: 'Error');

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

/// What the package draws on a Material field's decoration.
@internal
extension FieldDecoration on InputDecoration {
  /// Adds M3's outlined field, the kept supporting line, uncut messages and the error icon, where the
  /// caller and the app's theme leave them open.
  InputDecoration withPackageLook(
    BuildContext context, {
    required bool keepsSupportingLine,
    required bool hasError,
  }) {
    final theme = InputDecorationTheme.of(context);

    return copyWith(
      // Flutter's own fallback, an underline, is neither M3 variant.
      border: leavesVariantOpen(theme) ? const OutlineInputBorder() : null,
      // Kept from the start, so an error doesn't push what's below it down.
      helperText: helperText ?? (keepsSupportingLine ? '' : null),
      helperMaxLines: theme.helperMaxLines ?? _noLineCap,
      errorMaxLines: theme.errorMaxLines ?? _noLineCap,
      suffixIcon: suffixIcon ?? (hasError ? _errorIcon : null),
    );
  }
}
