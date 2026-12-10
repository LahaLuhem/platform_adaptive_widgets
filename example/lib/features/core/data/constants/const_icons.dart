import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart' show Icon;
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

/// The demo's icons shown as they are. Each arm is `const`, so every read is the same [Icon] and a
/// parent's rebuild skips it.
///
/// An icon lives in one class only. One also needed as `IconData` stays here, read through `.icon`.
abstract final class ConstIcons() {
  static Icon get add => switch (designLanguage) {
    .material => const Icon(Icons.add),
    .cupertino => const Icon(CupertinoIcons.add),
  };

  static Icon get collapseAll => switch (designLanguage) {
    .material => const Icon(Icons.unfold_less_outlined),
    .cupertino => const Icon(CupertinoIcons.rectangle_compress_vertical),
  };

  static Icon get crop => switch (designLanguage) {
    .material => const Icon(Icons.crop_outlined),
    .cupertino => const Icon(CupertinoIcons.crop),
  };

  static Icon get disable => switch (designLanguage) {
    .material => const Icon(Icons.do_not_touch_outlined),
    .cupertino => const Icon(CupertinoIcons.hand_raised_slash),
  };

  static Icon get enable => switch (designLanguage) {
    .material => const Icon(Icons.touch_app_outlined),
    .cupertino => const Icon(CupertinoIcons.hand_raised),
  };

  static Icon get expandAll => switch (designLanguage) {
    .material => const Icon(Icons.unfold_more_outlined),
    .cupertino => const Icon(CupertinoIcons.rectangle_expand_vertical),
  };

  static Icon get forward => switch (designLanguage) {
    .material => const Icon(Icons.arrow_forward),
    .cupertino => const Icon(CupertinoIcons.forward),
  };

  static Icon get list => switch (designLanguage) {
    .material => const Icon(Icons.list_alt),
    .cupertino => const Icon(CupertinoIcons.square_list),
  };

  static Icon get phone => switch (designLanguage) {
    .material => const Icon(Icons.phone_android),
    .cupertino => const Icon(CupertinoIcons.device_phone_portrait),
  };

  static Icon get route => switch (designLanguage) {
    .material => const Icon(Icons.alt_route),
    .cupertino => const Icon(CupertinoIcons.arrow_branch),
  };

  static Icon get search => switch (designLanguage) {
    .material => const Icon(Icons.search),
    .cupertino => const Icon(CupertinoIcons.search),
  };
}
