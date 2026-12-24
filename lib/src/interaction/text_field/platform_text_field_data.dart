// Both looks' records, named after their widget.
// ignore_for_file: prefer-match-file-name

/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
/// @docImport 'package:flutter/services.dart';
/// @docImport 'package:material_ui/material_ui.dart';
///
/// @docImport '/src/interaction/form_section/platform_form_section.dart';
/// @docImport '/src/interaction/text_field/platform_text_field.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoColors, CupertinoDynamicColor, OverlayVisibilityMode;
import 'package:flutter/foundation.dart' show internal;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show InputCounterWidgetBuilder, InputDecoration;

/// Upstream's own `const InputDecoration()`.
@Deprecated('Goes with MaterialTextFieldData.decoration.')
const kDefaultMaterialTextFieldDecoration = InputDecoration();

/// Default value for [MaterialTextFieldData.canRequestFocus]. Matches upstream.
const kDefaultMaterialTextFieldCanRequestFocus = true;

/// Default value for [MaterialTextFieldData.onTapAlwaysCalled]. Matches upstream.
const kDefaultMaterialTextFieldOnTapAlwaysCalled = false;

/// `CupertinoTextField`'s rounded border, which upstream keeps private. What
/// [CupertinoTextFieldStyle.bordered] draws.
const kDefaultCupertinoTextFieldDecoration = BoxDecoration(
  color: CupertinoDynamicColor.withBrightness(
    color: CupertinoColors.white,
    darkColor: CupertinoColors.black,
  ),
  border: Border.fromBorderSide(
    BorderSide(
      color: CupertinoDynamicColor.withBrightness(
        color: Color(0x33000000),
        darkColor: Color(0x33FFFFFF),
      ),
      width: 0,
    ),
  ),
  borderRadius: BorderRadius.all(Radius.circular(5)),
);

/// Default value for [CupertinoTextFieldData.clearButtonMode]. Matches upstream.
const kDefaultCupertinoTextFieldClearButtonMode = OverlayVisibilityMode.never;

/// Default value for [CupertinoTextFieldData.crossAxisAlignment]. Matches upstream.
const kDefaultCupertinoTextFieldCrossAxisAlignment = CrossAxisAlignment.center;

/// Default value for [CupertinoTextFieldData.padding]. Matches upstream.
const kDefaultCupertinoTextFieldPadding = EdgeInsets.all(7);

/// Default value for [CupertinoTextFieldData.placeholderStyle]. Matches upstream.
const kDefaultCupertinoTextFieldPlaceholderStyle = TextStyle(
  fontWeight: FontWeight.w400,
  color: CupertinoColors.placeholderText,
);

/// Default value for [CupertinoTextFieldData.prefixMode]. Matches upstream.
const kDefaultCupertinoTextFieldPrefixMode = OverlayVisibilityMode.always;

/// Default value for [CupertinoTextFieldData.suffixMode]. Matches upstream.
const kDefaultCupertinoTextFieldSuffixMode = OverlayVisibilityMode.always;

/// A Cupertino text field's look outside a [PlatformFormSection], from SwiftUI's own text field styles.
/// Inside one, the section's row wins.
enum CupertinoTextFieldStyle({
  /// Forwards to [CupertinoTextField.decoration].
  @internal required final BoxDecoration decoration,
}) {
  /// A rounded border, SwiftUI's `bordered`.
  bordered(decoration: kDefaultCupertinoTextFieldDecoration),

  /// No border, SwiftUI's `plain`.
  plain(
    // Not null, which cupertino_ui paints grey while the field is disabled
    // (https://github.com/flutter/flutter/issues/199342).
    decoration: BoxDecoration(),
  ),
}

/// Material-side settings for [PlatformTextField]. Its look comes from the app's
/// [InputDecorationTheme], outlined where that picks no variant, its messages wrapping unless that caps
/// their lines. So this holds only what the package doesn't draw, and what only Android reads.
final class const MaterialTextFieldData({
  /// M3's supporting text. Forwards to [InputDecoration.helperText].
  final String? helperText,

  /// Forwards to [InputDecoration.prefixText].
  final String? prefixText,

  /// Forwards to [InputDecoration.suffixText].
  final String? suffixText,

  /// Forwards to [TextField.buildCounter].
  final InputCounterWidgetBuilder? buildCounter,

  /// Forwards to [TextField.canRequestFocus].
  final bool canRequestFocus = kDefaultMaterialTextFieldCanRequestFocus,

  /// Left out, the theme's error colour.
  final Color? cursorErrorColor,

  /// Does nothing. The package and the app's [InputDecorationTheme] draw the look.
  @Deprecated(
    "Ignored. Use helperText, prefixText and suffixText, and the app's InputDecorationTheme for "
    'the look.',
  )
  final InputDecoration decoration = kDefaultMaterialTextFieldDecoration,

  /// Lets the keyboard learn from what gets typed here.
  /// Only the Android keyboard reads it ([TextInputConfiguration.enableIMEPersonalizedLearning]).
  final bool enableIMEPersonalizedLearning = true,

  /// Forwards to [TextField.enableSuggestions].
  /// Only the Android keyboard reads it ([TextInputConfiguration.enableSuggestions]).
  final bool enableSuggestions = true,

  /// Tells the keyboard which languages to expect.
  final List<Locale>? hintLocales,

  /// Left out, Material works it out from `enabled`.
  final bool? ignorePointers,

  /// Forwards to [TextField.mouseCursor].
  final MouseCursor? mouseCursor,

  /// {@macro flutter.widgets.editableText.onAppPrivateCommand}
  final AppPrivateCommandCallback? onAppPrivateCommand,

  /// Fires [PlatformTextField.onTap] even on a field that already has focus.
  final bool onTapAlwaysCalled = kDefaultMaterialTextFieldOnTapAlwaysCalled,

  /// Forwards to [TextField.statesController].
  final WidgetStatesController? statesController,
}) {
  /// Creates Material-side settings for [PlatformTextField].
  this;
}

/// Cupertino-side settings for [PlatformTextField], the ones only iOS reads. [placeholder], [prefix] and
/// [suffix] beat the flat ones, for shorter copy say.
final class const CupertinoTextFieldData({
  /// Its look outside a [PlatformFormSection].
  final CupertinoTextFieldStyle style = .bordered,

  /// Does nothing. [style] picks the look.
  @Deprecated("Ignored. Use style, SwiftUI's own looks.") final BoxDecoration? decoration,

  /// When the clear (x) button shows up. Never, out of the box.
  final OverlayVisibilityMode clearButtonMode = kDefaultCupertinoTextFieldClearButtonMode,

  /// Forwards to [CupertinoTextField.clearButtonSemanticLabel].
  final String? clearButtonSemanticLabel,

  /// Forwards to [CupertinoTextField.crossAxisAlignment].
  final CrossAxisAlignment crossAxisAlignment = kDefaultCupertinoTextFieldCrossAxisAlignment,

  /// The keyboard's inline predictions, on iOS 17 and later. Left out, iOS keeps them off.
  /// Only the iOS keyboard reads it ([TextInputConfiguration.enableInlinePrediction]).
  final bool? enableInlinePrediction,

  /// Forwards to [CupertinoTextField.keyboardAppearance].
  /// Only the iOS keyboard reads it ([TextInputConfiguration.keyboardAppearance]).
  final Brightness? keyboardAppearance,

  /// Forwards to [CupertinoTextField.padding].
  final EdgeInsetsGeometry padding = kDefaultCupertinoTextFieldPadding,

  /// Cupertino's name for the hint text.
  final String? placeholder,

  /// `null` draws it like the typed text.
  final TextStyle? placeholderStyle = kDefaultCupertinoTextFieldPlaceholderStyle,

  /// Sits before the input. [prefixMode] decides when it's on screen.
  final Widget? prefix,

  /// Forwards to [CupertinoTextField.prefixMode].
  final OverlayVisibilityMode prefixMode = kDefaultCupertinoTextFieldPrefixMode,

  /// Forwards to [CupertinoTextField.smartDashesType].
  /// Only the iOS keyboard reads it ([TextInputConfiguration.smartDashesType]).
  final SmartDashesType? smartDashesType,

  /// Forwards to [CupertinoTextField.smartQuotesType].
  /// Only the iOS keyboard reads it ([TextInputConfiguration.smartQuotesType]).
  final SmartQuotesType? smartQuotesType,

  /// Sits after the input. [suffixMode] decides when it's on screen.
  final Widget? suffix,

  /// Forwards to [CupertinoTextField.suffixMode].
  final OverlayVisibilityMode suffixMode = kDefaultCupertinoTextFieldSuffixMode,
}) {
  /// Creates Cupertino-side settings for [PlatformTextField].
  this;
}
