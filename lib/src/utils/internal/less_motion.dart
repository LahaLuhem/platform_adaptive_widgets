import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart' show SemanticsBinding;

/// Whether the device asks for less motion: Android's Remove animations or iOS's Reduce Motion. Read
/// it as each animation starts, so a setting changed while the app runs counts.
@internal
bool get asksForLessMotion =>
    SemanticsBinding.instance.disableAnimations ||
    SemanticsBinding.instance.accessibilityFeatures.reduceMotion;
