import 'package:flutter/foundation.dart';

/// The value selectors' deprecation.
@internal
const kUseSwitchMessage = 'Switch on designLanguage instead.';

/// The deprecation for the icon helpers on `BuildContext` and their holder.
@internal
const kUseIconGettersMessage =
    'Use PlatformIcons, or for an icon it lacks, a static getter that switches on designLanguage.';

/// The deprecation for an item's `IconData`, which a widget replaces.
@internal
const kUseIconMessage = 'Use icon, which takes any widget.';

/// The deprecation for a flat text field setting that only the iOS keyboard reads.
@internal
const kOnlyIosReadsMessage =
    'Only the iOS keyboard reads it, so it moved to cupertinoTextFieldData.';

/// The deprecation for a flat text field setting that only the Android keyboard reads.
@internal
const kOnlyAndroidReadsMessage =
    'Only the Android keyboard reads it, so it moved to materialTextFieldData.';

/// The deprecation for a flat search bar setting that only the iOS keyboard reads.
@internal
const kOnlyIosReadsSearchBarMessage =
    'Only the iOS keyboard reads it, so it moved to cupertinoSearchBarData.';

/// The deprecation for a Cupertino setting that only the Android keyboard reads.
@internal
const kAndroidOnlyOnCupertinoMessage =
    'Only the Android keyboard reads it, and the Cupertino look never runs on Android.';

/// The deprecation for the widgets taking a builder per look.
@internal
const kUseBaseMessage =
    'Extend PlatformWidgetBase, or for a one-off, switch on designLanguage. For a fresh context, '
    'wrap the switch in a Builder.';
