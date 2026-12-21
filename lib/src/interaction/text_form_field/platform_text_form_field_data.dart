// Both looks' records, named after their widget.
// ignore_for_file: prefer-match-file-name

/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
/// @docImport 'package:material_ui/material_ui.dart';
/// @docImport '/src/interaction/text_form_field/platform_text_form_field.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoColors;
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show InputCounterWidgetBuilder;

/// Default value for [CupertinoTextFormFieldData.placeholderStyle]. Matches upstream
/// `CupertinoTextFormFieldRow.placeholderStyle`.
const kDefaultCupertinoTextFormFieldPlaceholderStyle = TextStyle(
  fontWeight: .w400,
  color: CupertinoColors.placeholderText,
);

/// Material-side settings for [PlatformTextFormField]. Its look comes from the app's
/// [InputDecorationTheme], outlined where that picks no variant, its messages wrapping unless that caps
/// their lines. So this holds only what the package doesn't draw, and what iOS's row lacks or only
/// Android reads.
final class const MaterialTextFormFieldData({
  /// M3's supporting text. Forwards to [InputDecoration.helperText].
  final String? helperText,

  /// Forwards to [InputDecoration.prefixText].
  final String? prefixText,

  /// Forwards to [InputDecoration.suffixText].
  final String? suffixText,

  /// Forwards to [InputDecoration.prefixIcon].
  final Widget? prefixIcon,

  /// Forwards to [InputDecoration.suffixIcon], in the error icon's place.
  final Widget? suffixIcon,

  /// Forwards to [TextField.buildCounter].
  final InputCounterWidgetBuilder? buildCounter,

  /// Forwards to [TextField.canRequestFocus].
  final bool canRequestFocus = true,

  /// Forwards to [TextField.clipBehavior].
  final Clip clipBehavior = .hardEdge,

  /// Covers pasting and drag-and-drop of non-text content.
  final ContentInsertionConfiguration? contentInsertionConfiguration,

  /// Left out, the theme's error colour.
  final Color? cursorErrorColor,

  /// Fades the cursor instead of blinking it. Left out, it blinks.
  final bool? cursorOpacityAnimates,

  /// Left out, the cursor is square.
  final Radius? cursorRadius,

  /// {@macro flutter.widgets.scrollable.dragStartBehavior}
  final DragStartBehavior dragStartBehavior = .start,

  /// Lets the keyboard learn from what gets typed here.
  /// Only the Android keyboard reads it ([TextInputConfiguration.enableIMEPersonalizedLearning]).
  final bool enableIMEPersonalizedLearning = true,

  /// Forwards to [TextField.enableSuggestions].
  /// Only the Android keyboard reads it ([TextInputConfiguration.enableSuggestions]).
  final bool enableSuggestions = true,

  /// Groups this field's undo history with other editors sharing the same id.
  final Object groupId = EditableText,

  /// Tells the keyboard which languages to expect.
  final List<Locale>? hintLocales,

  /// Left out, Material works it out from `enabled`.
  final bool? ignorePointers,

  /// The loupe that pops up while dragging the cursor.
  final TextMagnifierConfiguration? magnifierConfiguration,

  /// Blocks or only flags going over [PlatformTextFormField.maxLength]. Left out, upstream picks.
  final MaxLengthEnforcement? maxLengthEnforcement,

  /// Forwards to [TextField.mouseCursor].
  final MouseCursor? mouseCursor,

  /// {@macro flutter.widgets.editableText.onAppPrivateCommand}
  final AppPrivateCommandCallback? onAppPrivateCommand,

  /// Fires [PlatformTextFormField.onTap] even on a field that already has focus.
  final bool onTapAlwaysCalled = false,

  /// Forwards to [TextField.onTapOutside].
  final TapRegionCallback? onTapOutside,

  /// Forwards to [TextField.onTapUpOutside].
  final TapRegionUpCallback? onTapUpOutside,

  /// {@macro flutter.widgets.editableText.scrollController}
  final ScrollController? scrollController,

  /// {@macro flutter.widgets.editableText.selectAllOnFocus}
  final bool? selectAllOnFocus,

  /// Forwards to [TextField.statesController].
  final WidgetStatesController? statesController,

  /// {@macro flutter.widgets.editableText.stylusHandwritingEnabled}
  final bool stylusHandwritingEnabled = EditableText.defaultStylusHandwritingEnabled,

  /// {@macro flutter.widgets.undoHistory.controller}
  final UndoHistoryController? undoController,
}) {
  /// Creates Material-side settings for [PlatformTextFormField].
  this;
}

/// Cupertino-side settings for [PlatformTextFormField], the ones only iOS reads.
final class const CupertinoTextFormFieldData({
  /// Forwards to [CupertinoTextField.keyboardAppearance].
  /// Only the iOS keyboard reads it ([TextInputConfiguration.keyboardAppearance]).
  final Brightness? keyboardAppearance,

  /// `null` draws it like the typed text.
  final TextStyle? placeholderStyle = kDefaultCupertinoTextFormFieldPlaceholderStyle,

  /// Forwards to [CupertinoTextField.smartDashesType].
  /// Only the iOS keyboard reads it ([TextInputConfiguration.smartDashesType]).
  final SmartDashesType? smartDashesType,

  /// Forwards to [CupertinoTextField.smartQuotesType].
  /// Only the iOS keyboard reads it ([TextInputConfiguration.smartQuotesType]).
  final SmartQuotesType? smartQuotesType,
}) {
  /// Creates Cupertino-side settings for [PlatformTextFormField].
  this;
}
