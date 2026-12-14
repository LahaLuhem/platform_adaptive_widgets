// Generated from tool/icons/pairs.dart: edit that, then `dart run tool/generate_icons.dart`.

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart' show IconData;
import 'package:material_ui/material_ui.dart' show Icons;

import '/src/utils/design_language.dart';

/// Icons that draw Material's icon or Cupertino's, whichever look `designLanguage` picks. The pairs
/// follow [the pairing rules](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/icon_pairing.md).
///
/// A release build ships only its own look's icon font ([measured](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/costs.md#icon-per-look)).
abstract final class PlatformIcons {
  /// [Icons.file_copy_outlined] on Material, [CupertinoIcons.plus_square_on_square] on Cupertino.
  static IconData get duplicate => switch (designLanguage) {
    .material => Icons.file_copy_outlined,
    .cupertino => CupertinoIcons.plus_square_on_square,
  };

  /// [Icons.file_copy] on Material, [CupertinoIcons.plus_square_fill_on_square_fill] on Cupertino.
  static IconData get duplicateFill => switch (designLanguage) {
    .material => Icons.file_copy,
    .cupertino => CupertinoIcons.plus_square_fill_on_square_fill,
  };

  /// [Icons.more_vert_outlined] on Material, [CupertinoIcons.ellipsis] on Cupertino.
  ///
  /// Android draws its overflow dots upright.
  static IconData get more => switch (designLanguage) {
    .material => Icons.more_vert_outlined,
    .cupertino => CupertinoIcons.ellipsis,
  };

  /// [Icons.share_outlined] on Material, [CupertinoIcons.square_arrow_up] on Cupertino.
  static IconData get share => switch (designLanguage) {
    .material => Icons.share_outlined,
    .cupertino => CupertinoIcons.square_arrow_up,
  };

  /// [Icons.share] on Material, [CupertinoIcons.square_arrow_up_fill] on Cupertino.
  static IconData get shareFill => switch (designLanguage) {
    .material => Icons.share,
    .cupertino => CupertinoIcons.square_arrow_up_fill,
  };

  /// [Icons.archive_outlined] on Material, [CupertinoIcons.archivebox] on Cupertino.
  static IconData get archive => switch (designLanguage) {
    .material => Icons.archive_outlined,
    .cupertino => CupertinoIcons.archivebox,
  };

  /// [Icons.archive] on Material, [CupertinoIcons.archivebox_fill] on Cupertino.
  static IconData get archiveFill => switch (designLanguage) {
    .material => Icons.archive,
    .cupertino => CupertinoIcons.archivebox_fill,
  };

  /// [Icons.arrow_back_outlined] on Material, [CupertinoIcons.back] on Cupertino. Mirrored in right-to-left
  /// on both looks.
  static IconData get back => switch (designLanguage) {
    .material => Icons.arrow_back_outlined,
    .cupertino => CupertinoIcons.back,
  };

  /// [Icons.unfold_less_outlined] on Material, [CupertinoIcons.rectangle_compress_vertical] on Cupertino.
  static IconData get collapse => switch (designLanguage) {
    .material => Icons.unfold_less_outlined,
    .cupertino => CupertinoIcons.rectangle_compress_vertical,
  };

  /// [Icons.unfold_more_outlined] on Material, [CupertinoIcons.rectangle_expand_vertical] on Cupertino.
  static IconData get expand => switch (designLanguage) {
    .material => Icons.unfold_more_outlined,
    .cupertino => CupertinoIcons.rectangle_expand_vertical,
  };

  /// [Icons.arrow_forward_outlined] on Material, [CupertinoIcons.forward] on Cupertino. Mirrored in
  /// right-to-left on both looks.
  static IconData get forward => switch (designLanguage) {
    .material => Icons.arrow_forward_outlined,
    .cupertino => CupertinoIcons.forward,
  };

  /// [Icons.content_cut_outlined] on Material, [CupertinoIcons.scissors] on Cupertino. Mirrored in right-to-left
  /// on Cupertino.
  static IconData get cut => switch (designLanguage) {
    .material => Icons.content_cut_outlined,
    .cupertino => const IconData(
      0xf7c9,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.content_copy_outlined] on Material, [CupertinoIcons.doc_on_doc] on Cupertino.
  static IconData get copy => switch (designLanguage) {
    .material => Icons.content_copy_outlined,
    .cupertino => CupertinoIcons.doc_on_doc,
  };

  /// [Icons.content_paste_outlined] on Material, [CupertinoIcons.doc_on_clipboard] on Cupertino.
  static IconData get paste => switch (designLanguage) {
    .material => Icons.content_paste_outlined,
    .cupertino => CupertinoIcons.doc_on_clipboard,
  };

  /// [Icons.done_outlined] on Material, [CupertinoIcons.checkmark] on Cupertino.
  static IconData get done => switch (designLanguage) {
    .material => Icons.done_outlined,
    .cupertino => CupertinoIcons.checkmark,
  };

  /// [Icons.close_outlined] on Material, [CupertinoIcons.xmark] on Cupertino.
  static IconData get close => switch (designLanguage) {
    .material => Icons.close_outlined,
    .cupertino => CupertinoIcons.xmark,
  };

  /// [Icons.delete_outlined] on Material, [CupertinoIcons.trash] on Cupertino.
  static IconData get delete => switch (designLanguage) {
    .material => Icons.delete_outlined,
    .cupertino => CupertinoIcons.trash,
  };

  /// [Icons.delete] on Material, [CupertinoIcons.trash_fill] on Cupertino.
  static IconData get deleteFill => switch (designLanguage) {
    .material => Icons.delete,
    .cupertino => CupertinoIcons.trash_fill,
  };

  /// [Icons.undo_outlined] on Material, [CupertinoIcons.arrow_uturn_left] on Cupertino. Mirrored in
  /// right-to-left on both looks.
  static IconData get undo => switch (designLanguage) {
    .material => Icons.undo_outlined,
    .cupertino => const IconData(
      0xf544,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.redo_outlined] on Material, [CupertinoIcons.arrow_uturn_right] on Cupertino. Mirrored in
  /// right-to-left on both looks.
  static IconData get redo => switch (designLanguage) {
    .material => Icons.redo_outlined,
    .cupertino => const IconData(
      0xf549,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.edit_square] on Material, [CupertinoIcons.square_pencil] on Cupertino.
  ///
  /// Solid on Material, which has edit_square in no other style.
  static IconData get compose => switch (designLanguage) {
    .material => Icons.edit_square,
    .cupertino => CupertinoIcons.square_pencil,
  };

  /// [Icons.drive_file_rename_outline_outlined] on Material, [CupertinoIcons.pencil] on Cupertino.
  static IconData get rename => switch (designLanguage) {
    .material => Icons.drive_file_rename_outline_outlined,
    .cupertino => CupertinoIcons.pencil,
  };

  /// [Icons.folder_outlined] on Material, [CupertinoIcons.folder] on Cupertino.
  static IconData get folder => switch (designLanguage) {
    .material => Icons.folder_outlined,
    .cupertino => CupertinoIcons.folder,
  };

  /// [Icons.folder] on Material, [CupertinoIcons.folder_fill] on Cupertino.
  static IconData get folderFill => switch (designLanguage) {
    .material => Icons.folder,
    .cupertino => CupertinoIcons.folder_fill,
  };

  /// [Icons.attach_file_outlined] on Material, [CupertinoIcons.paperclip] on Cupertino.
  static IconData get attach => switch (designLanguage) {
    .material => Icons.attach_file_outlined,
    .cupertino => CupertinoIcons.paperclip,
  };

  /// [Icons.add_outlined] on Material, [CupertinoIcons.plus] on Cupertino.
  static IconData get add => switch (designLanguage) {
    .material => Icons.add_outlined,
    .cupertino => CupertinoIcons.plus,
  };

  /// [Icons.check_circle_outlined] on Material, [CupertinoIcons.checkmark_circle] on Cupertino.
  static IconData get select => switch (designLanguage) {
    .material => Icons.check_circle_outlined,
    .cupertino => CupertinoIcons.checkmark_circle,
  };

  /// [Icons.check_circle] on Material, [CupertinoIcons.checkmark_circle_fill] on Cupertino.
  static IconData get selectFill => switch (designLanguage) {
    .material => Icons.check_circle,
    .cupertino => CupertinoIcons.checkmark_circle_fill,
  };

  /// [Icons.superscript_outlined] on Material, [CupertinoIcons.textformat_superscript] on Cupertino.
  static IconData get superscript => switch (designLanguage) {
    .material => Icons.superscript_outlined,
    .cupertino => CupertinoIcons.textformat_superscript,
  };

  /// [Icons.subscript_outlined] on Material, [CupertinoIcons.textformat_subscript] on Cupertino.
  static IconData get subscript => switch (designLanguage) {
    .material => Icons.subscript_outlined,
    .cupertino => CupertinoIcons.textformat_subscript,
  };

  /// [Icons.format_bold_outlined] on Material, [CupertinoIcons.bold] on Cupertino.
  static IconData get bold => switch (designLanguage) {
    .material => Icons.format_bold_outlined,
    .cupertino => CupertinoIcons.bold,
  };

  /// [Icons.format_italic_outlined] on Material, [CupertinoIcons.italic] on Cupertino.
  static IconData get italic => switch (designLanguage) {
    .material => Icons.format_italic_outlined,
    .cupertino => CupertinoIcons.italic,
  };

  /// [Icons.format_underlined_outlined] on Material, [CupertinoIcons.underline] on Cupertino.
  static IconData get underline => switch (designLanguage) {
    .material => Icons.format_underlined_outlined,
    .cupertino => CupertinoIcons.underline,
  };

  /// [Icons.format_align_left_outlined] on Material, [CupertinoIcons.text_alignleft] on Cupertino.
  static IconData get alignLeft => switch (designLanguage) {
    .material => Icons.format_align_left_outlined,
    .cupertino => CupertinoIcons.text_alignleft,
  };

  /// [Icons.format_align_center_outlined] on Material, [CupertinoIcons.text_aligncenter] on Cupertino.
  static IconData get alignCenter => switch (designLanguage) {
    .material => Icons.format_align_center_outlined,
    .cupertino => CupertinoIcons.text_aligncenter,
  };

  /// [Icons.format_align_right_outlined] on Material, [CupertinoIcons.text_alignright] on Cupertino.
  static IconData get alignRight => switch (designLanguage) {
    .material => Icons.format_align_right_outlined,
    .cupertino => CupertinoIcons.text_alignright,
  };

  /// [Icons.format_align_justify_outlined] on Material, [CupertinoIcons.text_justify] on Cupertino.
  static IconData get alignJustified => switch (designLanguage) {
    .material => Icons.format_align_justify_outlined,
    .cupertino => CupertinoIcons.text_justify,
  };

  /// [Icons.search_outlined] on Material, [CupertinoIcons.search] on Cupertino.
  static IconData get search => switch (designLanguage) {
    .material => Icons.search_outlined,
    .cupertino => CupertinoIcons.search,
  };

  /// [Icons.find_in_page_outlined] on Material, [CupertinoIcons.doc_text_search] on Cupertino.
  static IconData get find => switch (designLanguage) {
    .material => Icons.find_in_page_outlined,
    .cupertino => CupertinoIcons.doc_text_search,
  };

  /// [Icons.filter_list_outlined] on Material, [CupertinoIcons.line_horizontal_3_decrease] on Cupertino.
  static IconData get filter => switch (designLanguage) {
    .material => Icons.filter_list_outlined,
    .cupertino => CupertinoIcons.line_horizontal_3_decrease,
  };

  /// [Icons.print_outlined] on Material, [CupertinoIcons.printer] on Cupertino.
  static IconData get print => switch (designLanguage) {
    .material => Icons.print_outlined,
    .cupertino => CupertinoIcons.printer,
  };

  /// [Icons.print] on Material, [CupertinoIcons.printer_fill] on Cupertino.
  static IconData get printFill => switch (designLanguage) {
    .material => Icons.print,
    .cupertino => CupertinoIcons.printer_fill,
  };

  /// [Icons.account_circle_outlined] on Material, [CupertinoIcons.person_crop_circle] on Cupertino.
  static IconData get account => switch (designLanguage) {
    .material => Icons.account_circle_outlined,
    .cupertino => CupertinoIcons.person_crop_circle,
  };

  /// [Icons.account_circle] on Material, [CupertinoIcons.person_crop_circle_fill] on Cupertino.
  static IconData get accountFill => switch (designLanguage) {
    .material => Icons.account_circle,
    .cupertino => CupertinoIcons.person_crop_circle_fill,
  };

  /// [Icons.thumb_down_outlined] on Material, [CupertinoIcons.hand_thumbsdown] on Cupertino.
  static IconData get dislike => switch (designLanguage) {
    .material => Icons.thumb_down_outlined,
    .cupertino => CupertinoIcons.hand_thumbsdown,
  };

  /// [Icons.thumb_down] on Material, [CupertinoIcons.hand_thumbsdown_fill] on Cupertino.
  static IconData get dislikeFill => switch (designLanguage) {
    .material => Icons.thumb_down,
    .cupertino => CupertinoIcons.hand_thumbsdown_fill,
  };

  /// [Icons.thumb_up_outlined] on Material, [CupertinoIcons.hand_thumbsup] on Cupertino.
  static IconData get like => switch (designLanguage) {
    .material => Icons.thumb_up_outlined,
    .cupertino => CupertinoIcons.hand_thumbsup,
  };

  /// [Icons.thumb_up] on Material, [CupertinoIcons.hand_thumbsup_fill] on Cupertino.
  static IconData get likeFill => switch (designLanguage) {
    .material => Icons.thumb_up,
    .cupertino => CupertinoIcons.hand_thumbsup_fill,
  };

  /// [Icons.alarm_outlined] on Material, [CupertinoIcons.alarm] on Cupertino.
  static IconData get alarm => switch (designLanguage) {
    .material => Icons.alarm_outlined,
    .cupertino => CupertinoIcons.alarm,
  };

  /// [Icons.calendar_month_outlined] on Material, [CupertinoIcons.calendar] on Cupertino. Mirrored in
  /// right-to-left on Cupertino.
  static IconData get calendar => switch (designLanguage) {
    .material => Icons.calendar_month_outlined,
    .cupertino => const IconData(
      0xf5b0,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.arrow_downward_outlined] on Material, [CupertinoIcons.arrow_down] on Cupertino.
  static IconData get arrowDown => switch (designLanguage) {
    .material => Icons.arrow_downward_outlined,
    .cupertino => CupertinoIcons.arrow_down,
  };

  /// [Icons.west_outlined] on Material, [CupertinoIcons.arrow_left] on Cupertino.
  static IconData get arrowLeft => switch (designLanguage) {
    .material => Icons.west_outlined,
    .cupertino => CupertinoIcons.arrow_left,
  };

  /// [Icons.east_outlined] on Material, [CupertinoIcons.arrow_right] on Cupertino.
  static IconData get arrowRight => switch (designLanguage) {
    .material => Icons.east_outlined,
    .cupertino => CupertinoIcons.arrow_right,
  };

  /// [Icons.arrow_upward_outlined] on Material, [CupertinoIcons.arrow_up] on Cupertino.
  static IconData get arrowUp => switch (designLanguage) {
    .material => Icons.arrow_upward_outlined,
    .cupertino => CupertinoIcons.arrow_up,
  };

  /// [Icons.block_outlined] on Material, [CupertinoIcons.nosign] on Cupertino.
  static IconData get block => switch (designLanguage) {
    .material => Icons.block_outlined,
    .cupertino => CupertinoIcons.nosign,
  };

  /// [Icons.call_split_outlined] on Material, [CupertinoIcons.arrow_branch] on Cupertino. Mirrored in
  /// right-to-left on Material.
  static IconData get branch => switch (designLanguage) {
    .material => Icons.call_split_outlined,
    .cupertino => CupertinoIcons.arrow_branch,
  };

  /// [Icons.chat_bubble_outline] on Material, [CupertinoIcons.chat_bubble] on Cupertino. Mirrored in
  /// right-to-left on Cupertino.
  static IconData get chat => switch (designLanguage) {
    .material => Icons.chat_bubble_outline,
    .cupertino => const IconData(
      0xf3fb,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.chat_bubble] on Material, [CupertinoIcons.chat_bubble_fill] on Cupertino. Mirrored in right-to-left
  /// on Cupertino.
  static IconData get chatFill => switch (designLanguage) {
    .material => Icons.chat_bubble,
    .cupertino => const IconData(
      0xf8be,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.crop_outlined] on Material, [CupertinoIcons.crop] on Cupertino.
  static IconData get crop => switch (designLanguage) {
    .material => Icons.crop_outlined,
    .cupertino => CupertinoIcons.crop,
  };

  /// [Icons.error_outline] on Material, [CupertinoIcons.exclamationmark_circle] on Cupertino.
  static IconData get error => switch (designLanguage) {
    .material => Icons.error_outline,
    .cupertino => CupertinoIcons.exclamationmark_circle,
  };

  /// [Icons.error] on Material, [CupertinoIcons.exclamationmark_circle_fill] on Cupertino.
  static IconData get errorFill => switch (designLanguage) {
    .material => Icons.error,
    .cupertino => CupertinoIcons.exclamationmark_circle_fill,
  };

  /// [Icons.info_outlined] on Material, [CupertinoIcons.info_circle] on Cupertino.
  static IconData get info => switch (designLanguage) {
    .material => Icons.info_outlined,
    .cupertino => CupertinoIcons.info_circle,
  };

  /// [Icons.info] on Material, [CupertinoIcons.info_circle_fill] on Cupertino.
  static IconData get infoFill => switch (designLanguage) {
    .material => Icons.info,
    .cupertino => CupertinoIcons.info_circle_fill,
  };

  /// [Icons.layers_outlined] on Material, [CupertinoIcons.layers] on Cupertino.
  static IconData get layers => switch (designLanguage) {
    .material => Icons.layers_outlined,
    .cupertino => CupertinoIcons.layers,
  };

  /// [Icons.layers] on Material, [CupertinoIcons.layers_fill] on Cupertino.
  static IconData get layersFill => switch (designLanguage) {
    .material => Icons.layers,
    .cupertino => CupertinoIcons.layers_fill,
  };

  /// [Icons.list_alt_outlined] on Material, [CupertinoIcons.square_list] on Cupertino. Mirrored in right-to-left
  /// on both looks.
  static IconData get list => switch (designLanguage) {
    .material => Icons.list_alt_outlined,
    .cupertino => const IconData(
      0xf914,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.list_alt] on Material, [CupertinoIcons.square_list_fill] on Cupertino. Mirrored in right-to-left
  /// on both looks.
  static IconData get listFill => switch (designLanguage) {
    .material => Icons.list_alt,
    .cupertino => const IconData(
      0xf915,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.settings_outlined] on Material, [CupertinoIcons.gear] on Cupertino.
  static IconData get settings => switch (designLanguage) {
    .material => Icons.settings_outlined,
    .cupertino => CupertinoIcons.gear,
  };

  /// [Icons.settings] on Material, [CupertinoIcons.gear_solid] on Cupertino.
  static IconData get settingsFill => switch (designLanguage) {
    .material => Icons.settings,
    .cupertino => CupertinoIcons.gear_solid,
  };

  /// [Icons.smartphone_outlined] on Material, [CupertinoIcons.device_phone_portrait] on Cupertino.
  static IconData get smartphone => switch (designLanguage) {
    .material => Icons.smartphone_outlined,
    .cupertino => CupertinoIcons.device_phone_portrait,
  };

  /// [Icons.star_border] on Material, [CupertinoIcons.star] on Cupertino.
  static IconData get star => switch (designLanguage) {
    .material => Icons.star_border,
    .cupertino => CupertinoIcons.star,
  };

  /// [Icons.star] on Material, [CupertinoIcons.star_fill] on Cupertino.
  static IconData get starFill => switch (designLanguage) {
    .material => Icons.star,
    .cupertino => CupertinoIcons.star_fill,
  };

  /// [Icons.text_fields_outlined] on Material, [CupertinoIcons.textformat] on Cupertino.
  static IconData get textFormat => switch (designLanguage) {
    .material => Icons.text_fields_outlined,
    .cupertino => CupertinoIcons.textformat,
  };

  /// [Icons.tune_outlined] on Material, [CupertinoIcons.slider_horizontal_3] on Cupertino.
  static IconData get tune => switch (designLanguage) {
    .material => Icons.tune_outlined,
    .cupertino => CupertinoIcons.slider_horizontal_3,
  };
}

/// Icons that draw one shape on both looks, named by the shape ([the rules](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/icon_pairing.md#glyphs)).
/// [PlatformIcons] pairs by meaning instead.
abstract final class PlatformGlyphs {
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

  /// [Icons.chevron_left_outlined] on Material, [CupertinoIcons.left_chevron] on Cupertino. Mirrored
  /// in right-to-left on both looks.
  static IconData get chevronBackward => switch (designLanguage) {
    .material => Icons.chevron_left_outlined,
    .cupertino => CupertinoIcons.left_chevron,
  };

  /// [Icons.chevron_right_outlined] on Material, [CupertinoIcons.right_chevron] on Cupertino. Mirrored
  /// in right-to-left on both looks.
  static IconData get chevronForward => switch (designLanguage) {
    .material => Icons.chevron_right_outlined,
    .cupertino => CupertinoIcons.right_chevron,
  };

  /// [Icons.unfold_more_outlined] on Material, [CupertinoIcons.chevron_up_chevron_down] on Cupertino.
  static IconData get chevronUpChevronDown => switch (designLanguage) {
    .material => Icons.unfold_more_outlined,
    .cupertino => CupertinoIcons.chevron_up_chevron_down,
  };

  /// [Icons.more_horiz_outlined] on Material, [CupertinoIcons.ellipsis] on Cupertino.
  static IconData get ellipsis => switch (designLanguage) {
    .material => Icons.more_horiz_outlined,
    .cupertino => CupertinoIcons.ellipsis,
  };

  /// [Icons.more_vert_outlined] on Material, [CupertinoIcons.ellipsis_vertical] on Cupertino.
  static IconData get ellipsisVertical => switch (designLanguage) {
    .material => Icons.more_vert_outlined,
    .cupertino => CupertinoIcons.ellipsis_vertical,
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

  /// [Icons.ios_share_outlined] on Material, [CupertinoIcons.square_arrow_up] on Cupertino.
  static IconData get squareArrowUp => switch (designLanguage) {
    .material => Icons.ios_share_outlined,
    .cupertino => CupertinoIcons.square_arrow_up,
  };
}
