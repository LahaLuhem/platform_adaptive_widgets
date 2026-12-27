// Named for the popup, its private shell rides along.
// ignore_for_file: prefer-match-file-name

import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoColors,
        CupertinoDatePicker,
        CupertinoDatePickerMode,
        CupertinoDynamicColor,
        showCupertinoModalPopup;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/src/dialogs/date_picker/platform_date_picker_data.dart';

const _kNoWayOutMessage =
    "Leave barrierDismissible on, or pass a builder with a way out. iOS's picker has no buttons.";

/// One popup for both pickers, since Cupertino only changes the [CupertinoDatePicker]'s `mode` between
/// them. Callers cut the [DateTime] down to what they asked for.
@internal
Future<DateTime> showCupertinoPickerPopup({
  required BuildContext context,
  required CupertinoDatePickerMode mode,
  required DateTime initialDateTime,
  required Offset? anchorPoint,
  required Color? barrierColor,
  required bool barrierDismissible,
  required RouteSettings? routeSettings,
  required bool useRootNavigator,
  required TransitionBuilder? transitionBuilder,
  required CupertinoDatePickerData cupertinoDatePickerData,
  DateTime? firstDateTime,
  DateTime? lastDateTime,
}) async {
  assert(barrierDismissible || transitionBuilder != null, _kNoWayOutMessage);
  var selectedDateTime = initialDateTime;

  final pickerWidget = CupertinoDatePicker(
    mode: mode,
    initialDateTime: initialDateTime,
    minimumDate: firstDateTime,
    maximumDate: lastDateTime,
    onDateTimeChanged: (dateTime) => selectedDateTime = dateTime,
    // Our own popup paints it, wheel and all.
    backgroundColor: transitionBuilder == null ? null : cupertinoDatePickerData.backgroundColor,
    changeReportingBehavior: cupertinoDatePickerData.changeReportingBehavior,
    dateOrder: cupertinoDatePickerData.dateOrder,
    itemExtent: cupertinoDatePickerData.itemExtent,
    maximumYear: cupertinoDatePickerData.maximumYear,
    minimumYear: cupertinoDatePickerData.minimumYear,
    minuteInterval: cupertinoDatePickerData.minuteInterval,
    selectionOverlayBuilder: cupertinoDatePickerData.selectionOverlayBuilder,
    showDayOfWeek: cupertinoDatePickerData.showDayOfWeek,
    showTimeSeparator: cupertinoDatePickerData.showTimeSeparator,
    use24hFormat: cupertinoDatePickerData.use24hFormat,
  );

  await showCupertinoModalPopup<void>(
    context: context,
    anchorPoint: anchorPoint,
    barrierColor: barrierColor ?? kDefaultCupertinoDatePickerBarrierColor,
    barrierDismissible: barrierDismissible,
    routeSettings: routeSettings,
    useRootNavigator: useRootNavigator,
    filter: cupertinoDatePickerData.filter,
    requestFocus: cupertinoDatePickerData.requestFocus,
    semanticsDismissible: barrierDismissible,
    builder: (context) =>
        transitionBuilder?.call(context, pickerWidget) ??
        _CupertinoPickerContainer(
          backgroundColor: cupertinoDatePickerData.backgroundColor,
          pickerWidget: pickerWidget,
        ),
  );

  return selectedDateTime;
}

/// The standard 216pt popup around the wheel.
class const _CupertinoPickerContainer({
  required final Color? backgroundColor,
  required final CupertinoDatePicker pickerWidget,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    height: 216,
    padding: const EdgeInsets.only(top: 6),
    // Keeps the wheel above the keyboard, if one's up.
    margin: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    color: CupertinoDynamicColor.resolve(
      backgroundColor ?? CupertinoColors.systemBackground,
      context,
    ),
    child: SafeArea(top: false, child: pickerWidget),
  );
}
