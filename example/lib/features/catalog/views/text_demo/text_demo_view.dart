import 'package:cupertino_ui/cupertino_ui.dart' show OverlayVisibilityMode;
import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';
import 'package:pmvvm/pmvvm.dart';

import '/features/catalog/widgets/demo_card.dart';
import '/features/catalog/widgets/property_editor/bool_knob.dart';
import '/features/catalog/widgets/property_editor/color_knob.dart';
import '/features/catalog/widgets/property_editor/double_knob.dart';
import '/features/catalog/widgets/property_editor/enum_knob.dart';
import '/features/catalog/widgets/property_editor/property_editor.dart';
import '/features/catalog/widgets/property_editor/string_knob.dart';
import 'text_demo_view_model.dart';

/// The Catalog's Text & search section.
class const TextDemoView({required final bool shouldEnable, super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MVVM.builder(
    viewModel: TextDemoViewModel(),
    viewBuilder: (context, viewModel) => Column(
      crossAxisAlignment: .stretch,
      spacing: 16,
      children: [
        DemoCard(
          title: 'PlatformTextField',
          description: 'Change its properties live, and type to see them.',
          child: PropertyEditor(
            preview: PlatformTextField(
              controller: viewModel.playgroundController,
              isEnabled: shouldEnable,
              label: viewModel.textFieldLabel.isEmpty ? null : viewModel.textFieldLabel,
              labelPosition: viewModel.textFieldLabelPosition,
              hintText: viewModel.hintText.isEmpty ? null : viewModel.hintText,
              validity: viewModel.shouldFailCheck ? const .invalid('Try another') : const .valid(),
              cursorColor: viewModel.cursorColor,
              cursorWidth: viewModel.cursorWidth,
              obscureText: viewModel.shouldObscure,
              textAlign: viewModel.textAlign,
              cupertinoTextFieldData: CupertinoTextFieldData(
                style: viewModel.textFieldStyle,
                clearButtonMode: viewModel.clearButtonMode,
              ),
            ),
            knobs: [
              StringKnob(
                label: 'label',
                value: viewModel.textFieldLabel,
                onChanged: viewModel.onTextFieldLabelChanged,
              ),
              EnumKnob<PlatformLabelPosition>(
                label: 'labelPosition',
                value: viewModel.textFieldLabelPosition,
                values: PlatformLabelPosition.values.toSet(),
                onChanged: viewModel.onTextFieldLabelPositionSelected,
              ),
              StringKnob(
                label: 'hintText',
                value: viewModel.hintText,
                onChanged: viewModel.onHintTextChanged,
              ),
              BoolKnob(
                label: 'validity: invalid',
                value: viewModel.shouldFailCheck,
                onChanged: (value) => viewModel.onFailCheckToggled(value: value),
              ),
              ColorKnob(
                label: 'cursorColor',
                value: viewModel.cursorColor,
                onChanged: viewModel.onCursorColorSelected,
                onCleared: () => viewModel.onCursorColorSelected(null),
              ),
              DoubleKnob(
                label: 'cursorWidth',
                min: 1,
                max: 6,
                divisions: 10,
                value: viewModel.cursorWidth,
                onChanged: viewModel.onCursorWidthChanged,
              ),
              BoolKnob(
                label: 'obscureText',
                value: viewModel.shouldObscure,
                onChanged: (value) => viewModel.onObscureToggled(value: value),
              ),
              EnumKnob<TextAlign>(
                label: 'textAlign',
                value: viewModel.textAlign,
                // One line, left to right: left and justify draw like start, right like end.
                values: const {.start, .center, .end},
                onChanged: viewModel.onTextAlignSelected,
              ),
            ],
            cupertinoKnobs: [
              EnumKnob<CupertinoTextFieldStyle>(
                label: 'style',
                value: viewModel.textFieldStyle,
                values: CupertinoTextFieldStyle.values.toSet(),
                onChanged: viewModel.onTextFieldStyleSelected,
              ),
              EnumKnob<OverlayVisibilityMode>(
                label: 'clearButtonMode',
                value: viewModel.clearButtonMode,
                values: OverlayVisibilityMode.values.toSet(),
                onChanged: viewModel.onClearButtonModeSelected,
              ),
            ],
          ),
        ),
        DemoCard(
          title: 'PlatformTextFormField',
          description: 'Validates through a Form. Rows in a section on iOS. A disabled field shows no error.',
          child: PropertyEditor(
            preview: Form(
              key: viewModel.accountFormKey,
              child: Column(
                crossAxisAlignment: .stretch,
                children: [
                  PlatformFormSection(
                    header: const Text('Account'),
                    materialFormSectionData: MaterialFormSectionData(
                      fieldVariant: viewModel.fieldVariant,
                    ),
                    children: [
                      PlatformTextFormField(
                        label: 'Email',
                        labelPosition: viewModel.formLabelPosition,
                        keyboardType: .emailAddress,
                        validator: viewModel.validateEmail,
                        isEnabled: shouldEnable,
                      ),
                      PlatformTextFormField(
                        label: 'Password',
                        labelPosition: viewModel.formLabelPosition,
                        obscureText: true,
                        validator: viewModel.validatePassword,
                        isEnabled: shouldEnable,
                      ),
                      // Not a form field, since iOS's form row has no suffix.
                      PlatformTextField(
                        label: 'PIN',
                        labelPosition: viewModel.formLabelPosition,
                        keyboardType: .number,
                        obscureText: !viewModel.isPinRevealed,
                        isEnabled: shouldEnable,
                        prefix: Icon(PlatformIcons.lock),
                        suffix: PlatformButton.iconOnly(
                          emphasis: .low,
                          label: viewModel.isPinRevealed ? 'Hide PIN' : 'Show PIN',
                          onPressed: viewModel.onPinRevealToggled,
                          icon: Icon(
                            viewModel.isPinRevealed ? PlatformIcons.hide : PlatformIcons.show,
                          ),
                        ),
                      ),
                    ],
                  ),
                  PlatformFormSection(
                    children: [
                      // Stays live, to show that a check skips disabled fields.
                      PlatformActionTile.normal(
                        label: 'Check Account',
                        onPressed: viewModel.onCheckAccountPressed,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            knobs: [
              EnumKnob<PlatformLabelPosition>(
                label: 'labelPosition',
                value: viewModel.formLabelPosition,
                values: PlatformLabelPosition.values.toSet(),
                onChanged: viewModel.onFormLabelPositionSelected,
              ),
            ],
            materialKnobs: [
              EnumKnob<MaterialTextFieldVariant>(
                label: 'fieldVariant',
                value: viewModel.fieldVariant,
                values: MaterialTextFieldVariant.values.toSet(),
                onChanged: viewModel.onFieldVariantSelected,
                onCleared: () => viewModel.onFieldVariantSelected(null),
              ),
            ],
          ),
        ),
        DemoCard(
          title: 'PlatformSearchBar',
          description:
              'Material SearchBar · CupertinoSearchTextField. No disabled look on iOS yet.',
          child: Column(
            crossAxisAlignment: .start,
            spacing: 8,
            children: [
              PlatformSearchBar(
                hintText: 'Search',
                controller: viewModel.searchController,
                onChanged: viewModel.onSearchChanged,
                isEnabled: shouldEnable,
                leading: Icon(PlatformIcons.search),
              ),
              Text(
                viewModel.searchQuery.isEmpty
                    ? 'Type to search…'
                    : 'Query: "${viewModel.searchQuery}"',
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
