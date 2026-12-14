import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart' show Icon;
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

/// The demo's own metaphors, which `PlatformIcons` has no pair for. Each arm is `const`, so every
/// read is the same [Icon] and a parent's rebuild skips it.
abstract final class ConstIcons() {
  static Icon get disable => switch (designLanguage) {
    .material => const Icon(Icons.do_not_touch_outlined),
    .cupertino => const Icon(CupertinoIcons.hand_raised_slash),
  };

  static Icon get enable => switch (designLanguage) {
    .material => const Icon(Icons.touch_app_outlined),
    .cupertino => const Icon(CupertinoIcons.hand_raised),
  };
}
