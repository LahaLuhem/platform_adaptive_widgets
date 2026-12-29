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

import '/src/utils/internal/missing_words.dart';

/// Whether [inputDecorationThemeData] leaves a field's variant to the package. One that draws any state as
/// an underline has picked Flutter's own look.
@internal
bool leavesVariantOpen(InputDecorationThemeData inputDecorationThemeData) =>
    !inputDecorationThemeData.filled &&
    inputDecorationThemeData.border == null &&
    ![
      inputDecorationThemeData.enabledBorder,
      inputDecorationThemeData.focusedBorder,
      inputDecorationThemeData.errorBorder,
      inputDecorationThemeData.focusedErrorBorder,
      inputDecorationThemeData.disabledBorder,
    ].any((border) => border is UnderlineInputBorder);

/// What the package draws on a Material field's decoration.
@internal
extension FieldDecoration on InputDecoration {
  /// As many lines as a message needs, which M3 allows. Flutter's `null` means 1.
  static const _noLineCap = 1 << 20;

  /// Adds M3's outlined field, the kept supporting line, uncut messages and the error icon, where the
  /// caller and the app's theme leave them open.
  InputDecoration withPackageLook(
    BuildContext context, {
    required bool keepsSupportingLine,
    required bool hasError,
  }) {
    final inputDecorationThemeData = InputDecorationTheme.of(context);

    return copyWith(
      // Flutter's own fallback, an underline, is neither M3 variant.
      border: !leavesVariantOpen(inputDecorationThemeData) ? null : const OutlineInputBorder(),
      // Kept from the start, so an error doesn't push what's below it down.
      helperText: helperText ?? (keepsSupportingLine ? '' : null),
      helperMaxLines: inputDecorationThemeData.helperMaxLines ?? _noLineCap,
      errorMaxLines: inputDecorationThemeData.errorMaxLines ?? _noLineCap,
      suffixIcon:
          suffixIcon ?? (!hasError ? null : Icon(Icons.error, semanticLabel: errorWord(context))),
    );
  }
}
