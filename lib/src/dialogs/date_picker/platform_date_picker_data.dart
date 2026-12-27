// Both looks' records, named after their function.
// ignore_for_file: prefer-match-file-name

/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
/// @docImport 'package:material_ui/material_ui.dart';
///
/// @docImport '/src/dialogs/date_picker/platform_date_picker.dart';
library;

import 'dart:ui' show ImageFilter;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoDynamicColor, DatePickerDateOrder, SelectionOverlayBuilder;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show
        CalendarDatePickerDayBuilder,
        CalendarDatePickerWeekdayBuilder,
        CalendarDelegate,
        DatePickerEntryMode,
        DatePickerMode,
        GregorianCalendarDelegate;

/// Default value for [MaterialDatePickerData.initialEntryMode]. Matches upstream.
const kDefaultMaterialDatePickerInitialEntryMode = DatePickerEntryMode.calendar;

/// Default value for [MaterialDatePickerData.initialDatePickerMode]. Matches upstream.
const kDefaultMaterialDatePickerInitialDatePickerMode = DatePickerMode.day;

/// Default value for [MaterialDatePickerData.calendarDelegate]. Matches upstream.
const kDefaultMaterialDatePickerCalendarDelegate = GregorianCalendarDelegate();

/// The date and time popups' barrier where `barrierColor` is left out, as iOS's own.
const kDefaultCupertinoDatePickerBarrierColor = CupertinoDynamicColor.withBrightness(
  color: Color(0x33000000),
  darkColor: Color(0x7A000000),
);

/// Default value for [CupertinoDatePickerData.semanticsDismissible].
@Deprecated('Goes with CupertinoDatePickerData.semanticsDismissible in the next major.')
const kDefaultCupertinoDatePickerSemanticsDismissible = false;

/// Default value for [CupertinoDatePickerData.changeReportingBehavior]. Matches upstream.
const kDefaultCupertinoDatePickerChangeReportingBehavior = ChangeReportingBehavior.onScrollUpdate;

/// Default value for [CupertinoDatePickerData.itemExtent]. Matches upstream.
const kDefaultCupertinoDatePickerItemExtent = 32.0;

/// Default value for [CupertinoDatePickerData.minimumYear]. Matches upstream.
const kDefaultCupertinoDatePickerMinimumYear = 1;

/// Default value for [CupertinoDatePickerData.minuteInterval]. Matches upstream.
const kDefaultCupertinoDatePickerMinuteInterval = 1;

/// Default value for [CupertinoDatePickerData.showDayOfWeek]. Matches upstream.
const kDefaultCupertinoDatePickerShowDayOfWeek = false;

/// Default value for [CupertinoDatePickerData.showTimeSeparator]. Matches upstream.
const kDefaultCupertinoDatePickerShowTimeSeparator = false;

/// Default value for [CupertinoDatePickerData.use24hFormat]. Matches upstream.
const kDefaultCupertinoDatePickerUse24hFormat = false;

/// Material-side settings for `showPlatformDatePicker`, for its [showDatePicker].
final class const MaterialDatePickerData({
  /// Which day gets the "today" highlight, separately from which one is selected.
  final DateTime? currentDate,

  /// Calendar grid or typed input.
  final DatePickerEntryMode initialEntryMode = kDefaultMaterialDatePickerInitialEntryMode,

  /// Sits along the top of the picker.
  final String? helpText,

  /// Label on the cancel button.
  final String? cancelText,

  /// Label on the OK button.
  final String? confirmText,

  /// Overrides the ambient locale.
  final Locale? locale,

  /// What screen readers call the barrier.
  final String? barrierLabel,

  /// Overrides the direction [locale] would pick.
  final TextDirection? textDirection,

  /// Day grid or year list.
  final DatePickerMode initialDatePickerMode = kDefaultMaterialDatePickerInitialDatePickerMode,

  /// Shown when the typed date won't parse.
  final String? errorFormatText,

  /// Shown when the date parses but falls outside the allowed range.
  final String? errorInvalidText,

  /// Prompt in the empty date field.
  final String? fieldHintText,

  /// Label on the date field.
  final String? fieldLabelText,

  /// Keyboard for typing the date.
  final TextInputType? keyboardType,

  /// Fires when the user flips between calendar and typed input.
  final ValueChanged<DatePickerEntryMode>? onDatePickerModeChange,

  /// {@macro material_ui.date_picker.switchToInputEntryModeIcon}
  final Icon? switchToInputEntryModeIcon,

  /// {@macro material_ui.date_picker.switchToCalendarEntryModeIcon}
  final Icon? switchToCalendarEntryModeIcon,

  /// Gregorian, Buddhist, and so on.
  final CalendarDelegate<DateTime> calendarDelegate = kDefaultMaterialDatePickerCalendarDelegate,

  /// Draws each day in the grid, from the default one. Taps, focus and semantics stay the picker's.
  final CalendarDatePickerDayBuilder? dayBuilder,

  /// Draws each weekday header above the grid, from the default one.
  final CalendarDatePickerWeekdayBuilder? weekdayBuilder,
}) {
  /// Creates Material-side settings for `showPlatformDatePicker`.
  this;
}

/// Cupertino-side settings for `showPlatformDatePicker` and `showPlatformTimePicker`, which share the
/// [CupertinoDatePicker].
///
/// So some fields fit only one of them. [showDayOfWeek] and [showTimeSeparator] assert in the other.
final class const CupertinoDatePickerData({
  /// Usually a Gaussian blur, for iOS's frosted glass look.
  final ImageFilter? filter,

  /// Whether the popup takes focus as it opens. Left out, the navigator decides.
  final bool? requestFocus,

  /// Does nothing now. Screen readers follow `barrierDismissible`.
  @Deprecated('Screen readers follow barrierDismissible now. Goes in the next major.')
  final bool semanticsDismissible = false,

  /// Does nothing, iOS's date wheel never read it.
  @Deprecated("Does nothing, iOS's date wheel never read it. Pass showPlatformDatePicker's own.")
  final SelectableDayPredicate? selectableDayPredicate,

  /// Fills the popup. Left out, white, or dark grey in dark mode.
  ///
  /// Known Flutter gap: in a `builder` of your own it only colours the wheel, and stops short of its sides
  /// ([flutter/flutter#199245](https://github.com/flutter/flutter/issues/199245)).
  final Color? backgroundColor,

  /// Whether `onDateTimeChanged` fires mid-scroll or only once the wheel settles.
  final ChangeReportingBehavior changeReportingBehavior =
      kDefaultCupertinoDatePickerChangeReportingBehavior,

  /// Day-month-year and friends. Left out, the locale decides.
  final DatePickerDateOrder? dateOrder,

  /// Row height on the wheel.
  final double itemExtent = kDefaultCupertinoDatePickerItemExtent,

  /// Left out, the years run on.
  final int? maximumYear,

  /// Forwards to [CupertinoDatePicker.minimumYear].
  final int minimumYear = kDefaultCupertinoDatePickerMinimumYear,

  /// Step between selectable minutes, so `15` gives you quarter hours.
  ///
  /// Known Flutter gap: a time that doesn't fit the step asserts, where iOS rounds it down
  /// ([flutter/flutter#60456](https://github.com/flutter/flutter/issues/60456)).
  final int minuteInterval = kDefaultCupertinoDatePickerMinuteInterval,

  /// Decorates the band across the middle of the wheel.
  final SelectionOverlayBuilder? selectionOverlayBuilder,

  /// Date mode only.
  final bool showDayOfWeek = kDefaultCupertinoDatePickerShowDayOfWeek,

  /// Time mode only.
  final bool showTimeSeparator = kDefaultCupertinoDatePickerShowTimeSeparator,

  /// Time mode only.
  final bool use24hFormat = kDefaultCupertinoDatePickerUse24hFormat,
}) {
  /// Creates settings for the Cupertino date and time picker.
  this;
}
