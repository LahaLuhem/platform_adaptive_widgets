// Generated from tool/icons/glyphs.dart: edit that, then `dart run tool/generate_icons.dart`.
// A test would only repeat that file, which the icons guard already checks.
// coverage:ignore-file

/// @docImport '/src/painting/platform_icons.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart' show IconData;
import 'package:material_ui/material_ui.dart' show Icons;

import '/src/utils/design_language.dart';

const _materialIconFont = 'MaterialIcons';

/// Icons that draw one shape on both looks, named by the shape ([the rules](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/icons/README.md#glyphs)).
/// [PlatformIcons] pairs by meaning instead.
abstract final class PlatformGlyphs {
  /// [Icons.cell_tower_outlined] on Material, [CupertinoIcons.antenna_radiowaves_left_right] on Cupertino.
  static IconData get antennaRadiowavesLeftAndRight => switch (designLanguage) {
    .material => Icons.cell_tower_outlined,
    .cupertino => CupertinoIcons.antenna_radiowaves_left_right,
  };

  /// [Icons.inventory_2_outlined] on Material, [CupertinoIcons.archivebox] on Cupertino.
  static IconData get archivebox => switch (designLanguage) {
    .material => Icons.inventory_2_outlined,
    .cupertino => CupertinoIcons.archivebox,
  };

  /// [Icons.inventory_2] on Material, [CupertinoIcons.archivebox_fill] on Cupertino.
  static IconData get archiveboxFill => switch (designLanguage) {
    .material => Icons.inventory_2,
    .cupertino => CupertinoIcons.archivebox_fill,
  };

  /// [Icons.arrow_circle_left_outlined] on Material, [CupertinoIcons.arrow_left_circle] on Cupertino.
  /// Mirrored in right-to-left on both looks.
  static IconData get arrowBackwardCircle => switch (designLanguage) {
    .material => const IconData(0xf05bc, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf4fe,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.arrow_circle_left] on Material, [CupertinoIcons.arrow_left_circle_fill] on Cupertino. Mirrored
  /// in right-to-left on both looks.
  static IconData get arrowBackwardCircleFill => switch (designLanguage) {
    .material => const IconData(0xf04c1, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf4ff,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.replay_circle_filled_outlined] on Material, [CupertinoIcons.arrow_counterclockwise_circle]
  /// on Cupertino.
  ///
  /// Material draws no outline replay circle, so both its getters are solid.
  static IconData get arrowCounterclockwiseCircle => switch (designLanguage) {
    .material => Icons.replay_circle_filled_outlined,
    .cupertino => CupertinoIcons.arrow_counterclockwise_circle,
  };

  /// [Icons.replay_circle_filled] on Material, [CupertinoIcons.arrow_counterclockwise_circle_fill] on
  /// Cupertino.
  static IconData get arrowCounterclockwiseCircleFill => switch (designLanguage) {
    .material => Icons.replay_circle_filled,
    .cupertino => CupertinoIcons.arrow_counterclockwise_circle_fill,
  };

  /// [Icons.arrow_circle_down_outlined] on Material, [CupertinoIcons.arrow_down_circle] on Cupertino.
  static IconData get arrowDownCircle => switch (designLanguage) {
    .material => Icons.arrow_circle_down_outlined,
    .cupertino => CupertinoIcons.arrow_down_circle,
  };

  /// [Icons.vertical_align_bottom_outlined] on Material, [CupertinoIcons.arrow_down_to_line] on Cupertino.
  static IconData get arrowDownToLine => switch (designLanguage) {
    .material => Icons.vertical_align_bottom_outlined,
    .cupertino => CupertinoIcons.arrow_down_to_line,
  };

  /// [Icons.arrow_circle_right_outlined] on Material, [CupertinoIcons.arrow_right_circle] on Cupertino.
  /// Mirrored in right-to-left on both looks.
  static IconData get arrowForwardCircle => switch (designLanguage) {
    .material => const IconData(0xf05bd, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf510,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.arrow_circle_right] on Material, [CupertinoIcons.arrow_right_circle_fill] on Cupertino.
  /// Mirrored in right-to-left on both looks.
  static IconData get arrowForwardCircleFill => switch (designLanguage) {
    .material => const IconData(0xf04c2, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf511,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.keyboard_tab_outlined] on Material, [CupertinoIcons.arrow_right_to_line] on Cupertino. Mirrored
  /// in right-to-left on both looks.
  static IconData get arrowForwardToLine => switch (designLanguage) {
    .material => Icons.keyboard_tab_outlined,
    .cupertino => const IconData(
      0xf514,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.swap_horiz_outlined] on Material, [CupertinoIcons.arrow_right_arrow_left] on Cupertino.
  static IconData get arrowLeftArrowRight => switch (designLanguage) {
    .material => Icons.swap_horiz_outlined,
    .cupertino => CupertinoIcons.arrow_right_arrow_left,
  };

  /// [Icons.swap_horizontal_circle_outlined] on Material, [CupertinoIcons.arrow_right_arrow_left_circle]
  /// on Cupertino.
  static IconData get arrowLeftArrowRightCircle => switch (designLanguage) {
    .material => Icons.swap_horizontal_circle_outlined,
    .cupertino => CupertinoIcons.arrow_right_arrow_left_circle,
  };

  /// [Icons.swap_horizontal_circle] on Material, [CupertinoIcons.arrow_right_arrow_left_circle_fill]
  /// on Cupertino.
  static IconData get arrowLeftArrowRightCircleFill => switch (designLanguage) {
    .material => Icons.swap_horizontal_circle,
    .cupertino => CupertinoIcons.arrow_right_arrow_left_circle_fill,
  };

  /// [Icons.arrow_drop_down_outlined] on Material, [CupertinoIcons.arrowtriangle_down] on Cupertino.
  ///
  /// Material draws no outline triangle, so both its getters are solid.
  static IconData get arrowtriangleDown => switch (designLanguage) {
    .material => Icons.arrow_drop_down_outlined,
    .cupertino => CupertinoIcons.arrowtriangle_down,
  };

  /// [Icons.arrow_drop_down] on Material, [CupertinoIcons.arrowtriangle_down_fill] on Cupertino.
  static IconData get arrowtriangleDownFill => switch (designLanguage) {
    .material => Icons.arrow_drop_down,
    .cupertino => CupertinoIcons.arrowtriangle_down_fill,
  };

  /// [Icons.arrow_drop_down_circle_outlined] on Material, [CupertinoIcons.arrowtriangle_down_circle]
  /// on Cupertino.
  static IconData get arrowtriangleDownCircle => switch (designLanguage) {
    .material => Icons.arrow_drop_down_circle_outlined,
    .cupertino => CupertinoIcons.arrowtriangle_down_circle,
  };

  /// [Icons.arrow_drop_down_circle] on Material, [CupertinoIcons.arrowtriangle_down_circle_fill] on
  /// Cupertino.
  static IconData get arrowtriangleDownCircleFill => switch (designLanguage) {
    .material => Icons.arrow_drop_down_circle,
    .cupertino => CupertinoIcons.arrowtriangle_down_circle_fill,
  };

  /// [Icons.change_circle_outlined] on Material, [CupertinoIcons.arrow_2_circlepath_circle] on Cupertino.
  static IconData get arrowTrianglehead2ClockwiseRotate90Circle => switch (designLanguage) {
    .material => Icons.change_circle_outlined,
    .cupertino => CupertinoIcons.arrow_2_circlepath_circle,
  };

  /// [Icons.change_circle] on Material, [CupertinoIcons.arrow_2_circlepath_circle_fill] on Cupertino.
  static IconData get arrowTrianglehead2ClockwiseRotate90CircleFill => switch (designLanguage) {
    .material => Icons.change_circle,
    .cupertino => CupertinoIcons.arrow_2_circlepath_circle_fill,
  };

  /// [Icons.swap_calls_outlined] on Material, [CupertinoIcons.arrow_swap] on Cupertino.
  static IconData get arrowTriangleheadSwap => switch (designLanguage) {
    .material => Icons.swap_calls_outlined,
    .cupertino => CupertinoIcons.arrow_swap,
  };

  /// [Icons.arrow_left_outlined] on Material, [CupertinoIcons.arrowtriangle_left] on Cupertino.
  ///
  /// Material draws no outline triangle, so both its getters are solid.
  static IconData get arrowtriangleLeft => switch (designLanguage) {
    .material => const IconData(0xee8e, fontFamily: _materialIconFont),
    .cupertino => CupertinoIcons.arrowtriangle_left,
  };

  /// [Icons.arrow_left] on Material, [CupertinoIcons.arrowtriangle_left_fill] on Cupertino.
  static IconData get arrowtriangleLeftFill => switch (designLanguage) {
    .material => const IconData(0xe09d, fontFamily: _materialIconFont),
    .cupertino => CupertinoIcons.arrowtriangle_left_fill,
  };

  /// [Icons.arrow_right_outlined] on Material, [CupertinoIcons.arrowtriangle_right] on Cupertino.
  ///
  /// Material draws no outline triangle, so both its getters are solid.
  static IconData get arrowtriangleRight => switch (designLanguage) {
    .material => const IconData(0xee90, fontFamily: _materialIconFont),
    .cupertino => CupertinoIcons.arrowtriangle_right,
  };

  /// [Icons.arrow_right] on Material, [CupertinoIcons.arrowtriangle_right_fill] on Cupertino.
  static IconData get arrowtriangleRightFill => switch (designLanguage) {
    .material => const IconData(0xe09e, fontFamily: _materialIconFont),
    .cupertino => CupertinoIcons.arrowtriangle_right_fill,
  };

  /// [Icons.slideshow_outlined] on Material, [CupertinoIcons.arrowtriangle_right_square] on Cupertino.
  static IconData get arrowtriangleRightSquare => switch (designLanguage) {
    .material => Icons.slideshow_outlined,
    .cupertino => CupertinoIcons.arrowtriangle_right_square,
  };

  /// [Icons.arrow_drop_up_outlined] on Material, [CupertinoIcons.arrowtriangle_up] on Cupertino.
  ///
  /// Material draws no outline triangle, so both its getters are solid.
  static IconData get arrowtriangleUp => switch (designLanguage) {
    .material => Icons.arrow_drop_up_outlined,
    .cupertino => CupertinoIcons.arrowtriangle_up,
  };

  /// [Icons.arrow_drop_up] on Material, [CupertinoIcons.arrowtriangle_up_fill] on Cupertino.
  static IconData get arrowtriangleUpFill => switch (designLanguage) {
    .material => Icons.arrow_drop_up,
    .cupertino => CupertinoIcons.arrowtriangle_up_fill,
  };

  /// [Icons.subdirectory_arrow_left_outlined] on Material, [CupertinoIcons.arrow_turn_down_left] on
  /// Cupertino.
  static IconData get arrowTurnDownLeft => switch (designLanguage) {
    .material => Icons.subdirectory_arrow_left_outlined,
    .cupertino => CupertinoIcons.arrow_turn_down_left,
  };

  /// [Icons.subdirectory_arrow_right_outlined] on Material, [CupertinoIcons.arrow_turn_down_right] on
  /// Cupertino.
  static IconData get arrowTurnDownRight => switch (designLanguage) {
    .material => Icons.subdirectory_arrow_right_outlined,
    .cupertino => CupertinoIcons.arrow_turn_down_right,
  };

  /// [Icons.height_outlined] on Material, [CupertinoIcons.arrow_up_down] on Cupertino.
  static IconData get arrowUpAndDown => switch (designLanguage) {
    .material => Icons.height_outlined,
    .cupertino => CupertinoIcons.arrow_up_down,
  };

  /// [Icons.swap_vert_outlined] on Material, [CupertinoIcons.arrow_up_arrow_down] on Cupertino.
  static IconData get arrowUpArrowDown => switch (designLanguage) {
    .material => Icons.swap_vert_outlined,
    .cupertino => CupertinoIcons.arrow_up_arrow_down,
  };

  /// [Icons.swap_vert_circle_outlined] on Material, [CupertinoIcons.arrow_up_arrow_down_circle] on Cupertino.
  static IconData get arrowUpArrowDownCircle => switch (designLanguage) {
    .material => Icons.swap_vert_circle_outlined,
    .cupertino => CupertinoIcons.arrow_up_arrow_down_circle,
  };

  /// [Icons.swap_vert_circle] on Material, [CupertinoIcons.arrow_up_arrow_down_circle_fill] on Cupertino.
  static IconData get arrowUpArrowDownCircleFill => switch (designLanguage) {
    .material => Icons.swap_vert_circle,
    .cupertino => CupertinoIcons.arrow_up_arrow_down_circle_fill,
  };

  /// [Icons.arrow_circle_up_outlined] on Material, [CupertinoIcons.arrow_up_circle] on Cupertino.
  static IconData get arrowUpCircle => switch (designLanguage) {
    .material => Icons.arrow_circle_up_outlined,
    .cupertino => CupertinoIcons.arrow_up_circle,
  };

  /// [Icons.outbound_outlined] on Material, [CupertinoIcons.arrow_up_right_circle] on Cupertino.
  static IconData get arrowUpRightCircle => switch (designLanguage) {
    .material => Icons.outbound_outlined,
    .cupertino => CupertinoIcons.arrow_up_right_circle,
  };

  /// [Icons.outbound] on Material, [CupertinoIcons.arrow_up_right_circle_fill] on Cupertino.
  static IconData get arrowUpRightCircleFill => switch (designLanguage) {
    .material => Icons.outbound,
    .cupertino => CupertinoIcons.arrow_up_right_circle_fill,
  };

  /// [Icons.vertical_align_top_outlined] on Material, [CupertinoIcons.arrow_up_to_line] on Cupertino.
  static IconData get arrowUpToLine => switch (designLanguage) {
    .material => Icons.vertical_align_top_outlined,
    .cupertino => CupertinoIcons.arrow_up_to_line,
  };

  /// [Icons.u_turn_left_outlined] on Material, [CupertinoIcons.arrow_uturn_down] on Cupertino.
  static IconData get arrowUturnDown => switch (designLanguage) {
    .material => Icons.u_turn_left_outlined,
    .cupertino => CupertinoIcons.arrow_uturn_down,
  };

  /// [Icons.circle_notifications_outlined] on Material, [CupertinoIcons.bell_circle] on Cupertino.
  static IconData get bellCircle => switch (designLanguage) {
    .material => Icons.circle_notifications_outlined,
    .cupertino => CupertinoIcons.bell_circle,
  };

  /// [Icons.circle_notifications] on Material, [CupertinoIcons.bell_circle_fill] on Cupertino.
  static IconData get bellCircleFill => switch (designLanguage) {
    .material => Icons.circle_notifications,
    .cupertino => CupertinoIcons.bell_circle_fill,
  };

  /// [Icons.offline_bolt_outlined] on Material, [CupertinoIcons.bolt_circle] on Cupertino.
  static IconData get boltCircle => switch (designLanguage) {
    .material => Icons.offline_bolt_outlined,
    .cupertino => CupertinoIcons.bolt_circle,
  };

  /// [Icons.offline_bolt] on Material, [CupertinoIcons.bolt_circle_fill] on Cupertino.
  static IconData get boltCircleFill => switch (designLanguage) {
    .material => Icons.offline_bolt,
    .cupertino => CupertinoIcons.bolt_circle_fill,
  };

  /// [Icons.menu_book_outlined] on Material, [CupertinoIcons.book] on Cupertino. Mirrored in right-to-left
  /// on Material.
  static IconData get book => switch (designLanguage) {
    .material => const IconData(0xf1c2, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => CupertinoIcons.book,
  };

  /// [Icons.chat_bubble_outline] on Material, [CupertinoIcons.bubble_left] on Cupertino.
  static IconData get bubbleLeft => switch (designLanguage) {
    .material => Icons.chat_bubble_outline,
    .cupertino => CupertinoIcons.bubble_left,
  };

  /// [Icons.chat_bubble] on Material, [CupertinoIcons.bubble_left_fill] on Cupertino.
  static IconData get bubbleLeftFill => switch (designLanguage) {
    .material => Icons.chat_bubble,
    .cupertino => CupertinoIcons.bubble_left_fill,
  };

  /// [Icons.mode_comment_outlined] on Material, [CupertinoIcons.bubble_right] on Cupertino.
  static IconData get bubbleRight => switch (designLanguage) {
    .material => Icons.mode_comment_outlined,
    .cupertino => CupertinoIcons.bubble_right,
  };

  /// [Icons.mode_comment] on Material, [CupertinoIcons.bubble_right_fill] on Cupertino.
  static IconData get bubbleRightFill => switch (designLanguage) {
    .material => Icons.mode_comment,
    .cupertino => CupertinoIcons.bubble_right_fill,
  };

  /// [Icons.assessment_outlined] on Material, [CupertinoIcons.chart_bar_square] on Cupertino.
  static IconData get chartBarSquare => switch (designLanguage) {
    .material => Icons.assessment_outlined,
    .cupertino => CupertinoIcons.chart_bar_square,
  };

  /// [Icons.assessment] on Material, [CupertinoIcons.chart_bar_square_fill] on Cupertino.
  static IconData get chartBarSquareFill => switch (designLanguage) {
    .material => Icons.assessment,
    .cupertino => CupertinoIcons.chart_bar_square_fill,
  };

  /// [Icons.verified_user_outlined] on Material, [CupertinoIcons.checkmark_shield] on Cupertino.
  static IconData get checkmarkShield => switch (designLanguage) {
    .material => Icons.verified_user_outlined,
    .cupertino => CupertinoIcons.checkmark_shield,
  };

  /// [Icons.verified_user] on Material, [CupertinoIcons.checkmark_shield_fill] on Cupertino.
  static IconData get checkmarkShieldFill => switch (designLanguage) {
    .material => Icons.verified_user,
    .cupertino => CupertinoIcons.checkmark_shield_fill,
  };

  /// [Icons.check_box_outlined] on Material, [CupertinoIcons.checkmark_square] on Cupertino.
  static IconData get checkmarkSquare => switch (designLanguage) {
    .material => Icons.check_box_outlined,
    .cupertino => CupertinoIcons.checkmark_square,
  };

  /// [Icons.check_box] on Material, [CupertinoIcons.checkmark_square_fill] on Cupertino.
  static IconData get checkmarkSquareFill => switch (designLanguage) {
    .material => Icons.check_box,
    .cupertino => CupertinoIcons.checkmark_square_fill,
  };

  /// [Icons.chevron_left_outlined] on Material, [CupertinoIcons.left_chevron] on Cupertino. Mirrored
  /// in right-to-left on both looks.
  static IconData get chevronBackward => switch (designLanguage) {
    .material => Icons.chevron_left_outlined,
    .cupertino => CupertinoIcons.left_chevron,
  };

  /// [Icons.keyboard_double_arrow_left_outlined] on Material, [CupertinoIcons.chevron_left_2] on Cupertino.
  /// Mirrored in right-to-left on both looks.
  static IconData get chevronBackward2 => switch (designLanguage) {
    .material => const IconData(0xf0628, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf5da,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.expand_more_outlined] on Material, [CupertinoIcons.chevron_down] on Cupertino.
  static IconData get chevronDown => switch (designLanguage) {
    .material => Icons.expand_more_outlined,
    .cupertino => CupertinoIcons.chevron_down,
  };

  /// [Icons.expand_circle_down_outlined] on Material, [CupertinoIcons.chevron_down_circle] on Cupertino.
  static IconData get chevronDownCircle => switch (designLanguage) {
    .material => Icons.expand_circle_down_outlined,
    .cupertino => CupertinoIcons.chevron_down_circle,
  };

  /// [Icons.expand_circle_down] on Material, [CupertinoIcons.chevron_down_circle_fill] on Cupertino.
  static IconData get chevronDownCircleFill => switch (designLanguage) {
    .material => Icons.expand_circle_down,
    .cupertino => CupertinoIcons.chevron_down_circle_fill,
  };

  /// [Icons.chevron_right_outlined] on Material, [CupertinoIcons.right_chevron] on Cupertino. Mirrored
  /// in right-to-left on both looks.
  static IconData get chevronForward => switch (designLanguage) {
    .material => Icons.chevron_right_outlined,
    .cupertino => CupertinoIcons.right_chevron,
  };

  /// [Icons.keyboard_double_arrow_right_outlined] on Material, [CupertinoIcons.chevron_right_2] on Cupertino.
  /// Mirrored in right-to-left on both looks.
  static IconData get chevronForward2 => switch (designLanguage) {
    .material => const IconData(0xf0629, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf5e0,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.expand_less_outlined] on Material, [CupertinoIcons.chevron_up] on Cupertino.
  static IconData get chevronUp => switch (designLanguage) {
    .material => Icons.expand_less_outlined,
    .cupertino => CupertinoIcons.chevron_up,
  };

  /// [Icons.unfold_more_outlined] on Material, [CupertinoIcons.chevron_up_chevron_down] on Cupertino.
  static IconData get chevronUpChevronDown => switch (designLanguage) {
    .material => Icons.unfold_more_outlined,
    .cupertino => CupertinoIcons.chevron_up_chevron_down,
  };

  /// [Icons.circle_outlined] on Material, [CupertinoIcons.circle] on Cupertino.
  static IconData get circle => switch (designLanguage) {
    .material => Icons.circle_outlined,
    .cupertino => CupertinoIcons.circle,
  };

  /// [Icons.circle] on Material, [CupertinoIcons.circle_fill] on Cupertino.
  static IconData get circleFill => switch (designLanguage) {
    .material => Icons.circle,
    .cupertino => CupertinoIcons.circle_fill,
  };

  /// [Icons.nights_stay_outlined] on Material, [CupertinoIcons.cloud_moon] on Cupertino.
  static IconData get cloudMoon => switch (designLanguage) {
    .material => Icons.nights_stay_outlined,
    .cupertino => CupertinoIcons.cloud_moon,
  };

  /// [Icons.nights_stay] on Material, [CupertinoIcons.cloud_moon_fill] on Cupertino.
  static IconData get cloudMoonFill => switch (designLanguage) {
    .material => Icons.nights_stay,
    .cupertino => CupertinoIcons.cloud_moon_fill,
  };

  /// [Icons.ads_click_outlined] on Material, [CupertinoIcons.cursor_rays] on Cupertino.
  static IconData get cursorarrowRays => switch (designLanguage) {
    .material => Icons.ads_click_outlined,
    .cupertino => CupertinoIcons.cursor_rays,
  };

  /// [Icons.stay_current_landscape_outlined] on Material, [CupertinoIcons.device_phone_landscape] on
  /// Cupertino.
  static IconData get devicePhoneLandscape => switch (designLanguage) {
    .material => Icons.stay_current_landscape_outlined,
    .cupertino => CupertinoIcons.device_phone_landscape,
  };

  /// [Icons.call_to_action_outlined] on Material, [CupertinoIcons.rectangle_dock] on Cupertino.
  static IconData get dockRectangle => switch (designLanguage) {
    .material => Icons.call_to_action_outlined,
    .cupertino => CupertinoIcons.rectangle_dock,
  };

  /// [Icons.monetization_on_outlined] on Material, [CupertinoIcons.money_dollar_circle] on Cupertino.
  static IconData get dollarsignCircle => switch (designLanguage) {
    .material => Icons.monetization_on_outlined,
    .cupertino => CupertinoIcons.money_dollar_circle,
  };

  /// [Icons.monetization_on] on Material, [CupertinoIcons.money_dollar_circle_fill] on Cupertino.
  static IconData get dollarsignCircleFill => switch (designLanguage) {
    .material => Icons.monetization_on,
    .cupertino => CupertinoIcons.money_dollar_circle_fill,
  };

  /// [Icons.sensors_outlined] on Material, [CupertinoIcons.dot_radiowaves_left_right] on Cupertino.
  static IconData get dotRadiowavesLeftAndRight => switch (designLanguage) {
    .material => Icons.sensors_outlined,
    .cupertino => CupertinoIcons.dot_radiowaves_left_right,
  };

  /// [Icons.more_horiz_outlined] on Material, [CupertinoIcons.ellipsis] on Cupertino.
  static IconData get ellipsis => switch (designLanguage) {
    .material => Icons.more_horiz_outlined,
    .cupertino => CupertinoIcons.ellipsis,
  };

  /// [Icons.sms_outlined] on Material, [CupertinoIcons.ellipses_bubble] on Cupertino. Mirrored in right-to-left
  /// on Cupertino.
  static IconData get ellipsisBubble => switch (designLanguage) {
    .material => Icons.sms_outlined,
    .cupertino => const IconData(
      0xf645,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.sms] on Material, [CupertinoIcons.ellipses_bubble_fill] on Cupertino. Mirrored in right-to-left
  /// on Cupertino.
  static IconData get ellipsisBubbleFill => switch (designLanguage) {
    .material => Icons.sms,
    .cupertino => const IconData(
      0xf646,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.pending_outlined] on Material, [CupertinoIcons.ellipsis_circle] on Cupertino.
  static IconData get ellipsisCircle => switch (designLanguage) {
    .material => Icons.pending_outlined,
    .cupertino => CupertinoIcons.ellipsis_circle,
  };

  /// [Icons.pending] on Material, [CupertinoIcons.ellipsis_circle_fill] on Cupertino.
  static IconData get ellipsisCircleFill => switch (designLanguage) {
    .material => Icons.pending,
    .cupertino => CupertinoIcons.ellipsis_circle_fill,
  };

  /// [Icons.more_vert_outlined] on Material, [CupertinoIcons.ellipsis_vertical] on Cupertino.
  static IconData get ellipsisVertical => switch (designLanguage) {
    .material => Icons.more_vert_outlined,
    .cupertino => CupertinoIcons.ellipsis_vertical,
  };

  /// [Icons.drag_handle_outlined] on Material, [CupertinoIcons.equal] on Cupertino.
  static IconData get equal => switch (designLanguage) {
    .material => Icons.drag_handle_outlined,
    .cupertino => CupertinoIcons.equal,
  };

  /// [Icons.priority_high_outlined] on Material, [CupertinoIcons.exclamationmark] on Cupertino.
  static IconData get exclamationmark => switch (designLanguage) {
    .material => Icons.priority_high_outlined,
    .cupertino => CupertinoIcons.exclamationmark,
  };

  /// [Icons.gpp_maybe_outlined] on Material, [CupertinoIcons.exclamationmark_shield] on Cupertino.
  static IconData get exclamationmarkShield => switch (designLanguage) {
    .material => Icons.gpp_maybe_outlined,
    .cupertino => CupertinoIcons.exclamationmark_shield,
  };

  /// [Icons.gpp_maybe] on Material, [CupertinoIcons.exclamationmark_shield_fill] on Cupertino.
  static IconData get exclamationmarkShieldFill => switch (designLanguage) {
    .material => Icons.gpp_maybe,
    .cupertino => CupertinoIcons.exclamationmark_shield_fill,
  };

  /// [Icons.flag_circle_outlined] on Material, [CupertinoIcons.flag_circle] on Cupertino.
  static IconData get flagCircle => switch (designLanguage) {
    .material => Icons.flag_circle_outlined,
    .cupertino => CupertinoIcons.flag_circle,
  };

  /// [Icons.flag_circle] on Material, [CupertinoIcons.flag_circle_fill] on Cupertino.
  static IconData get flagCircleFill => switch (designLanguage) {
    .material => Icons.flag_circle,
    .cupertino => CupertinoIcons.flag_circle_fill,
  };

  /// [Icons.grid_3x3_outlined] on Material, [CupertinoIcons.grid] on Cupertino.
  static IconData get grid => switch (designLanguage) {
    .material => Icons.grid_3x3_outlined,
    .cupertino => CupertinoIcons.grid,
  };

  /// [Icons.do_not_touch_outlined] on Material, [CupertinoIcons.hand_raised_slash] on Cupertino.
  static IconData get handRaisedSlash => switch (designLanguage) {
    .material => Icons.do_not_touch_outlined,
    .cupertino => CupertinoIcons.hand_raised_slash,
  };

  /// [Icons.do_not_touch] on Material, [CupertinoIcons.hand_raised_slash_fill] on Cupertino.
  static IconData get handRaisedSlashFill => switch (designLanguage) {
    .material => Icons.do_not_touch,
    .cupertino => CupertinoIcons.hand_raised_slash_fill,
  };

  /// [Icons.hexagon_outlined] on Material, [CupertinoIcons.hexagon] on Cupertino.
  static IconData get hexagon => switch (designLanguage) {
    .material => Icons.hexagon_outlined,
    .cupertino => CupertinoIcons.hexagon,
  };

  /// [Icons.hexagon] on Material, [CupertinoIcons.hexagon_fill] on Cupertino.
  static IconData get hexagonFill => switch (designLanguage) {
    .material => Icons.hexagon,
    .cupertino => CupertinoIcons.hexagon_fill,
  };

  /// [Icons.hourglass_bottom_outlined] on Material, [CupertinoIcons.hourglass_bottomhalf_fill] on Cupertino.
  static IconData get hourglassBottomhalfFilled => switch (designLanguage) {
    .material => Icons.hourglass_bottom_outlined,
    .cupertino => CupertinoIcons.hourglass_bottomhalf_fill,
  };

  /// [Icons.hourglass_top_outlined] on Material, [CupertinoIcons.hourglass_tophalf_fill] on Cupertino.
  static IconData get hourglassTophalfFilled => switch (designLanguage) {
    .material => Icons.hourglass_top_outlined,
    .cupertino => CupertinoIcons.hourglass_tophalf_fill,
  };

  /// [Icons.all_inclusive_outlined] on Material, [CupertinoIcons.loop] on Cupertino.
  static IconData get infinite => switch (designLanguage) {
    .material => Icons.all_inclusive_outlined,
    .cupertino => CupertinoIcons.loop,
  };

  /// [Icons.radio_button_checked_outlined] on Material, [CupertinoIcons.largecircle_fill_circle] on
  /// Cupertino.
  static IconData get insetFilledCircle => switch (designLanguage) {
    .material => Icons.radio_button_checked_outlined,
    .cupertino => CupertinoIcons.largecircle_fill_circle,
  };

  /// [Icons.list_outlined] on Material, [CupertinoIcons.list_dash] on Cupertino. Mirrored in right-to-left
  /// on both looks.
  static IconData get listDash => switch (designLanguage) {
    .material => Icons.list_outlined,
    .cupertino => const IconData(
      0xf6eb,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.near_me_outlined] on Material, [CupertinoIcons.location] on Cupertino.
  static IconData get location => switch (designLanguage) {
    .material => Icons.near_me_outlined,
    .cupertino => CupertinoIcons.location,
  };

  /// [Icons.near_me] on Material, [CupertinoIcons.location_fill] on Cupertino.
  static IconData get locationFill => switch (designLanguage) {
    .material => Icons.near_me,
    .cupertino => CupertinoIcons.location_fill,
  };

  /// [Icons.navigation_outlined] on Material, [CupertinoIcons.location_north] on Cupertino.
  static IconData get locationNorth => switch (designLanguage) {
    .material => Icons.navigation_outlined,
    .cupertino => CupertinoIcons.location_north,
  };

  /// [Icons.navigation] on Material, [CupertinoIcons.location_north_fill] on Cupertino.
  static IconData get locationNorthFill => switch (designLanguage) {
    .material => Icons.navigation,
    .cupertino => CupertinoIcons.location_north_fill,
  };

  /// [Icons.near_me_disabled_outlined] on Material, [CupertinoIcons.location_slash] on Cupertino.
  static IconData get locationSlash => switch (designLanguage) {
    .material => Icons.near_me_disabled_outlined,
    .cupertino => CupertinoIcons.location_slash,
  };

  /// [Icons.near_me_disabled] on Material, [CupertinoIcons.location_slash_fill] on Cupertino.
  static IconData get locationSlashFill => switch (designLanguage) {
    .material => Icons.near_me_disabled,
    .cupertino => CupertinoIcons.location_slash_fill,
  };

  /// [Icons.lock_reset_outlined] on Material, [CupertinoIcons.lock_rotation] on Cupertino.
  static IconData get lockRotation => switch (designLanguage) {
    .material => Icons.lock_reset_outlined,
    .cupertino => CupertinoIcons.lock_rotation,
  };

  /// [Icons.no_encryption_outlined] on Material, [CupertinoIcons.lock_slash] on Cupertino.
  static IconData get lockSlash => switch (designLanguage) {
    .material => Icons.no_encryption_outlined,
    .cupertino => CupertinoIcons.lock_slash,
  };

  /// [Icons.no_encryption] on Material, [CupertinoIcons.lock_slash_fill] on Cupertino.
  static IconData get lockSlashFill => switch (designLanguage) {
    .material => Icons.no_encryption,
    .cupertino => CupertinoIcons.lock_slash_fill,
  };

  /// [Icons.web_asset_outlined] on Material, [CupertinoIcons.macwindow] on Cupertino. Mirrored in right-to-left
  /// on Cupertino.
  static IconData get macwindow => switch (designLanguage) {
    .material => Icons.web_asset_outlined,
    .cupertino => const IconData(
      0xf702,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.remove_outlined] on Material, [CupertinoIcons.minus] on Cupertino.
  static IconData get minus => switch (designLanguage) {
    .material => Icons.remove_outlined,
    .cupertino => CupertinoIcons.minus,
  };

  /// [Icons.remove_circle_outline] on Material, [CupertinoIcons.minus_circle] on Cupertino.
  static IconData get minusCircle => switch (designLanguage) {
    .material => Icons.remove_circle_outline,
    .cupertino => CupertinoIcons.minus_circle,
  };

  /// [Icons.remove_circle] on Material, [CupertinoIcons.minus_circle_fill] on Cupertino.
  static IconData get minusCircleFill => switch (designLanguage) {
    .material => Icons.remove_circle,
    .cupertino => CupertinoIcons.minus_circle_fill,
  };

  /// [Icons.indeterminate_check_box_outlined] on Material, [CupertinoIcons.minus_square] on Cupertino.
  static IconData get minusSquare => switch (designLanguage) {
    .material => Icons.indeterminate_check_box_outlined,
    .cupertino => CupertinoIcons.minus_square,
  };

  /// [Icons.indeterminate_check_box] on Material, [CupertinoIcons.minus_square_fill] on Cupertino.
  static IconData get minusSquareFill => switch (designLanguage) {
    .material => Icons.indeterminate_check_box,
    .cupertino => CupertinoIcons.minus_square_fill,
  };

  /// [Icons.open_with_outlined] on Material, [CupertinoIcons.move] on Cupertino.
  static IconData get move => switch (designLanguage) {
    .material => Icons.open_with_outlined,
    .cupertino => CupertinoIcons.move,
  };

  /// [Icons.numbers_outlined] on Material, [CupertinoIcons.number] on Cupertino.
  static IconData get number => switch (designLanguage) {
    .material => Icons.numbers_outlined,
    .cupertino => CupertinoIcons.number,
  };

  /// [Icons.onetwothree_outlined] on Material, [CupertinoIcons.textformat_123] on Cupertino.
  static IconData get numbers => switch (designLanguage) {
    .material => Icons.onetwothree_outlined,
    .cupertino => CupertinoIcons.textformat_123,
  };

  /// [Icons.pause_circle_outlined] on Material, [CupertinoIcons.pause_circle] on Cupertino.
  static IconData get pauseCircle => switch (designLanguage) {
    .material => Icons.pause_circle_outlined,
    .cupertino => CupertinoIcons.pause_circle,
  };

  /// [Icons.pause_circle] on Material, [CupertinoIcons.pause_circle_fill] on Cupertino.
  static IconData get pauseCircleFill => switch (designLanguage) {
    .material => Icons.pause_circle,
    .cupertino => CupertinoIcons.pause_circle_fill,
  };

  /// [Icons.pause_presentation_outlined] on Material, [CupertinoIcons.pause_rectangle] on Cupertino.
  static IconData get pauseRectangle => switch (designLanguage) {
    .material => Icons.pause_presentation_outlined,
    .cupertino => CupertinoIcons.pause_rectangle,
  };

  /// [Icons.switch_account_outlined] on Material, [CupertinoIcons.rectangle_stack_person_crop] on Cupertino.
  static IconData get personCropRectangleStack => switch (designLanguage) {
    .material => Icons.switch_account_outlined,
    .cupertino => CupertinoIcons.rectangle_stack_person_crop,
  };

  /// [Icons.switch_account] on Material, [CupertinoIcons.rectangle_stack_person_crop_fill] on Cupertino.
  static IconData get personCropRectangleStackFill => switch (designLanguage) {
    .material => Icons.switch_account,
    .cupertino => CupertinoIcons.rectangle_stack_person_crop_fill,
  };

  /// [Icons.account_box_outlined] on Material, [CupertinoIcons.person_crop_square] on Cupertino.
  static IconData get personCropSquare => switch (designLanguage) {
    .material => Icons.account_box_outlined,
    .cupertino => CupertinoIcons.person_crop_square,
  };

  /// [Icons.account_box] on Material, [CupertinoIcons.person_crop_square_fill] on Cupertino.
  static IconData get personCropSquareFill => switch (designLanguage) {
    .material => Icons.account_box,
    .cupertino => CupertinoIcons.person_crop_square_fill,
  };

  /// [Icons.phone_callback_outlined] on Material, [CupertinoIcons.phone_arrow_down_left] on Cupertino.
  static IconData get phoneArrowDownLeft => switch (designLanguage) {
    .material => Icons.phone_callback_outlined,
    .cupertino => CupertinoIcons.phone_arrow_down_left,
  };

  /// [Icons.phone_callback] on Material, [CupertinoIcons.phone_fill_arrow_down_left] on Cupertino.
  static IconData get phoneArrowDownLeftFill => switch (designLanguage) {
    .material => Icons.phone_callback,
    .cupertino => CupertinoIcons.phone_fill_arrow_down_left,
  };

  /// [Icons.phone_forwarded_outlined] on Material, [CupertinoIcons.phone_arrow_right] on Cupertino.
  static IconData get phoneArrowRight => switch (designLanguage) {
    .material => Icons.phone_forwarded_outlined,
    .cupertino => CupertinoIcons.phone_arrow_right,
  };

  /// [Icons.phone_forwarded] on Material, [CupertinoIcons.phone_fill_arrow_right] on Cupertino.
  static IconData get phoneArrowRightFill => switch (designLanguage) {
    .material => Icons.phone_forwarded,
    .cupertino => CupertinoIcons.phone_fill_arrow_right,
  };

  /// [Icons.play_circle_outlined] on Material, [CupertinoIcons.play_circle] on Cupertino.
  static IconData get playCircle => switch (designLanguage) {
    .material => Icons.play_circle_outlined,
    .cupertino => CupertinoIcons.play_circle,
  };

  /// [Icons.play_circle] on Material, [CupertinoIcons.play_circle_fill] on Cupertino.
  static IconData get playCircleFill => switch (designLanguage) {
    .material => Icons.play_circle,
    .cupertino => CupertinoIcons.play_circle_fill,
  };

  /// [Icons.smart_display_outlined] on Material, [CupertinoIcons.play_rectangle] on Cupertino.
  static IconData get playRectangle => switch (designLanguage) {
    .material => Icons.smart_display_outlined,
    .cupertino => CupertinoIcons.play_rectangle,
  };

  /// [Icons.smart_display] on Material, [CupertinoIcons.play_rectangle_fill] on Cupertino.
  static IconData get playRectangleFill => switch (designLanguage) {
    .material => Icons.smart_display,
    .cupertino => CupertinoIcons.play_rectangle_fill,
  };

  /// [Icons.add_circle_outline] on Material, [CupertinoIcons.plus_circle] on Cupertino.
  static IconData get plusCircle => switch (designLanguage) {
    .material => Icons.add_circle_outline,
    .cupertino => CupertinoIcons.plus_circle,
  };

  /// [Icons.add_circle] on Material, [CupertinoIcons.plus_circle_fill] on Cupertino.
  static IconData get plusCircleFill => switch (designLanguage) {
    .material => Icons.add_circle,
    .cupertino => CupertinoIcons.plus_circle_fill,
  };

  /// [Icons.add_box_outlined] on Material, [CupertinoIcons.plus_square] on Cupertino.
  static IconData get plusSquare => switch (designLanguage) {
    .material => Icons.add_box_outlined,
    .cupertino => CupertinoIcons.plus_square,
  };

  /// [Icons.add_box] on Material, [CupertinoIcons.plus_square_fill] on Cupertino.
  static IconData get plusSquareFill => switch (designLanguage) {
    .material => Icons.add_box,
    .cupertino => CupertinoIcons.plus_square_fill,
  };

  /// [Icons.library_add_outlined] on Material, [CupertinoIcons.plus_square_on_square] on Cupertino.
  static IconData get plusSquareOnSquare => switch (designLanguage) {
    .material => Icons.library_add_outlined,
    .cupertino => CupertinoIcons.plus_square_on_square,
  };

  /// [Icons.library_add] on Material, [CupertinoIcons.plus_square_fill_on_square_fill] on Cupertino.
  static IconData get plusSquareOnSquareFill => switch (designLanguage) {
    .material => Icons.library_add,
    .cupertino => CupertinoIcons.plus_square_fill_on_square_fill,
  };

  /// [Icons.question_mark_outlined] on Material, [CupertinoIcons.question] on Cupertino.
  static IconData get questionmark => switch (designLanguage) {
    .material => Icons.question_mark_outlined,
    .cupertino => CupertinoIcons.question,
  };

  /// [Icons.help_center_outlined] on Material, [CupertinoIcons.question_square] on Cupertino. Mirrored
  /// in right-to-left on Material.
  static IconData get questionSquare => switch (designLanguage) {
    .material => const IconData(0xf0f6, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => CupertinoIcons.question_square,
  };

  /// [Icons.help_center] on Material, [CupertinoIcons.question_square_fill] on Cupertino. Mirrored in
  /// right-to-left on Material.
  static IconData get questionSquareFill => switch (designLanguage) {
    .material => const IconData(0xe30a, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => CupertinoIcons.question_square_fill,
  };

  /// [Icons.rectangle_outlined] on Material, [CupertinoIcons.rectangle] on Cupertino.
  static IconData get rectangle => switch (designLanguage) {
    .material => Icons.rectangle_outlined,
    .cupertino => CupertinoIcons.rectangle,
  };

  /// [Icons.rectangle] on Material, [CupertinoIcons.rectangle_fill] on Cupertino.
  static IconData get rectangleFill => switch (designLanguage) {
    .material => Icons.rectangle,
    .cupertino => CupertinoIcons.rectangle_fill,
  };

  /// [Icons.view_agenda_outlined] on Material, [CupertinoIcons.rectangle_grid_1x2] on Cupertino.
  static IconData get rectangleGrid1x2 => switch (designLanguage) {
    .material => Icons.view_agenda_outlined,
    .cupertino => CupertinoIcons.rectangle_grid_1x2,
  };

  /// [Icons.view_agenda] on Material, [CupertinoIcons.rectangle_grid_1x2_fill] on Cupertino.
  static IconData get rectangleGrid1x2Fill => switch (designLanguage) {
    .material => Icons.view_agenda,
    .cupertino => CupertinoIcons.rectangle_grid_1x2_fill,
  };

  /// [Icons.view_column_outlined] on Material, [CupertinoIcons.rectangle_split_3x1] on Cupertino.
  static IconData get rectangleSplit3x1 => switch (designLanguage) {
    .material => Icons.view_column_outlined,
    .cupertino => CupertinoIcons.rectangle_split_3x1,
  };

  /// [Icons.view_column] on Material, [CupertinoIcons.rectangle_split_3x1_fill] on Cupertino.
  static IconData get rectangleSplit3x1Fill => switch (designLanguage) {
    .material => Icons.view_column,
    .cupertino => CupertinoIcons.rectangle_split_3x1_fill,
  };

  /// [Icons.grid_on_outlined] on Material, [CupertinoIcons.rectangle_split_3x3] on Cupertino.
  static IconData get rectangleSplit3x3 => switch (designLanguage) {
    .material => Icons.grid_on_outlined,
    .cupertino => CupertinoIcons.rectangle_split_3x3,
  };

  /// [Icons.open_in_full_outlined] on Material, [CupertinoIcons.resize] on Cupertino.
  static IconData get resize => switch (designLanguage) {
    .material => Icons.open_in_full_outlined,
    .cupertino => CupertinoIcons.resize,
  };

  /// [Icons.workspace_premium_outlined] on Material, [CupertinoIcons.rosette] on Cupertino.
  static IconData get rosette => switch (designLanguage) {
    .material => Icons.workspace_premium_outlined,
    .cupertino => CupertinoIcons.rosette,
  };

  /// [Icons.gps_not_fixed_outlined] on Material, [CupertinoIcons.scope] on Cupertino.
  static IconData get scope => switch (designLanguage) {
    .material => Icons.gps_not_fixed_outlined,
    .cupertino => CupertinoIcons.scope,
  };

  /// [Icons.gesture_outlined] on Material, [CupertinoIcons.scribble] on Cupertino.
  static IconData get scribble => switch (designLanguage) {
    .material => Icons.gesture_outlined,
    .cupertino => CupertinoIcons.scribble,
  };

  /// [Icons.security_outlined] on Material, [CupertinoIcons.shield_lefthalf_fill] on Cupertino.
  static IconData get shieldLefthalfFilled => switch (designLanguage) {
    .material => Icons.security_outlined,
    .cupertino => CupertinoIcons.shield_lefthalf_fill,
  };

  /// [Icons.remove_moderator_outlined] on Material, [CupertinoIcons.shield_slash] on Cupertino.
  static IconData get shieldSlash => switch (designLanguage) {
    .material => Icons.remove_moderator_outlined,
    .cupertino => CupertinoIcons.shield_slash,
  };

  /// [Icons.remove_moderator] on Material, [CupertinoIcons.shield_slash_fill] on Cupertino.
  static IconData get shieldSlashFill => switch (designLanguage) {
    .material => Icons.remove_moderator,
    .cupertino => CupertinoIcons.shield_slash_fill,
  };

  /// [Icons.view_sidebar_outlined] on Material, [CupertinoIcons.sidebar_right] on Cupertino.
  static IconData get sidebarRight => switch (designLanguage) {
    .material => Icons.view_sidebar_outlined,
    .cupertino => CupertinoIcons.sidebar_right,
  };

  /// [Icons.adjust_outlined] on Material, [CupertinoIcons.smallcircle_fill_circle] on Cupertino.
  static IconData get smallcircleFilledCircle => switch (designLanguage) {
    .material => Icons.adjust_outlined,
    .cupertino => CupertinoIcons.smallcircle_fill_circle,
  };

  /// [Icons.ac_unit_outlined] on Material, [CupertinoIcons.snow] on Cupertino.
  static IconData get snowflake => switch (designLanguage) {
    .material => Icons.ac_unit_outlined,
    .cupertino => CupertinoIcons.snow,
  };

  /// [Icons.auto_awesome_outlined] on Material, [CupertinoIcons.sparkles] on Cupertino.
  static IconData get sparkles => switch (designLanguage) {
    .material => Icons.auto_awesome_outlined,
    .cupertino => CupertinoIcons.sparkles,
  };

  /// [Icons.check_box_outline_blank_outlined] on Material, [CupertinoIcons.square] on Cupertino.
  ///
  /// Its filled twin is Material's rounded style, since the default has sharp corners.
  static IconData get square => switch (designLanguage) {
    .material => Icons.check_box_outline_blank_outlined,
    .cupertino => CupertinoIcons.square,
  };

  /// [Icons.square_rounded] on Material, [CupertinoIcons.square_fill] on Cupertino.
  static IconData get squareFill => switch (designLanguage) {
    .material => Icons.square_rounded,
    .cupertino => CupertinoIcons.square_fill,
  };

  /// [Icons.save_alt_outlined] on Material, [CupertinoIcons.square_arrow_down] on Cupertino.
  static IconData get squareAndArrowDown => switch (designLanguage) {
    .material => Icons.save_alt_outlined,
    .cupertino => CupertinoIcons.square_arrow_down,
  };

  /// [Icons.ios_share_outlined] on Material, [CupertinoIcons.square_arrow_up] on Cupertino.
  static IconData get squareAndArrowUp => switch (designLanguage) {
    .material => Icons.ios_share_outlined,
    .cupertino => CupertinoIcons.square_arrow_up,
  };

  /// [Icons.view_module_outlined] on Material, [CupertinoIcons.square_grid_3x2] on Cupertino.
  static IconData get squareGrid3x2 => switch (designLanguage) {
    .material => Icons.view_module_outlined,
    .cupertino => CupertinoIcons.square_grid_3x2,
  };

  /// [Icons.view_module] on Material, [CupertinoIcons.square_grid_3x2_fill] on Cupertino.
  static IconData get squareGrid3x2Fill => switch (designLanguage) {
    .material => Icons.view_module,
    .cupertino => CupertinoIcons.square_grid_3x2_fill,
  };

  /// [Icons.filter_none_outlined] on Material, [CupertinoIcons.square_on_square] on Cupertino.
  static IconData get squareOnSquare => switch (designLanguage) {
    .material => Icons.filter_none_outlined,
    .cupertino => CupertinoIcons.square_on_square,
  };

  /// [Icons.view_stream_outlined] on Material, [CupertinoIcons.square_split_1x2] on Cupertino.
  static IconData get squareSplit1x2 => switch (designLanguage) {
    .material => Icons.view_stream_outlined,
    .cupertino => CupertinoIcons.square_split_1x2,
  };

  /// [Icons.view_stream] on Material, [CupertinoIcons.square_split_1x2_fill] on Cupertino.
  static IconData get squareSplit1x2Fill => switch (designLanguage) {
    .material => Icons.view_stream,
    .cupertino => CupertinoIcons.square_split_1x2_fill,
  };

  /// [Icons.window_outlined] on Material, [CupertinoIcons.square_split_2x2] on Cupertino.
  static IconData get squareSplit2x2 => switch (designLanguage) {
    .material => Icons.window_outlined,
    .cupertino => CupertinoIcons.square_split_2x2,
  };

  /// [Icons.window] on Material, [CupertinoIcons.square_split_2x2_fill] on Cupertino.
  static IconData get squareSplit2x2Fill => switch (designLanguage) {
    .material => Icons.window,
    .cupertino => CupertinoIcons.square_split_2x2_fill,
  };

  /// [Icons.stars_outlined] on Material, [CupertinoIcons.star_circle] on Cupertino.
  static IconData get starCircle => switch (designLanguage) {
    .material => Icons.stars_outlined,
    .cupertino => CupertinoIcons.star_circle,
  };

  /// [Icons.stars] on Material, [CupertinoIcons.star_circle_fill] on Cupertino.
  static IconData get starCircleFill => switch (designLanguage) {
    .material => Icons.stars,
    .cupertino => CupertinoIcons.star_circle_fill,
  };

  /// [Icons.stop_circle_outlined] on Material, [CupertinoIcons.stop_circle] on Cupertino.
  static IconData get stopCircle => switch (designLanguage) {
    .material => Icons.stop_circle_outlined,
    .cupertino => CupertinoIcons.stop_circle,
  };

  /// [Icons.stop_circle] on Material, [CupertinoIcons.stop_circle_fill] on Cupertino.
  static IconData get stopCircleFill => switch (designLanguage) {
    .material => Icons.stop_circle,
    .cupertino => CupertinoIcons.stop_circle_fill,
  };

  /// [Icons.chat_outlined] on Material, [CupertinoIcons.text_bubble] on Cupertino. Mirrored in right-to-left
  /// on both looks.
  static IconData get textBubble => switch (designLanguage) {
    .material => const IconData(0xef44, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf853,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.chat] on Material, [CupertinoIcons.text_bubble_fill] on Cupertino. Mirrored in right-to-left
  /// on both looks.
  static IconData get textBubbleFill => switch (designLanguage) {
    .material => const IconData(0xe153, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf854,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.abc_outlined] on Material, [CupertinoIcons.textformat_abc] on Cupertino.
  static IconData get textformatCharacters => switch (designLanguage) {
    .material => Icons.abc_outlined,
    .cupertino => CupertinoIcons.textformat_abc,
  };

  /// [Icons.subject_outlined] on Material, [CupertinoIcons.text_justifyleft] on Cupertino. Mirrored
  /// in right-to-left on both looks.
  static IconData get textJustifyLeading => switch (designLanguage) {
    .material => Icons.subject_outlined,
    .cupertino => const IconData(
      0xf858,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.change_history_outlined] on Material, [CupertinoIcons.triangle] on Cupertino.
  static IconData get triangle => switch (designLanguage) {
    .material => Icons.change_history_outlined,
    .cupertino => CupertinoIcons.triangle,
  };

  /// [Icons.center_focus_weak_outlined] on Material, [CupertinoIcons.viewfinder] on Cupertino.
  static IconData get viewfinder => switch (designLanguage) {
    .material => Icons.center_focus_weak_outlined,
    .cupertino => CupertinoIcons.viewfinder,
  };

  /// [Icons.graphic_eq_outlined] on Material, [CupertinoIcons.waveform] on Cupertino.
  static IconData get waveform => switch (designLanguage) {
    .material => Icons.graphic_eq_outlined,
    .cupertino => CupertinoIcons.waveform,
  };

  /// [Icons.cancel_outlined] on Material, [CupertinoIcons.xmark_circle] on Cupertino.
  static IconData get xmarkCircle => switch (designLanguage) {
    .material => Icons.cancel_outlined,
    .cupertino => CupertinoIcons.xmark_circle,
  };

  /// [Icons.cancel] on Material, [CupertinoIcons.xmark_circle_fill] on Cupertino.
  static IconData get xmarkCircleFill => switch (designLanguage) {
    .material => Icons.cancel,
    .cupertino => CupertinoIcons.xmark_circle_fill,
  };

  /// [Icons.dangerous_outlined] on Material, [CupertinoIcons.xmark_octagon] on Cupertino.
  static IconData get xmarkOctagon => switch (designLanguage) {
    .material => Icons.dangerous_outlined,
    .cupertino => CupertinoIcons.xmark_octagon,
  };

  /// [Icons.dangerous] on Material, [CupertinoIcons.xmark_octagon_fill] on Cupertino.
  static IconData get xmarkOctagonFill => switch (designLanguage) {
    .material => Icons.dangerous,
    .cupertino => CupertinoIcons.xmark_octagon_fill,
  };

  /// [Icons.cancel_presentation_outlined] on Material, [CupertinoIcons.xmark_rectangle] on Cupertino.
  static IconData get xmarkRectangle => switch (designLanguage) {
    .material => Icons.cancel_presentation_outlined,
    .cupertino => CupertinoIcons.xmark_rectangle,
  };

  /// [Icons.gpp_bad_outlined] on Material, [CupertinoIcons.xmark_shield] on Cupertino.
  static IconData get xmarkShield => switch (designLanguage) {
    .material => Icons.gpp_bad_outlined,
    .cupertino => CupertinoIcons.xmark_shield,
  };

  /// [Icons.gpp_bad] on Material, [CupertinoIcons.xmark_shield_fill] on Cupertino.
  static IconData get xmarkShieldFill => switch (designLanguage) {
    .material => Icons.gpp_bad,
    .cupertino => CupertinoIcons.xmark_shield_fill,
  };

  /// [Icons.disabled_by_default_outlined] on Material, [CupertinoIcons.xmark_square] on Cupertino.
  static IconData get xmarkSquare => switch (designLanguage) {
    .material => Icons.disabled_by_default_outlined,
    .cupertino => CupertinoIcons.xmark_square,
  };

  /// [Icons.disabled_by_default] on Material, [CupertinoIcons.xmark_square_fill] on Cupertino.
  static IconData get xmarkSquareFill => switch (designLanguage) {
    .material => Icons.disabled_by_default,
    .cupertino => CupertinoIcons.xmark_square_fill,
  };
}
