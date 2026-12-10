import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart' show IconData;
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

/// The demo's icons handed to an [IconData] parameter, or sized and coloured where they're used.
///
/// An icon lives in one class only, see `ConstIcons`.
abstract final class ConstIconData() {
  static IconData get arrowDownward => switch (designLanguage) {
    .material => Icons.arrow_downward,
    .cupertino => CupertinoIcons.chevron_down,
  };

  static IconData get arrowLeft => switch (designLanguage) {
    .material => Icons.arrow_back,
    .cupertino => CupertinoIcons.chevron_left,
  };

  static IconData get arrowRight => switch (designLanguage) {
    .material => Icons.arrow_forward,
    .cupertino => CupertinoIcons.chevron_right,
  };

  static IconData get arrowUpward => switch (designLanguage) {
    .material => Icons.arrow_upward,
    .cupertino => CupertinoIcons.chevron_up,
  };

  static IconData get delete => switch (designLanguage) {
    .material => Icons.delete_outline,
    .cupertino => CupertinoIcons.trash,
  };

  static IconData get error => switch (designLanguage) {
    .material => Icons.error_outline,
    .cupertino => CupertinoIcons.exclamationmark_triangle,
  };

  static IconData get layers => switch (designLanguage) {
    .material => Icons.layers,
    .cupertino => CupertinoIcons.square_stack_3d_up_fill,
  };

  static IconData get noColor => switch (designLanguage) {
    .material => Icons.block,
    .cupertino => CupertinoIcons.nosign,
  };

  static IconData get printer => switch (designLanguage) {
    .material => Icons.print_outlined,
    .cupertino => CupertinoIcons.printer,
  };

  static IconData get share => switch (designLanguage) {
    .material => Icons.share_outlined,
    .cupertino => CupertinoIcons.square_arrow_up,
  };

  static IconData get star => switch (designLanguage) {
    .material => Icons.star,
    .cupertino => CupertinoIcons.star,
  };
}
