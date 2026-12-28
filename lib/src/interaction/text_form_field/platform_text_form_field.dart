/// @docImport '/src/dialogs/menu_picker/platform_menu_picker.dart';
/// @docImport '/src/interaction/button/platform_button.dart';
/// @docImport '/src/interaction/form_section/platform_form_section.dart';
/// @docImport '/src/interaction/text_field/platform_text_field.dart';
library;

import 'dart:ui' show BoxHeightStyle, BoxWidthStyle;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField, CupertinoTextFormFieldRow;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '/src/foundation/platform_widget_base.dart';
import '/src/interaction/internal/cupertino_outside_label.dart';
import '/src/interaction/internal/enabled_scope.dart';
import '/src/interaction/internal/error_state_builder.dart';
import '/src/interaction/internal/field_decoration.dart';
import '/src/interaction/internal/form_section_scope.dart';
import '/src/interaction/internal/material_outside_label.dart';
import '/src/interaction/internal/material_section.dart';
import '/src/interaction/internal/upstream_context_menu.dart';
import '/src/interaction/platform_label_position.dart';
import '/src/interaction/text_field/platform_text_field_data.dart';
import '/src/interaction/text_form_field/platform_text_form_field_data.dart';

/// Validates through Flutter's [Form]: [TextFormField] on Material, [CupertinoTextFormFieldRow] on
/// Cupertino, as a row in a [PlatformFormSection] and a bordered field elsewhere, as SwiftUI's does.
///
/// Known Flutter gaps:
///
/// - On Cupertino, the form row takes only part of its text field's settings, the clear button among
///   them ([flutter/flutter#198329](https://github.com/flutter/flutter/issues/198329)).
/// - On Cupertino, an empty field with its label inside and no [hintText] reads the label twice
///   ([flutter/flutter#198330](https://github.com/flutter/flutter/issues/198330)).
/// - On Material, an outlined field's floated label sticks out above it
///   ([flutter/flutter#198332](https://github.com/flutter/flutter/issues/198332)).
/// - On Material, a filled field with its label outside is 48 tall, not 56
///   ([flutter/flutter#198334](https://github.com/flutter/flutter/issues/198334)).
/// - On Material, a keyboard still reaches a button in a disabled field, unless it's a [PlatformButton]
///   or [PlatformMenuPicker] ([flutter/flutter#199382](https://github.com/flutter/flutter/issues/199382)).
///
/// Guidelines: [M3 text fields](https://m3.material.io/components/text-fields/guidelines),
/// [HIG text fields](https://developer.apple.com/design/human-interface-guidelines/text-fields#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/interaction/text_form_field/platform_text_form_field_snippet.dart#platform_text_form_field}
class const PlatformTextFormField({
  /// Names the field. In it, Material floats it and Cupertino shows it as the placeholder unless there's
  /// a [hintText]. Screen readers read it wherever [labelPosition] puts it.
  required final String label,

  /// Shown while the field is empty, in the label's place on Cupertino.
  final String? hintText,

  /// Where [label] sits: in the field, or outside it with only [hintText] inside.
  final PlatformLabelPosition labelPosition = .inside,

  // ---- Form -----------------------------------------------------------------
  /// Forwards to [TextFormField.controller] on Material and [CupertinoTextFormFieldRow.controller] on
  /// Cupertino.
  final TextEditingController? controller,

  /// Forwards to [FormField.initialValue]. Leave it out when there's a [controller].
  final String? initialValue,

  /// Forwards to [FormField.validator], only while the field is enabled, so a disabled one shows no
  /// error. Material keeps a line free for its message from the start.
  final FormFieldValidator<String>? validator,

  /// Forwards to [FormField.onSaved].
  final FormFieldSetter<String>? onSaved,

  /// {@macro flutter.widgets.FormField.autovalidateMode}
  final AutovalidateMode autovalidateMode = .disabled,

  // ---- Focus / state --------------------------------------------------------
  /// {@macro flutter.widgets.Focus.focusNode}
  ///
  /// On Material, forwards to [TextField.focusNode].
  final FocusNode? focusNode,

  /// Upstream's nullable `enabled`, as one boolean. Disables the same as [PlatformTextField.isEnabled].
  final bool isEnabled = true,

  /// Still selectable and focusable, just not editable, unlike [isEnabled].
  final bool readOnly = false,

  /// {@macro flutter.widgets.editableText.autofocus}
  final bool autofocus = false,

  // ---- Keyboard -------------------------------------------------------------
  /// {@macro flutter.widgets.editableText.keyboardType}
  final TextInputType? keyboardType,

  /// The action key in the keyboard's corner.
  final TextInputAction? textInputAction,

  /// {@macro flutter.widgets.editableText.textCapitalization}
  final TextCapitalization textCapitalization = .none,

  /// Forwards to [TextField.autocorrect] on Material and [CupertinoTextField.autocorrect] on Cupertino.
  final bool autocorrect = true,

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

  /// {@macro flutter.widgets.editableText.inputFormatters}
  final List<TextInputFormatter>? inputFormatters,

  // ---- Cursor and selection -------------------------------------------------
  /// Left out, the field decides from whether it has focus.
  final bool? showCursor,

  /// {@macro flutter.widgets.editableText.cursorWidth}
  final double cursorWidth = 2.0,

  /// Left out, the field sizes it from the text.
  final double? cursorHeight,

  /// Forwards to [TextField.cursorColor] on Material and [CupertinoTextField.cursorColor] on Cupertino.
  final Color? cursorColor,

  /// Forwards to [TextField.selectionHeightStyle] on Material and [CupertinoTextField.selectionHeightStyle]
  /// on Cupertino.
  final BoxHeightStyle? selectionHeightStyle,

  /// Forwards to [TextField.selectionWidthStyle] on Material and [CupertinoTextField.selectionWidthStyle]
  /// on Cupertino.
  final BoxWidthStyle? selectionWidthStyle,

  /// Lets the user select and copy text. Left out, each upstream decides.
  final bool? enableInteractiveSelection,

  /// {@macro flutter.widgets.editableText.selectionControls}
  final TextSelectionControls? selectionControls,

  // ---- Callbacks ------------------------------------------------------------
  /// {@macro cupertino_ui.TextFormField.onChanged}
  final ValueChanged<String>? onChanged,

  /// Forwards to [TextField.onTap] on Material and [CupertinoTextField.onTap] on Cupertino.
  final GestureTapCallback? onTap,

  /// Forwards to [TextField.onEditingComplete] on Material and [CupertinoTextField.onEditingComplete] on
  /// Cupertino.
  final VoidCallback? onEditingComplete,

  /// Forwards to [TextField.onSubmitted] on Material and [CupertinoTextField.onSubmitted] on Cupertino.
  final ValueChanged<String>? onFieldSubmitted,

  // ---- Scrolling, autofill, context -----------------------------------------
  /// How much room to keep around the cursor when scrolling it into view.
  final EdgeInsets scrollPadding = const .all(20),

  /// {@macro flutter.widgets.editableText.scrollPhysics}
  final ScrollPhysics? scrollPhysics,

  /// Tells the OS autofill service what kind of value goes here. Left out, autofill stays off.
  final Iterable<String>? autofillHints,

  /// {@macro cupertino_ui.textfield.restorationId}
  final String? restorationId,

  /// Left out, each look shows its own upstream menu. `null` turns it off.
  final EditableTextContextMenuBuilder? contextMenuBuilder = upstreamContextMenu,

  /// Forwards to [TextField.spellCheckConfiguration] on Material and
  /// [CupertinoTextField.spellCheckConfiguration] on Cupertino.
  final SpellCheckConfiguration? spellCheckConfiguration,

  // ---- Per-platform records -------------------------------------------------
  /// Material's supporting text, affixes and icons, and the settings iOS's row lacks.
  final MaterialTextFormFieldData materialTextFormFieldData = const MaterialTextFormFieldData(),

  /// What only iOS reads.
  final CupertinoTextFormFieldData cupertinoTextFormFieldData = const CupertinoTextFormFieldData(),
  super.widgetKey,
  super.key,
}) extends PlatformWidgetKeyedBase {
  /// Creates a platform-adaptive text field that validates through a [Form].
  this;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) {
    final isLabelOutside = labelPosition == .outside;
    final materialTextFormField = ErrorStateBuilder(
      statesController: materialTextFormFieldData.statesController,
      builder: (statesController, hasError) => TextFormField(
        key: widgetKey,
        controller: controller,
        initialValue: initialValue,
        // Flutter's Form validates disabled fields too (https://github.com/flutter/flutter/issues/198331).
        validator: isEnabled ? validator : null,
        onSaved: onSaved,
        autovalidateMode: autovalidateMode,
        focusNode: focusNode,
        enabled: isEnabled,
        readOnly: readOnly,
        autofocus: autofocus,
        keyboardType: keyboardType,
        textInputAction: textInputAction,
        textCapitalization: textCapitalization,
        autocorrect: autocorrect,
        style: style,
        strutStyle: strutStyle,
        textAlign: textAlign,
        textAlignVertical: textAlignVertical,
        textDirection: textDirection,
        obscuringCharacter: obscuringCharacter,
        obscureText: obscureText,
        maxLines: maxLines,
        minLines: minLines,
        expands: expands,
        maxLength: maxLength,
        inputFormatters: inputFormatters,
        showCursor: showCursor,
        cursorWidth: cursorWidth,
        cursorHeight: cursorHeight,
        cursorColor: cursorColor,
        selectionHeightStyle: selectionHeightStyle,
        selectionWidthStyle: selectionWidthStyle,
        enableInteractiveSelection: enableInteractiveSelection,
        selectionControls: selectionControls,
        onChanged: onChanged,
        onTap: onTap,
        onEditingComplete: onEditingComplete,
        onFieldSubmitted: onFieldSubmitted,
        scrollPadding: scrollPadding,
        scrollPhysics: scrollPhysics,
        autofillHints: autofillHints,
        restorationId: restorationId,
        contextMenuBuilder: contextMenuBuilder,
        spellCheckConfiguration: spellCheckConfiguration,
        decoration: InputDecoration(
          labelText: isLabelOutside ? null : label,
          hintText: hintText,
          helperText: materialTextFormFieldData.helperText,
          prefixText: materialTextFormFieldData.prefixText,
          suffixText: materialTextFormFieldData.suffixText,
          prefixIcon: materialTextFormFieldData.prefixIcon,
          suffixIcon: materialTextFormFieldData.suffixIcon,
        ).withPackageLook(context, keepsSupportingLine: validator != null, hasError: hasError),
        buildCounter: materialTextFormFieldData.buildCounter,
        canRequestFocus: materialTextFormFieldData.canRequestFocus,
        clipBehavior: materialTextFormFieldData.clipBehavior,
        contentInsertionConfiguration: materialTextFormFieldData.contentInsertionConfiguration,
        cursorErrorColor: materialTextFormFieldData.cursorErrorColor,
        cursorOpacityAnimates: materialTextFormFieldData.cursorOpacityAnimates,
        cursorRadius: materialTextFormFieldData.cursorRadius,
        dragStartBehavior: materialTextFormFieldData.dragStartBehavior,
        enableIMEPersonalizedLearning: materialTextFormFieldData.enableIMEPersonalizedLearning,
        enableSuggestions: materialTextFormFieldData.enableSuggestions,
        groupId: materialTextFormFieldData.groupId,
        hintLocales: materialTextFormFieldData.hintLocales,
        ignorePointers: materialTextFormFieldData.ignorePointers,
        magnifierConfiguration: materialTextFormFieldData.magnifierConfiguration,
        maxLengthEnforcement: materialTextFormFieldData.maxLengthEnforcement,
        mouseCursor: materialTextFormFieldData.mouseCursor,
        onAppPrivateCommand: materialTextFormFieldData.onAppPrivateCommand,
        onTapAlwaysCalled: materialTextFormFieldData.onTapAlwaysCalled,
        onTapOutside: materialTextFormFieldData.onTapOutside,
        onTapUpOutside: materialTextFormFieldData.onTapUpOutside,
        scrollController: materialTextFormFieldData.scrollController,
        selectAllOnFocus: materialTextFormFieldData.selectAllOnFocus,
        statesController: statesController,
        stylusHandwritingEnabled: materialTextFormFieldData.stylusHandwritingEnabled,
        undoController: materialTextFormFieldData.undoController,
      ),
    );
    final labelledTextFormField = !isLabelOutside
        ? materialTextFormField
        : MaterialOutsideLabel(label: label, isEnabled: isEnabled, field: materialTextFormField);

    return EnabledScope(
      isEnabled: isEnabled,
      // Rows pad themselves in a section, as Android's own list rows do.
      child: !FormSectionScope.contains(context)
          ? labelledTextFormField
          : Padding(padding: kFormSectionInset, child: labelledTextFormField),
    );
  }

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) {
    final isInSection = FormSectionScope.contains(context);
    final isLabelOutside = labelPosition == .outside;

    final cupertinoTextFormFieldRow = CupertinoTextFormFieldRow(
      key: widgetKey,
      prefix: isLabelOutside ? CupertinoOutsideLabel(label: label, isInSection: isInSection) : null,
      controller: controller,
      initialValue: initialValue,
      // Flutter's Form validates disabled fields too (https://github.com/flutter/flutter/issues/198331),
      // and the row never tells its FormField it's disabled (https://github.com/flutter/flutter/issues/198328).
      validator: isEnabled ? validator : null,
      onSaved: onSaved,
      autovalidateMode: autovalidateMode,
      focusNode: focusNode,
      enabled: isEnabled,
      readOnly: readOnly,
      autofocus: autofocus,
      keyboardType: keyboardType,
      textInputAction: textInputAction,
      textCapitalization: textCapitalization,
      autocorrect: autocorrect,
      style: style,
      strutStyle: strutStyle,
      textAlign: textAlign,
      textAlignVertical: textAlignVertical,
      textDirection: textDirection,
      obscuringCharacter: obscuringCharacter,
      obscureText: obscureText,
      maxLines: maxLines,
      minLines: minLines,
      expands: expands,
      maxLength: maxLength,
      inputFormatters: inputFormatters,
      showCursor: showCursor,
      cursorWidth: cursorWidth,
      cursorHeight: cursorHeight,
      cursorColor: cursorColor,
      selectionHeightStyle: selectionHeightStyle,
      selectionWidthStyle: selectionWidthStyle,
      // cupertino_ui takes no null here.
      enableInteractiveSelection: enableInteractiveSelection ?? true,
      selectionControls: selectionControls,
      onChanged: onChanged,
      onTap: onTap,
      onEditingComplete: onEditingComplete,
      onFieldSubmitted: onFieldSubmitted,
      scrollPadding: scrollPadding,
      scrollPhysics: scrollPhysics,
      autofillHints: autofillHints,
      restorationId: restorationId,
      contextMenuBuilder: contextMenuBuilder,
      spellCheckConfiguration: spellCheckConfiguration,
      placeholder: isLabelOutside ? hintText : hintText ?? label,
      decoration: (isInSection ? CupertinoTextFieldStyle.plain : CupertinoTextFieldStyle.bordered)
          .decoration,
      padding: isInSection ? null : .zero,
      keyboardAppearance: cupertinoTextFormFieldData.keyboardAppearance,
      placeholderStyle: cupertinoTextFormFieldData.placeholderStyle,
      smartDashesType: cupertinoTextFormFieldData.smartDashesType,
      smartQuotesType: cupertinoTextFormFieldData.smartQuotesType,
    );

    return Semantics(
      // cupertino_ui names the field by its placeholder alone, which drops out once there's text
      // (https://github.com/flutter/flutter/issues/198330).
      label: label,
      // Off a section the row would stretch to fill bounded space.
      child: isInSection
          ? cupertinoTextFormFieldRow
          : Column(mainAxisSize: .min, children: [cupertinoTextFormFieldRow]),
    );
  }
}
