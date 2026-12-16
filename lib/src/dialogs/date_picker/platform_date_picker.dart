/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
/// @docImport '/src/dialogs/time_picker/platform_time_picker.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePickerMode;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show showDatePicker;
import 'package:minted_chronology/minted_chronology.dart' show Date;

import '/src/dialogs/date_picker/platform_date_picker_data.dart';
import '/src/dialogs/internal/const_values.dart';
import '/src/dialogs/internal/cupertino_picker_popup.dart';
import '/src/utils/design_language.dart';

/// Shows a date picker. [showDatePicker] on Material, a [CupertinoDatePicker] in a bottom
/// popup on Cupertino.
///
/// On Cupertino the wheel's last report is the pick, and [CupertinoDatePickerData.changeReportingBehavior]
/// decides how often it reports.
///
/// Per-platform tuning lives in [materialDatePickerData] / [cupertinoDatePickerData], the latter shared
/// with [showPlatformTimePicker] since Cupertino draws both with one widget.
///
/// Returns the picked date, or null if none was picked. It completes as soon as it closes, while the
/// picker is still on its way out.
///
/// Guidelines: [M3 date pickers](https://m3.material.io/components/date-pickers/guidelines),
/// [HIG pickers](https://developer.apple.com/design/human-interface-guidelines/pickers#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/dialogs/date_picker/platform_date_picker.dart#platform_date_picker}
Future<Date?> showPlatformDatePicker({
  required BuildContext context,
  required Date firstDate,
  required Date lastDate,
  Date? initialDate,
  Offset? anchorPoint,
  Color? barrierColor,
  bool barrierDismissible = kDefaultPickerBarrierDismissible,
  RouteSettings? routeSettings,
  bool useRootNavigator = kDefaultUseRootNavigator,
  SelectableDayPredicate? selectableDayPredicate,
  TransitionBuilder? builder,
  MaterialDatePickerData materialDatePickerData = const MaterialDatePickerData(),
  CupertinoDatePickerData cupertinoDatePickerData = const CupertinoDatePickerData(),
}) {
  final initialDateTime = initialDate?.toDateTime();
  final firstDateTime = firstDate.toDateTime();
  final lastDateTime = lastDate.toDateTime();

  return switch (designLanguage) {
    .material => showDatePicker(
      context: context,
      initialDate: initialDateTime,
      firstDate: firstDateTime,
      lastDate: lastDateTime,
      anchorPoint: anchorPoint,
      barrierColor: barrierColor,
      barrierDismissible: barrierDismissible,
      routeSettings: routeSettings,
      useRootNavigator: useRootNavigator,
      selectableDayPredicate: selectableDayPredicate,
      builder: builder,
      currentDate: materialDatePickerData.currentDate,
      initialEntryMode: materialDatePickerData.initialEntryMode,
      helpText: materialDatePickerData.helpText,
      cancelText: materialDatePickerData.cancelText,
      confirmText: materialDatePickerData.confirmText,
      locale: materialDatePickerData.locale,
      barrierLabel: materialDatePickerData.barrierLabel,
      textDirection: materialDatePickerData.textDirection,
      initialDatePickerMode: materialDatePickerData.initialDatePickerMode,
      errorFormatText: materialDatePickerData.errorFormatText,
      errorInvalidText: materialDatePickerData.errorInvalidText,
      fieldHintText: materialDatePickerData.fieldHintText,
      fieldLabelText: materialDatePickerData.fieldLabelText,
      keyboardType: materialDatePickerData.keyboardType,
      onDatePickerModeChange: materialDatePickerData.onDatePickerModeChange,
      switchToInputEntryModeIcon: materialDatePickerData.switchToInputEntryModeIcon,
      switchToCalendarEntryModeIcon: materialDatePickerData.switchToCalendarEntryModeIcon,
      calendarDelegate: materialDatePickerData.calendarDelegate,
      dayBuilder: materialDatePickerData.dayBuilder,
      weekdayBuilder: materialDatePickerData.weekdayBuilder,
    ).then(_toDate),
    .cupertino => showCupertinoPickerPopup(
      context: context,
      mode: CupertinoDatePickerMode.date,
      initialDateTime: initialDateTime,
      firstDateTime: firstDateTime,
      lastDateTime: lastDateTime,
      anchorPoint: anchorPoint,
      barrierColor: barrierColor,
      barrierDismissible: barrierDismissible,
      routeSettings: routeSettings,
      useRootNavigator: useRootNavigator,
      builder: builder,
      cupertinoDatePickerData: cupertinoDatePickerData,
    ).then(_toDate),
  };
}

// The picker clamps to [firstDate, lastDate], so the null arm is unreachable. Null beats throwing.
Date? _toDate(DateTime? dateTime) =>
    dateTime == null ? null : Date.fromDateTime(dateTime).getOrNull();
