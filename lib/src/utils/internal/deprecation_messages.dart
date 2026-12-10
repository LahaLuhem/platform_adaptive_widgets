import 'package:flutter/foundation.dart';

/// The value selectors' deprecation.
@internal
const kUseSwitchMessage = 'Switch on designLanguage instead.';

/// The deprecation for the icon holder and its `BuildContext` getter.
@internal
const kUseIconGettersMessage = 'Keep app icons in static getters that switch on designLanguage.';

/// The deprecation for a flat text field setting that only iOS reads.
@internal
const kOnlyIosReadsMessage = 'Only iOS reads it, so it moved to cupertinoTextFieldData.';

/// The deprecation for a flat text field setting that only Android reads.
@internal
const kOnlyAndroidReadsMessage = 'Only Android reads it, so it moved to materialTextFieldData.';

/// The deprecation for the widgets taking a builder per look.
@internal
const kUseBaseMessage =
    'Extend PlatformWidgetBase, or for a one-off, switch on designLanguage. For a fresh context, '
    'wrap the switch in a Builder.';
