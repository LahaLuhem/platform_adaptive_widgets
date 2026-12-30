/// @docImport '/src/dialogs/menu_picker/platform_menu_picker.dart';
/// @docImport '/src/interaction/button/platform_button.dart';
/// @docImport '/src/interaction/form_section/platform_form_section.dart';
library;

import 'dart:ui';

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoColors, CupertinoFormRow, CupertinoTextField;
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show InputDecoration, TextField;

import '/src/foundation/platform_widget_base.dart';
import '/src/interaction/internal/cupertino_outside_label.dart';
import '/src/interaction/internal/enabled_scope.dart';
import '/src/interaction/internal/field_decoration.dart';
import '/src/interaction/internal/form_section_scope.dart';
import '/src/interaction/internal/material_outside_label.dart';
import '/src/interaction/internal/material_section.dart';
import '/src/interaction/internal/upstream_context_menu.dart';
import '/src/interaction/platform_label_position.dart';
import '/src/interaction/text_field/platform_text_field_data.dart';
import '/src/interaction/text_field/platform_validity.dart';
import '/src/utils/internal/deprecation_messages.dart';

/// [TextField] on Material, [CupertinoTextField] on Cupertino, as a row in a [PlatformFormSection] and in
/// its [CupertinoTextFieldData.style] elsewhere. [validity] shows the verdict of whichever form library
/// checks it.
///
/// [hintText], [prefix] and [suffix] sit flat, since they come up constantly. A record's own slot beats the
/// flat one on its look.
///
/// Known Flutter gaps:
///
/// - On Cupertino, the `editing` and `notEditing` modes for the clear button, prefix and suffix go by
///   the text, not focus ([flutter/flutter#195410](https://github.com/flutter/flutter/issues/195410)).
/// - On Cupertino, an empty field with its label inside and no [hintText] reads the label twice
///   ([flutter/flutter#198330](https://github.com/flutter/flutter/issues/198330)).
/// - On Material, an outlined field's floated label sticks out above it
///   ([flutter/flutter#198332](https://github.com/flutter/flutter/issues/198332)).
/// - On Material, a filled field with no label inside it is 48 tall, not 56
///   ([flutter/flutter#198334](https://github.com/flutter/flutter/issues/198334)).
/// - A keyboard still reaches a button in a disabled field, unless it's a [PlatformButton] or
///   [PlatformMenuPicker] ([flutter/flutter#199382](https://github.com/flutter/flutter/issues/199382),
///   [flutter/flutter#199383](https://github.com/flutter/flutter/issues/199383)).
///
/// Guidelines: [M3 text fields](https://m3.material.io/components/text-fields/guidelines),
/// [HIG text fields](https://developer.apple.com/design/human-interface-guidelines/text-fields#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/interaction/text_field/platform_text_field_snippet.dart#platform_text_field}
class const PlatformTextField({
  // ---- Common content slots (flat shared) ----------------------------------
  /// Shown while the field is empty, in the label's place on Cupertino.
  final String? hintText,

  /// Sits before the input, usually an icon. Cupertino keeps it visible at all times by default.
  final Widget? prefix,

  /// Sits after the input, usually an icon, in the error icon's place on Material. Cupertino keeps it
  /// visible at all times by default.
  final Widget? suffix,

  /// Names the field. In it, Material floats it and Cupertino shows it as the placeholder unless there's
  /// a [hintText]. Screen readers read it wherever [labelPosition] puts it. Required from the next major.
  // The analyzer's check misses primary constructors.
  // ignore: invalid_deprecated_optional_annotation
  @Deprecated.optional() final String? label,

  /// Where [label] sits: in the field, or outside it with only [hintText] inside. Outside takes a
  /// [label], and Cupertino can't put one outside a field that [expands], which sits in no form row.
  final PlatformLabelPosition labelPosition = .inside,

  /// Whether the value passed its checks. An invalid one's message shows under the field while it's
  /// enabled, except on an iOS field that [expands]. Leave it out until the field is checked. Once it's
  /// passed, Material keeps a line free for the message.
  final PlatformValidity? validity,

  // ---- Controllers / focus / state -----------------------------------------
  /// Groups this field's undo history with other editors sharing the same id.
  final Object groupId = EditableText,

  /// Forwards to [TextField.controller] on Material and [CupertinoTextField.controller] on Cupertino.
  final TextEditingController? controller,

  /// {@macro flutter.widgets.Focus.focusNode}
  ///
  /// On Material, forwards to [TextField.focusNode].
  final FocusNode? focusNode,

  /// {@macro flutter.widgets.undoHistory.controller}
  final UndoHistoryController? undoController,

  /// Material's nullable `enabled`, as one boolean. `false` also disables each [PlatformButton] and
  /// [PlatformMenuPicker] in the field, but no other button. On iOS the typed text keeps its colour, as
  /// in SwiftUI.
  final bool isEnabled = true,

  /// Still selectable and focusable, just not editable, unlike [isEnabled].
  final bool readOnly = false,

  /// {@macro flutter.widgets.editableText.autofocus}
  final bool autofocus = false,

  // ---- Keyboard / IME -------------------------------------------------------
  /// {@macro flutter.widgets.editableText.keyboardType}
  final TextInputType? keyboardType,

  /// The action key in the keyboard's corner.
  final TextInputAction? textInputAction,

  /// {@macro flutter.widgets.editableText.textCapitalization}
  final TextCapitalization textCapitalization = .none,

  /// {@macro flutter.services.TextInputConfiguration.smartDashesType}
  @Deprecated(kOnlyIosReadsMessage) final SmartDashesType? smartDashesType,

  /// {@macro flutter.services.TextInputConfiguration.smartQuotesType}
  @Deprecated(kOnlyIosReadsMessage) final SmartQuotesType? smartQuotesType,

  /// {@macro flutter.services.TextInputConfiguration.enableSuggestions}
  @Deprecated(kOnlyAndroidReadsMessage) final bool enableSuggestions = true,

  /// `true` to match Cupertino's own default. Material can't tell `true` from `null` anyway.
  final bool autocorrect = true,

  /// Lets the keyboard learn from what gets typed here.
  @Deprecated(kOnlyAndroidReadsMessage) final bool enableIMEPersonalizedLearning = true,

  /// The keyboard's inline predictions, on iOS 17 and later. Left out, iOS keeps them off.
  @Deprecated(kOnlyIosReadsMessage) final bool? enableInlinePrediction,

  /// {@macro flutter.widgets.editableText.stylusHandwritingEnabled}
  final bool stylusHandwritingEnabled = true,

  /// Forwards to [CupertinoTextField.keyboardAppearance].
  @Deprecated(kOnlyIosReadsMessage) final Brightness? keyboardAppearance,

  // ---- Text rendering -------------------------------------------------------
  /// Forwards to [TextField.style] on Material and [CupertinoTextField.style] on Cupertino.
  final TextStyle? style,

  /// {@macro flutter.widgets.editableText.strutStyle}
  final StrutStyle? strutStyle,

  /// {@macro flutter.widgets.editableText.textAlign}
  final TextAlign textAlign = .start,

  /// {@macro cupertino_ui.InputDecorator.textAlignVertical}
  final TextAlignVertical? textAlignVertical,

  /// {@macro flutter.widgets.editableText.textDirection}
  ///
  /// On Material, forwards to [TextField.textDirection].
  final TextDirection? textDirection,

  /// What each character turns into while [obscureText] is on.
  final String obscuringCharacter = '•',

  /// For passwords and the like.
  final bool obscureText = false,

  /// `null` lets the field grow without limit.
  final int? maxLines = 1,

  /// Forwards to [TextField.minLines] on Material and [CupertinoTextField.minLines] on Cupertino.
  final int? minLines,

  /// Fills the parent's height, which needs [maxLines] and [minLines] both `null`.
  final bool expands = false,

  /// Forwards to [TextField.maxLength] on Material and [CupertinoTextField.maxLength] on Cupertino,
  /// which doesn't take [TextField.noMaxLength].
  final int? maxLength,

  /// Blocks or only flags going over [maxLength]. Left out, upstream picks per platform.
  final MaxLengthEnforcement? maxLengthEnforcement,

  /// {@macro flutter.widgets.editableText.inputFormatters}
  final List<TextInputFormatter>? inputFormatters,

  // ---- Cursor ---------------------------------------------------------------
  /// Left out, the field decides from whether it has focus.
  final bool? showCursor,

  /// {@macro flutter.widgets.editableText.cursorWidth}
  final double cursorWidth = 2.0,

  /// Left out, the field sizes it from the text.
  final double? cursorHeight,

  /// Left out, upstream's own per look: square on Material, rounded on Cupertino.
  final Radius? cursorRadius,

  /// Fades the cursor instead of blinking it. Left out, Material blinks and Cupertino fades.
  final bool? cursorOpacityAnimates,

  /// Forwards to [TextField.cursorColor] on Material and [CupertinoTextField.cursorColor] on Cupertino.
  final Color? cursorColor,

  // ---- Selection ------------------------------------------------------------
  /// Forwards to [TextField.selectionHeightStyle] on Material and [CupertinoTextField.selectionHeightStyle]
  /// on Cupertino.
  final BoxHeightStyle? selectionHeightStyle,

  /// Forwards to [TextField.selectionWidthStyle] on Material and [CupertinoTextField.selectionWidthStyle]
  /// on Cupertino.
  final BoxWidthStyle? selectionWidthStyle,

  /// Lets the user select and copy text. Left out, upstream allows it but in a read-only password field.
  final bool? enableInteractiveSelection,

  /// {@macro flutter.widgets.editableText.selectAllOnFocus}
  final bool? selectAllOnFocus,

  /// {@macro flutter.widgets.editableText.selectionControls}
  final TextSelectionControls? selectionControls,

  // ---- Callbacks ------------------------------------------------------------
  /// Forwards to [TextField.onChanged] on Material and [CupertinoTextField.onChanged] on Cupertino.
  final ValueChanged<String>? onChanged,

  /// {@macro flutter.widgets.editableText.onEditingComplete}
  final VoidCallback? onEditingComplete,

  /// Forwards to [TextField.onSubmitted] on Material and [CupertinoTextField.onSubmitted] on Cupertino.
  final ValueChanged<String>? onSubmitted,

  /// Forwards to [TextField.onTap] on Material and [CupertinoTextField.onTap] on Cupertino.
  final GestureTapCallback? onTap,

  /// {@macro flutter.widgets.editableText.onTapOutside}
  ///
  /// On Material, forwards to [TextField.onTapOutside].
  final TapRegionCallback? onTapOutside,

  /// {@macro flutter.widgets.editableText.onTapUpOutside}
  ///
  /// Known Flutter gap: never runs on Cupertino
  /// ([flutter/flutter#199111](https://github.com/flutter/flutter/issues/199111)).
  final TapRegionUpCallback? onTapUpOutside,

  // ---- Scrolling / layout ---------------------------------------------------
  /// {@macro flutter.widgets.editableText.scrollController}
  final ScrollController? scrollController,

  /// {@macro flutter.widgets.editableText.scrollPhysics}
  final ScrollPhysics? scrollPhysics,

  /// How much room to keep around the cursor when scrolling it into view.
  final EdgeInsets scrollPadding = const .all(20),

  /// {@macro flutter.widgets.scrollable.dragStartBehavior}
  final DragStartBehavior dragStartBehavior = .start,

  /// Forwards to [TextField.clipBehavior] on Material and [CupertinoTextField.clipBehavior] on Cupertino.
  final Clip clipBehavior = .hardEdge,

  // ---- Autofill / context ---------------------------------------------------
  /// Tells the OS autofill service what kind of value goes here. `null` turns autofill off.
  final Iterable<String>? autofillHints = const [],

  /// Covers pasting and drag-and-drop of non-text content.
  final ContentInsertionConfiguration? contentInsertionConfiguration,

  /// {@macro cupertino_ui.textfield.restorationId}
  final String? restorationId,

  /// Left out, each look shows its own upstream menu. `null` turns it off.
  final EditableTextContextMenuBuilder? contextMenuBuilder = upstreamContextMenu,

  /// Forwards to [TextField.spellCheckConfiguration] on Material and [CupertinoTextField.spellCheckConfiguration]
  /// on Cupertino.
  final SpellCheckConfiguration? spellCheckConfiguration,

  /// The loupe that pops up while dragging the cursor.
  final TextMagnifierConfiguration? magnifierConfiguration,

  // ---- Per-platform records -------------------------------------------------
  /// Material's own settings.
  final MaterialTextFieldData materialTextFieldData = const MaterialTextFieldData(),

  /// Cupertino's own settings.
  final CupertinoTextFieldData cupertinoTextFieldData = const CupertinoTextFieldData(),
  super.widgetKey,
  super.key,
}) extends PlatformWidgetKeyedBase {
  /// Creates a platform-adaptive text field.
  this
    : assert(labelPosition == .inside || label != null, 'A label outside the field needs a label.');

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) {
    final outsideLabel = _outsideLabel;

    final materialTextField = TextField(
      key: widgetKey,
      groupId: groupId,
      controller: controller,
      focusNode: focusNode,
      undoController: undoController,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textAlignVertical: textAlignVertical,
      textDirection: textDirection,
      readOnly: readOnly,
      showCursor: showCursor,
      autofocus: autofocus,
      obscuringCharacter: obscuringCharacter,
      obscureText: obscureText,
      autocorrect: autocorrect,
      enableSuggestions: materialTextFieldData.enableSuggestions && enableSuggestions,
      maxLines: maxLines,
      minLines: minLines,
      expands: expands,
      maxLength: maxLength,
      maxLengthEnforcement: maxLengthEnforcement,
      onChanged: onChanged,
      onEditingComplete: onEditingComplete,
      onSubmitted: onSubmitted,
      inputFormatters: inputFormatters,
      enabled: isEnabled,
      cursorWidth: cursorWidth,
      cursorHeight: cursorHeight,
      cursorRadius: cursorRadius,
      cursorOpacityAnimates: cursorOpacityAnimates,
      cursorColor: cursorColor,
      selectionHeightStyle: selectionHeightStyle,
      selectionWidthStyle: selectionWidthStyle,
      scrollPadding: scrollPadding,
      dragStartBehavior: dragStartBehavior,
      enableInteractiveSelection: enableInteractiveSelection,
      selectAllOnFocus: selectAllOnFocus,
      selectionControls: selectionControls,
      onTap: onTap,
      onTapOutside: onTapOutside,
      onTapUpOutside: onTapUpOutside,
      scrollController: scrollController,
      scrollPhysics: scrollPhysics,
      autofillHints: autofillHints,
      contentInsertionConfiguration: contentInsertionConfiguration,
      clipBehavior: clipBehavior,
      restorationId: restorationId,
      stylusHandwritingEnabled: stylusHandwritingEnabled,
      enableIMEPersonalizedLearning:
          materialTextFieldData.enableIMEPersonalizedLearning && enableIMEPersonalizedLearning,
      contextMenuBuilder: contextMenuBuilder,
      spellCheckConfiguration: spellCheckConfiguration,
      magnifierConfiguration: magnifierConfiguration,
      buildCounter: materialTextFieldData.buildCounter,
      canRequestFocus: materialTextFieldData.canRequestFocus,
      cursorErrorColor: materialTextFieldData.cursorErrorColor,
      decoration:
          InputDecoration(
            labelText: outsideLabel != null ? null : label,
            hintText: hintText,
            helperText: materialTextFieldData.helperText,
            prefixText: materialTextFieldData.prefixText,
            suffixText: materialTextFieldData.suffixText,
            prefixIcon: prefix,
            suffixIcon: suffix,
            errorText: _shownError,
          ).withPackageLook(
            context,
            keepsSupportingLine: validity != null,
            hasError: _shownError != null,
          ),
      hintLocales: materialTextFieldData.hintLocales,
      ignorePointers: materialTextFieldData.ignorePointers,
      mouseCursor: materialTextFieldData.mouseCursor,
      onAppPrivateCommand: materialTextFieldData.onAppPrivateCommand,
      onTapAlwaysCalled: materialTextFieldData.onTapAlwaysCalled,
      statesController: materialTextFieldData.statesController,
    );
    final labelledTextField = outsideLabel == null
        ? materialTextField
        : MaterialOutsideLabel(label: outsideLabel, isEnabled: isEnabled, field: materialTextField);

    return EnabledScope(
      isEnabled: isEnabled,
      // Rows pad themselves in a section, as Android's own list rows do.
      child: !FormSectionScope.contains(context)
          ? labelledTextField
          : Padding(padding: kFormSectionInset, child: labelledTextField),
    );
  }

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) {
    final isInSection = FormSectionScope.contains(context);
    final label = this.label;
    final outsideLabel = _outsideLabel;
    final shownError = _shownError;
    final onTapUpOutside = this.onTapUpOutside;

    final cupertinoTextField = CupertinoTextField(
      key: widgetKey,
      groupId: groupId,
      controller: controller,
      focusNode: focusNode,
      undoController: undoController,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textAlignVertical: textAlignVertical,
      textDirection: textDirection,
      readOnly: readOnly,
      showCursor: showCursor,
      autofocus: autofocus,
      obscuringCharacter: obscuringCharacter,
      obscureText: obscureText,
      autocorrect: autocorrect,
      smartDashesType: cupertinoTextFieldData.smartDashesType ?? smartDashesType,
      smartQuotesType: cupertinoTextFieldData.smartQuotesType ?? smartQuotesType,
      maxLines: maxLines,
      minLines: minLines,
      expands: expands,
      maxLength: maxLength,
      maxLengthEnforcement: maxLengthEnforcement,
      onChanged: onChanged,
      onEditingComplete: onEditingComplete,
      onSubmitted: onSubmitted,
      inputFormatters: inputFormatters,
      enabled: isEnabled,
      cursorWidth: cursorWidth,
      cursorHeight: cursorHeight,
      // cupertino_ui takes no null for these 2.
      cursorRadius: cursorRadius ?? const CupertinoTextField().cursorRadius,
      cursorOpacityAnimates:
          cursorOpacityAnimates ?? const CupertinoTextField().cursorOpacityAnimates,
      cursorColor: cursorColor,
      selectionHeightStyle: selectionHeightStyle,
      selectionWidthStyle: selectionWidthStyle,
      keyboardAppearance: cupertinoTextFieldData.keyboardAppearance ?? keyboardAppearance,
      scrollPadding: scrollPadding,
      dragStartBehavior: dragStartBehavior,
      enableInteractiveSelection: enableInteractiveSelection,
      selectAllOnFocus: selectAllOnFocus,
      selectionControls: selectionControls,
      onTap: onTap,
      onTapOutside: onTapOutside,
      onTapUpOutside: onTapUpOutside == null
          ? null
          // Never runs until https://github.com/flutter/flutter/issues/199111 is fixed.
          : (event) => onTapUpOutside(event.toPointerUpEvent()), // coverage:ignore-line
      scrollController: scrollController,
      scrollPhysics: scrollPhysics,
      autofillHints: autofillHints,
      contentInsertionConfiguration: contentInsertionConfiguration,
      clipBehavior: clipBehavior,
      restorationId: restorationId,
      stylusHandwritingEnabled: stylusHandwritingEnabled,
      enableInlinePrediction:
          cupertinoTextFieldData.enableInlinePrediction ?? enableInlinePrediction,
      contextMenuBuilder: contextMenuBuilder,
      spellCheckConfiguration: spellCheckConfiguration,
      magnifierConfiguration: magnifierConfiguration,
      // In a section its row draws the field.
      decoration:
          (isInSection ? CupertinoTextFieldStyle.plain : cupertinoTextFieldData.style).decoration,
      clearButtonMode: cupertinoTextFieldData.clearButtonMode,
      clearButtonSemanticLabel: cupertinoTextFieldData.clearButtonSemanticLabel,
      crossAxisAlignment: cupertinoTextFieldData.crossAxisAlignment,
      padding: cupertinoTextFieldData.padding,
      placeholder:
          cupertinoTextFieldData.placeholder ?? hintText ?? (outsideLabel == null ? label : null),
      placeholderStyle: cupertinoTextFieldData.placeholderStyle,
      prefix: cupertinoTextFieldData.prefix ?? prefix,
      prefixMode: cupertinoTextFieldData.prefixMode,
      suffix: cupertinoTextFieldData.suffix ?? suffix,
      suffixMode: cupertinoTextFieldData.suffixMode,
    );

    final Widget placedTextField;
    if (expands) {
      assert(
        validity == null,
        "An expanding field can't show an error on iOS: cupertino_ui's form row stops it expanding.",
      );
      assert(
        labelPosition == .inside,
        "An expanding field can't take a label outside it on iOS: cupertino_ui's form row stops it "
        'expanding.',
      );
      placedTextField = cupertinoTextField;
    } else {
      // The row keeps the field in one place whether or not an error shows, so typing isn't lost.
      final cupertinoFormRow = CupertinoFormRow(
        padding: isInSection ? null : .zero,
        prefix: outsideLabel == null
            ? null
            : CupertinoOutsideLabel(label: outsideLabel, isInSection: isInSection),
        error: shownError == null ? null : Text(shownError),
        child: cupertinoTextField,
      );
      // Off a section the row would stretch to fill bounded space.
      placedTextField = isInSection
          ? cupertinoFormRow
          : Column(mainAxisSize: .min, children: [cupertinoFormRow]);
    }

    return EnabledScope(
      isEnabled: isEnabled,
      // material_ui's field greys its icons by itself, cupertino_ui's doesn't. The text stays as it is, since
      // that grey is the placeholder's and a filled field would look empty.
      child: IconTheme.merge(
        data: IconThemeData(
          color: isEnabled ? null : CupertinoColors.tertiaryLabel.resolveFrom(context),
        ),
        // cupertino_ui names the field by its placeholder alone, which drops out once there's text
        // (https://github.com/flutter/flutter/issues/198330).
        child: label == null ? placedTextField : Semantics(label: label, child: placedTextField),
      ),
    );
  }

  /// [label] while it sits outside the field.
  String? get _outsideLabel => labelPosition != .outside ? null : label;

  /// An invalid [validity]'s message, while the field is enabled.
  String? get _shownError {
    final validity = this.validity;

    return !isEnabled || validity is! InvalidValidity ? null : validity.message;
  }
}

// No test can reach it until https://github.com/flutter/flutter/issues/199111 is fixed.
// coverage:ignore-start
/// Cupertino's `onTapUpOutside` passes a tap-down event, despite its name.
extension _PointerEventConversionExtension on PointerDownEvent {
  PointerUpEvent toPointerUpEvent() => PointerUpEvent(
    pointer: pointer,
    kind: kind,
    device: device,
    embedderId: embedderId,
    position: position,
    buttons: buttons,
    obscured: obscured,
    pressure: pressure,
    pressureMin: pressureMin,
    pressureMax: pressureMax,
    distance: distance,
    distanceMax: distanceMax,
    radiusMajor: radiusMajor,
    radiusMinor: radiusMinor,
    radiusMin: radiusMin,
    radiusMax: radiusMax,
    orientation: orientation,
    tilt: tilt,
    size: size,
    timeStamp: timeStamp,
    viewId: viewId,
  );
}
// coverage:ignore-end
