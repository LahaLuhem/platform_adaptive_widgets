// Named for the table, not for its row type.
// ignore_for_file: prefer-match-file-name

/// What `PlatformIcons`, `PlatformGlyphs` and `doc/icons.md` are generated from, paired by `doc/icon_pairing.md`.
/// The generator reads this file as text, it never runs.
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart' show IconData;
import 'package:material_ui/material_ui.dart' show Icons;

import 'rtl.dart';

/// Each getter's icons, by the getter's name.
const pairs = {
  // In each block: the HIG's standard icons in its order, then the rest by name.

  // Drawn differently on each look.
  'duplicate': IconPair(
    Icons.file_copy_outlined,
    CupertinoIcons.plus_square_on_square,
    rtl: .fixed,
    fill: (Icons.file_copy, CupertinoIcons.plus_square_fill_on_square_fill),
  ),
  'more': IconPair(
    Icons.more_vert_outlined,
    CupertinoIcons.ellipsis,
    rtl: .fixed,
    note: 'Android draws its overflow dots upright.',
  ),
  'share': IconPair(
    Icons.share_outlined,
    CupertinoIcons.square_arrow_up,
    rtl: .fixed,
    fill: (Icons.share, CupertinoIcons.square_arrow_up_fill),
    aliases: {'export'},
  ),
  'archive': IconPair(
    Icons.archive_outlined,
    CupertinoIcons.archivebox,
    rtl: .fixed,
    fill: (Icons.archive, CupertinoIcons.archivebox_fill),
  ),
  'back': IconPair(Icons.arrow_back_outlined, CupertinoIcons.back, rtl: .mirrored),
  'collapse': IconPair(
    Icons.unfold_less_outlined,
    CupertinoIcons.rectangle_compress_vertical,
    rtl: .fixed,
  ),
  'expand': IconPair(
    Icons.unfold_more_outlined,
    CupertinoIcons.rectangle_expand_vertical,
    rtl: .fixed,
  ),
  'forward': IconPair(Icons.arrow_forward_outlined, CupertinoIcons.forward, rtl: .mirrored),

  // Drawn alike on both looks.
  'cut': IconPair(Icons.content_cut_outlined, CupertinoIcons.scissors, rtl: .mirroredOnCupertino),
  'copy': IconPair(Icons.content_copy_outlined, CupertinoIcons.doc_on_doc, rtl: .fixed),
  'paste': IconPair(Icons.content_paste_outlined, CupertinoIcons.doc_on_clipboard, rtl: .fixed),
  'done': IconPair(Icons.done_outlined, CupertinoIcons.checkmark, rtl: .fixed, aliases: {'save'}),
  'close': IconPair(
    Icons.close_outlined,
    CupertinoIcons.xmark,
    rtl: .fixed,
    aliases: {'cancel', 'deselect'},
  ),
  'delete': IconPair(
    Icons.delete_outlined,
    CupertinoIcons.trash,
    rtl: .fixed,
    fill: (Icons.delete, CupertinoIcons.trash_fill),
  ),
  'undo': IconPair(Icons.undo_outlined, CupertinoIcons.arrow_uturn_left, rtl: .mirrored),
  'redo': IconPair(Icons.redo_outlined, CupertinoIcons.arrow_uturn_right, rtl: .mirrored),
  'compose': IconPair(
    Icons.edit_square,
    CupertinoIcons.square_pencil,
    rtl: .fixed,
    note: 'Solid on Material, which has edit_square in no other style.',
  ),
  'rename': IconPair(Icons.drive_file_rename_outline_outlined, CupertinoIcons.pencil, rtl: .fixed),
  'folder': IconPair(
    Icons.folder_outlined,
    CupertinoIcons.folder,
    rtl: .fixed,
    fill: (Icons.folder, CupertinoIcons.folder_fill),
    aliases: {'moveTo'},
  ),
  'attach': IconPair(Icons.attach_file_outlined, CupertinoIcons.paperclip, rtl: .fixed),
  'add': IconPair(Icons.add_outlined, CupertinoIcons.plus, rtl: .fixed),
  'select': IconPair(
    Icons.check_circle_outlined,
    CupertinoIcons.checkmark_circle,
    rtl: .fixed,
    fill: (Icons.check_circle, CupertinoIcons.checkmark_circle_fill),
  ),
  'superscript': IconPair(
    Icons.superscript_outlined,
    CupertinoIcons.textformat_superscript,
    rtl: .fixed,
  ),
  'subscript': IconPair(Icons.subscript_outlined, CupertinoIcons.textformat_subscript, rtl: .fixed),
  'bold': IconPair(Icons.format_bold_outlined, CupertinoIcons.bold, rtl: .fixed),
  'italic': IconPair(Icons.format_italic_outlined, CupertinoIcons.italic, rtl: .fixed),
  'underline': IconPair(Icons.format_underlined_outlined, CupertinoIcons.underline, rtl: .fixed),
  'alignLeft': IconPair(
    Icons.format_align_left_outlined,
    CupertinoIcons.text_alignleft,
    rtl: .fixed,
  ),
  'alignCenter': IconPair(
    Icons.format_align_center_outlined,
    CupertinoIcons.text_aligncenter,
    rtl: .fixed,
    aliases: {'center'},
  ),
  'alignRight': IconPair(
    Icons.format_align_right_outlined,
    CupertinoIcons.text_alignright,
    rtl: .fixed,
  ),
  'alignJustified': IconPair(
    Icons.format_align_justify_outlined,
    CupertinoIcons.text_justify,
    rtl: .fixed,
    aliases: {'justified'},
  ),
  'search': IconPair(Icons.search_outlined, CupertinoIcons.search, rtl: .fixed),
  'find': IconPair(
    Icons.find_in_page_outlined,
    CupertinoIcons.doc_text_search,
    rtl: .fixed,
    aliases: {'findAndReplace', 'findNext', 'findPrevious', 'useSelectionForFind'},
  ),
  'filter': IconPair(
    Icons.filter_list_outlined,
    CupertinoIcons.line_horizontal_3_decrease,
    rtl: .fixed,
  ),
  'print': IconPair(
    Icons.print_outlined,
    CupertinoIcons.printer,
    rtl: .fixed,
    fill: (Icons.print, CupertinoIcons.printer_fill),
  ),
  'account': IconPair(
    Icons.account_circle_outlined,
    CupertinoIcons.person_crop_circle,
    rtl: .fixed,
    fill: (Icons.account_circle, CupertinoIcons.person_crop_circle_fill),
    aliases: {'user', 'profile'},
  ),
  'dislike': IconPair(
    Icons.thumb_down_outlined,
    CupertinoIcons.hand_thumbsdown,
    rtl: .fixed,
    fill: (Icons.thumb_down, CupertinoIcons.hand_thumbsdown_fill),
  ),
  'like': IconPair(
    Icons.thumb_up_outlined,
    CupertinoIcons.hand_thumbsup,
    rtl: .fixed,
    fill: (Icons.thumb_up, CupertinoIcons.hand_thumbsup_fill),
  ),
  'alarm': IconPair(Icons.alarm_outlined, CupertinoIcons.alarm, rtl: .fixed),
  'calendar': IconPair(
    Icons.calendar_month_outlined,
    CupertinoIcons.calendar,
    rtl: .mirroredOnCupertino,
  ),
  'arrowDown': IconPair(Icons.arrow_downward_outlined, CupertinoIcons.arrow_down, rtl: .fixed),
  'arrowLeft': IconPair(Icons.west_outlined, CupertinoIcons.arrow_left, rtl: .fixed),
  'arrowRight': IconPair(Icons.east_outlined, CupertinoIcons.arrow_right, rtl: .fixed),
  'arrowUp': IconPair(Icons.arrow_upward_outlined, CupertinoIcons.arrow_up, rtl: .fixed),
  'block': IconPair(Icons.block_outlined, CupertinoIcons.nosign, rtl: .fixed),
  'branch': IconPair(
    Icons.call_split_outlined,
    CupertinoIcons.arrow_branch,
    rtl: .mirroredOnMaterial,
  ),
  'chat': IconPair(
    Icons.chat_bubble_outline,
    CupertinoIcons.chat_bubble,
    rtl: .mirroredOnCupertino,
    fill: (Icons.chat_bubble, CupertinoIcons.chat_bubble_fill),
  ),
  'crop': IconPair(Icons.crop_outlined, CupertinoIcons.crop, rtl: .fixed),
  'error': IconPair(
    Icons.error_outline,
    CupertinoIcons.exclamationmark_circle,
    rtl: .fixed,
    fill: (Icons.error, CupertinoIcons.exclamationmark_circle_fill),
  ),
  'info': IconPair(
    Icons.info_outlined,
    CupertinoIcons.info_circle,
    rtl: .fixed,
    fill: (Icons.info, CupertinoIcons.info_circle_fill),
  ),
  'layers': IconPair(
    Icons.layers_outlined,
    CupertinoIcons.layers,
    rtl: .fixed,
    fill: (Icons.layers, CupertinoIcons.layers_fill),
  ),
  'list': IconPair(
    Icons.list_alt_outlined,
    CupertinoIcons.square_list,
    rtl: .mirrored,
    fill: (Icons.list_alt, CupertinoIcons.square_list_fill),
  ),
  'settings': IconPair(
    Icons.settings_outlined,
    CupertinoIcons.gear,
    rtl: .fixed,
    fill: (Icons.settings, CupertinoIcons.gear_solid),
  ),
  'smartphone': IconPair(
    Icons.smartphone_outlined,
    CupertinoIcons.device_phone_portrait,
    rtl: .fixed,
  ),
  'star': IconPair(
    Icons.star_border,
    CupertinoIcons.star,
    rtl: .fixed,
    fill: (Icons.star, CupertinoIcons.star_fill),
  ),
  'textFormat': IconPair(Icons.text_fields_outlined, CupertinoIcons.textformat, rtl: .fixed),
  'tune': IconPair(Icons.tune_outlined, CupertinoIcons.slider_horizontal_3, rtl: .fixed),
};

/// Each glyph's icons, by the getter's name: one shape on both looks.
const glyphs = {
  'archivebox': IconPair(
    Icons.inventory_2_outlined,
    CupertinoIcons.archivebox,
    rtl: .fixed,
    fill: (Icons.inventory_2, CupertinoIcons.archivebox_fill),
  ),
  'chevronBackward': IconPair(
    Icons.chevron_left_outlined,
    CupertinoIcons.left_chevron,
    rtl: .mirrored,
  ),
  'chevronForward': IconPair(
    Icons.chevron_right_outlined,
    CupertinoIcons.right_chevron,
    rtl: .mirrored,
  ),
  'chevronUpChevronDown': IconPair(
    Icons.unfold_more_outlined,
    CupertinoIcons.chevron_up_chevron_down,
    rtl: .fixed,
  ),
  'ellipsis': IconPair(Icons.more_horiz_outlined, CupertinoIcons.ellipsis, rtl: .fixed),
  'ellipsisVertical': IconPair(
    Icons.more_vert_outlined,
    CupertinoIcons.ellipsis_vertical,
    rtl: .fixed,
  ),
  'plusSquareOnSquare': IconPair(
    Icons.library_add_outlined,
    CupertinoIcons.plus_square_on_square,
    rtl: .fixed,
    fill: (Icons.library_add, CupertinoIcons.plus_square_fill_on_square_fill),
  ),
  'squareArrowUp': IconPair(Icons.ios_share_outlined, CupertinoIcons.square_arrow_up, rtl: .fixed),
};

/// Icons with no counterpart on the other side, each with why.
const List<(IconData, String)> leftOut = [
  (CupertinoIcons.doc_on_doc_fill, 'Material has no filled copy'),
  (CupertinoIcons.doc_on_clipboard_fill, 'Material has no filled paste'),
  (CupertinoIcons.alarm_fill, 'Material has no filled alarm'),
];

/// A getter's icons: Material's, then Cupertino's.
final class const IconPair(
  final IconData material,
  final IconData cupertino, {

  /// Which looks mirror the getter, and its fill twin, in right-to-left.
  required final Rtl rtl,

  /// The `…Fill` twin's icons, where both sides draw a filled one.
  final (IconData, IconData)? fill,

  /// Other names people search for, like `cancel` for `close`.
  final Set<String> aliases = const {},

  /// What decided it, where the pairing rules didn't.
  final String? note,
});
