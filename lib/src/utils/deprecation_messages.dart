import 'package:flutter/foundation.dart';

/// The value selectors' deprecation.
@internal
const kUseSwitchMessage = 'Switch on designLanguage instead.';

/// The deprecation for the widgets taking a builder per look.
@internal
const kUseBaseMessage =
    'Extend PlatformWidgetBase, or for a one-off, switch on designLanguage. For a fresh context, '
    'wrap the switch in a Builder.';
