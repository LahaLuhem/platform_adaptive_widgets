/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
///
/// @docImport '/src/dialogs/date_picker/platform_date_picker.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePickerMode;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay, showTimePicker;

import '/src/dialogs/date_picker/platform_date_picker_data.dart';
import '/src/dialogs/internal/const_values.dart';
import '/src/dialogs/internal/cupertino_picker_popup.dart';
import '/src/dialogs/time_picker/platform_time_picker_data.dart';
import '/src/extensions/time_of_day_extensions.dart';
import '/src/utils/design_language.dart';

/// Shows a time picker. [showTimePicker] on Material, a [CupertinoDatePicker] in a bottom
/// popup on Cupertino.
///
/// Returns the picked time, or null if none was. On Cupertino a tap outside keeps what the wheel was turned
/// to, and only Cancel drops it. It completes as it closes, while the picker is still on its way out.
///
/// [builder] wraps the whole picker, buttons included.
///
/// Per-platform tuning lives in [materialTimePickerData] / [cupertinoTimePickerData], the latter shared
/// with [showPlatformDatePicker] since Cupertino draws both with one widget.
///
/// Known Flutter gaps:
///
/// - On Cupertino, nobody can type into the wheel
///   ([flutter/flutter#146868](https://github.com/flutter/flutter/issues/146868)).
/// - On Cupertino, VoiceOver calls the area around it "Dismiss" in every language
///   ([flutter/flutter#199563](https://github.com/flutter/flutter/issues/199563)).
///
/// Guidelines: [M3 time pickers](https://m3.material.io/components/time-pickers/guidelines),
/// [HIG pickers](https://developer.apple.com/design/human-interface-guidelines/pickers#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/dialogs/time_picker/platform_time_picker_snippet.dart#platform_time_picker}
Future<TimeOfDay?> showPlatformTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
  Offset? anchorPoint,
  Color? barrierColor,
  bool barrierDismissible = kDefaultPickerBarrierDismissible,
  RouteSettings? routeSettings,
  bool useRootNavigator = kDefaultUseRootNavigator,
  TransitionBuilder? builder,
  MaterialTimePickerData materialTimePickerData = const MaterialTimePickerData(),
  CupertinoDatePickerData cupertinoTimePickerData = const CupertinoDatePickerData(),
}) => switch (designLanguage) {
  .material => showTimePicker(
    context: context,
    initialTime: initialTime,
    anchorPoint: anchorPoint,
    orientation: materialTimePickerData.orientation,
    barrierColor: barrierColor,
    barrierDismissible: barrierDismissible,
    routeSettings: routeSettings,
    onEntryModeChanged: materialTimePickerData.onEntryModeChanged,
    useRootNavigator: useRootNavigator,
    builder: builder,
    initialEntryMode: materialTimePickerData.initialEntryMode,
    helpText: materialTimePickerData.helpText,
    cancelText: materialTimePickerData.cancelText,
    confirmText: materialTimePickerData.confirmText,
    hourLabelText: materialTimePickerData.hourLabelText,
    minuteLabelText: materialTimePickerData.minuteLabelText,
    barrierLabel: materialTimePickerData.barrierLabel,
    errorInvalidText: materialTimePickerData.errorInvalidText,
    switchToInputEntryModeIcon: materialTimePickerData.switchToInputEntryModeIcon,
    switchToTimerEntryModeIcon: materialTimePickerData.switchToTimerEntryModeIcon,
    emptyInitialInput: materialTimePickerData.emptyInitialInput,
  ),
  .cupertino => showCupertinoPickerPopup(
    context: context,
    mode: CupertinoDatePickerMode.time,
    initialDateTime: initialTime.toDateTime(),
    anchorPoint: anchorPoint,
    barrierColor: barrierColor,
    barrierDismissible: barrierDismissible,
    routeSettings: routeSettings,
    useRootNavigator: useRootNavigator,
    transitionBuilder: builder,
    cupertinoDatePickerData: cupertinoTimePickerData,
  ).then((dateTime) => dateTime == null ? null : TimeOfDay.fromDateTime(dateTime)),
};
