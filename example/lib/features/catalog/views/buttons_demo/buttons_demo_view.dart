import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoButtonSize;
import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';
import 'package:pmvvm/pmvvm.dart';

import '/features/catalog/data/enums/button_shape.dart';
import '/features/catalog/widgets/demo_card.dart';
import '/features/catalog/widgets/property_editor/color_knob.dart';
import '/features/catalog/widgets/property_editor/double_knob.dart';
import '/features/catalog/widgets/property_editor/enum_knob.dart';
import '/features/catalog/widgets/property_editor/property_editor.dart';
import '/features/catalog/widgets/property_editor/segment_knob.dart';
import 'buttons_demo_view_model.dart';

/// A live `PlatformButton` playground. Only Cupertino gets a platform panel here, since Material puts
/// its whole surface behind `ButtonStyle` and there are no individual fields to knob.
class const ButtonsDemoView({required final bool shouldEnable, super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MVVM.builder(
    viewModel: ButtonsDemoViewModel(),
    viewBuilder: (context, viewModel) {
      final cupertinoData = CupertinoButtonData(
        color: viewModel.cupertinoColor,
        foregroundColor: viewModel.cupertinoForegroundColor,
        pressedOpacity: viewModel.cupertinoPressedOpacity,
        sizeStyle: viewModel.cupertinoSizeStyle,
      );
      final addIcon = Icon(PlatformIcons.add);
      Future<void> onPressed() => viewModel.onButtonPressed('Playground');

      return Column(
        crossAxisAlignment: .stretch,
        spacing: 16,
        children: [
          DemoCard(
            title: 'PlatformButton',
            description:
                'Ranks the same on both platforms. A delete or a discard turns red on both.',
            child: PropertyEditor(
              preview: switch (viewModel.shape) {
                .child => PlatformButton(
                  onPressed: onPressed,
                  isEnabled: shouldEnable,
                  emphasis: viewModel.emphasis,
                  actionKind: viewModel.actionKind,
                  cupertinoButtonData: cupertinoData,
                  child: const Text('Button'),
                ),
                .icon => PlatformButton.icon(
                  onPressed: onPressed,
                  isEnabled: shouldEnable,
                  emphasis: viewModel.emphasis,
                  actionKind: viewModel.actionKind,
                  cupertinoButtonData: cupertinoData,
                  icon: addIcon,
                  label: const Text('Add'),
                ),
                .iconOnly => PlatformButton.iconOnly(
                  onPressed: onPressed,
                  isEnabled: shouldEnable,
                  emphasis: viewModel.emphasis,
                  actionKind: viewModel.actionKind,
                  cupertinoButtonData: cupertinoData,
                  icon: addIcon,
                  label: 'Add',
                ),
              },
              knobs: [
                EnumKnob<PlatformButtonEmphasis>(
                  label: 'emphasis',
                  value: viewModel.emphasis,
                  values: PlatformButtonEmphasis.values.toSet(),
                  onChanged: viewModel.onEmphasisSelected,
                ),
                SegmentKnob<ButtonShape>(
                  label: 'shape',
                  value: viewModel.shape,
                  values: ButtonShape.values.toSet(),
                  onChanged: viewModel.onShapeChanged,
                ),
                SegmentKnob<PlatformActionKind>(
                  label: 'actionKind',
                  value: viewModel.actionKind,
                  // A discard draws like a delete here. The alert card shows where they differ.
                  values: const {.normal, .delete},
                  onChanged: viewModel.onActionKindChanged,
                ),
              ],
              cupertinoKnobs: [
                ColorKnob(
                  label: 'color',
                  value: viewModel.cupertinoColor,
                  onChanged: viewModel.onCupertinoColorSelected,
                  onCleared: () => viewModel.onCupertinoColorSelected(null),
                ),
                ColorKnob(
                  label: 'foregroundColor',
                  value: viewModel.cupertinoForegroundColor,
                  onChanged: viewModel.onCupertinoForegroundColorSelected,
                  onCleared: () => viewModel.onCupertinoForegroundColorSelected(null),
                ),
                DoubleKnob(
                  label: 'pressedOpacity',
                  min: 0,
                  max: 1,
                  divisions: 10,
                  value: viewModel.cupertinoPressedOpacity,
                  onChanged: viewModel.onCupertinoPressedOpacityChanged,
                ),
                EnumKnob<CupertinoButtonSize>(
                  label: 'sizeStyle',
                  value: viewModel.cupertinoSizeStyle,
                  values: CupertinoButtonSize.values.toSet(),
                  onChanged: viewModel.onCupertinoSizeStyleSelected,
                ),
              ],
            ),
          ),
          DemoCard(
            title: 'Slow work',
            description:
                'Takes 2 seconds. It ignores taps right away, and shows a spinner after 200 ms.',
            child: PlatformButton.icon(
              onPressed: viewModel.onPrintPressed,
              isBusy: viewModel.isPrinting,
              isEnabled: shouldEnable,
              emphasis: .medium,
              icon: Icon(PlatformIcons.printFill),
              label: const Text('Print label'),
            ),
          ),
        ],
      );
    },
  );
}
