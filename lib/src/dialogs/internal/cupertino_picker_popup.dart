import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoButton,
        CupertinoDatePicker,
        CupertinoDatePickerMode,
        CupertinoLocalizations,
        showCupertinoModalPopup;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/src/dialogs/date_picker/platform_date_picker_data.dart';
import '/src/dialogs/internal/cupertino_wheel_panel.dart';
import '/src/utils/internal/missing_words.dart';

/// One popup for both pickers, since Cupertino only changes the [CupertinoDatePicker]'s `mode` between
/// them. Callers cut the [DateTime] down to what they asked for.
@internal
Future<DateTime?> showCupertinoPickerPopup({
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
}) {
  DateTime? turnedDateTime;

  final pickerWidget = CupertinoDatePicker(
    mode: mode,
    initialDateTime: initialDateTime,
    minimumDate: firstDateTime,
    maximumDate: lastDateTime,
    onDateTimeChanged: (dateTime) => turnedDateTime = dateTime,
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

  return showCupertinoModalPopup(
    context: context,
    anchorPoint: anchorPoint,
    barrierColor: barrierColor ?? kDefaultCupertinoDatePickerBarrierColor,
    barrierDismissible: barrierDismissible,
    routeSettings: routeSettings,
    useRootNavigator: useRootNavigator,
    filter: cupertinoDatePickerData.filter,
    requestFocus: cupertinoDatePickerData.requestFocus,
    semanticsDismissible: barrierDismissible,
    builder: (context) {
      final popupWidget = PopScope(
        // A tap outside gets here, the app's own pop doesn't: APPENDIX.md#picker-cancel-and-done.
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) Navigator.maybeOf(context)?.pop(turnedDateTime);
        },
        child: CupertinoWheelPanel(
          backgroundColor: cupertinoDatePickerData.backgroundColor,
          bar: _PickerBar(
            onCancel: () => Navigator.maybeOf(context)?.pop(),
            onDone: () => Navigator.maybeOf(context)?.pop(turnedDateTime ?? initialDateTime),
          ),
          child: pickerWidget,
        ),
      );

      return transitionBuilder?.call(context, popupWidget) ?? popupWidget;
    },
  );
}

/// Not a navigation bar, which is a lot of code for an app without one.
// Named after its function, not after this widget.
// ignore: prefer-match-file-name
class const _PickerBar({required final VoidCallback onCancel, required final VoidCallback onDone})
    extends StatelessWidget {
  /// As far as cupertino_ui lets a navigation bar's text grow.
  static const _kMaxBarTextScale = 1.235;
  static const _kBarButtonPadding = EdgeInsets.symmetric(horizontal: 16);

  @override
  Widget build(BuildContext context) => MediaQuery.withClampedTextScaling(
    maxScaleFactor: _kMaxBarTextScale,
    child: Row(
      mainAxisAlignment: .spaceBetween,
      children: [
        CupertinoButton(
          padding: _kBarButtonPadding,
          onPressed: onCancel,
          child: Text(CupertinoLocalizations.of(context).cancelButtonLabel),
        ),
        CupertinoButton(
          padding: _kBarButtonPadding,
          onPressed: onDone,
          child: Text(doneWord(context), style: const TextStyle(fontWeight: .w600)),
        ),
      ],
    ),
  );
}
