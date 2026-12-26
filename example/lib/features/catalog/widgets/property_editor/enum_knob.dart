import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

/// A [PlatformMenuPicker] knob, labelling each option with the value's `name`. A nullable [T] adds "left
/// out", which leaves the widget its own default.
class const EnumKnob<T extends Enum?>({
  required final String label,
  required final T value,
  required final Set<T> values,
  required final ValueChanged<T> onChanged,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PlatformMenuPicker<({T value})>(
    // Records, since the picker takes no null item for "left out".
    items: {if (null is T) (value: null as T), for (final value in values) (value: value)},
    currentValue: (value: value),
    labelText: label,
    onSelected: (choice) => onChanged(choice.value),
    menuPickerItemTransformer: (choice) => MenuPickerItem(label: choice.value?.name ?? 'left out'),
  );
}
