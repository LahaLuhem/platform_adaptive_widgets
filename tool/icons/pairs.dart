// Named for the table, not for its row type.
// ignore_for_file: prefer-match-file-name

/// What `PlatformIcons`, `PlatformGlyphs` and `doc/icons.md` are generated from, paired by `doc/icon_pairing.md`.
/// The generator reads this file as text, it never runs.
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart' show IconData;
import 'package:material_ui/material_ui.dart' show Icons;

/// Each getter's icons, by the getter's name.
const pairs = {
  // In each block: the HIG's standard icons in its order, then the rest by name.

  // Drawn differently on each look.
  'duplicate': IconPair(
    Icons.file_copy_outlined,
    CupertinoIcons.plus_square_on_square,
    fill: (Icons.file_copy, CupertinoIcons.plus_square_fill_on_square_fill),
  ),
  'more': IconPair(
    Icons.more_vert_outlined,
    CupertinoIcons.ellipsis,
    note: 'Android draws its overflow dots upright.',
  ),
  'share': IconPair(
    Icons.share_outlined,
    CupertinoIcons.square_arrow_up,
    fill: (Icons.share, CupertinoIcons.square_arrow_up_fill),
    aliases: {'export'},
  ),
  'archive': IconPair(
    Icons.archive_outlined,
    CupertinoIcons.archivebox,
    fill: (Icons.archive, CupertinoIcons.archivebox_fill),
  ),
  'back': IconPair(Icons.arrow_back_outlined, CupertinoIcons.back),
  'collapse': IconPair(Icons.unfold_less_outlined, CupertinoIcons.rectangle_compress_vertical),
  'expand': IconPair(Icons.unfold_more_outlined, CupertinoIcons.rectangle_expand_vertical),
  'forward': IconPair(Icons.arrow_forward_outlined, CupertinoIcons.forward),

  // Drawn alike on both looks.
  'cut': IconPair(Icons.content_cut_outlined, CupertinoIcons.scissors),
  'copy': IconPair(Icons.content_copy_outlined, CupertinoIcons.doc_on_doc),
  'paste': IconPair(Icons.content_paste_outlined, CupertinoIcons.doc_on_clipboard),
  'done': IconPair(Icons.done_outlined, CupertinoIcons.checkmark, aliases: {'save'}),
  'close': IconPair(Icons.close_outlined, CupertinoIcons.xmark, aliases: {'cancel', 'deselect'}),
  'delete': IconPair(
    Icons.delete_outlined,
    CupertinoIcons.trash,
    fill: (Icons.delete, CupertinoIcons.trash_fill),
  ),
  'undo': IconPair(Icons.undo_outlined, CupertinoIcons.arrow_uturn_left),
  'redo': IconPair(Icons.redo_outlined, CupertinoIcons.arrow_uturn_right),
  'compose': IconPair(
    Icons.edit_square,
    CupertinoIcons.square_pencil,
    note: 'Solid on Material, which has edit_square in no other style.',
  ),
  'rename': IconPair(Icons.drive_file_rename_outline_outlined, CupertinoIcons.pencil),
  'folder': IconPair(
    Icons.folder_outlined,
    CupertinoIcons.folder,
    fill: (Icons.folder, CupertinoIcons.folder_fill),
    aliases: {'moveTo'},
  ),
  'attach': IconPair(Icons.attach_file_outlined, CupertinoIcons.paperclip),
  'add': IconPair(Icons.add_outlined, CupertinoIcons.plus),
  'select': IconPair(
    Icons.check_circle_outlined,
    CupertinoIcons.checkmark_circle,
    fill: (Icons.check_circle, CupertinoIcons.checkmark_circle_fill),
  ),
  'superscript': IconPair(Icons.superscript_outlined, CupertinoIcons.textformat_superscript),
  'subscript': IconPair(Icons.subscript_outlined, CupertinoIcons.textformat_subscript),
  'bold': IconPair(Icons.format_bold_outlined, CupertinoIcons.bold),
  'italic': IconPair(Icons.format_italic_outlined, CupertinoIcons.italic),
  'underline': IconPair(Icons.format_underlined_outlined, CupertinoIcons.underline),
  'alignLeft': IconPair(Icons.format_align_left_outlined, CupertinoIcons.text_alignleft),
  'alignCenter': IconPair(
    Icons.format_align_center_outlined,
    CupertinoIcons.text_aligncenter,
    aliases: {'center'},
  ),
  'alignRight': IconPair(Icons.format_align_right_outlined, CupertinoIcons.text_alignright),
  'alignJustified': IconPair(
    Icons.format_align_justify_outlined,
    CupertinoIcons.text_justify,
    aliases: {'justified'},
  ),
  'search': IconPair(Icons.search_outlined, CupertinoIcons.search),
  'find': IconPair(
    Icons.find_in_page_outlined,
    CupertinoIcons.doc_text_search,
    aliases: {'findAndReplace', 'findNext', 'findPrevious', 'useSelectionForFind'},
  ),
  'filter': IconPair(Icons.filter_list_outlined, CupertinoIcons.line_horizontal_3_decrease),
  'print': IconPair(
    Icons.print_outlined,
    CupertinoIcons.printer,
    fill: (Icons.print, CupertinoIcons.printer_fill),
  ),
  'account': IconPair(
    Icons.account_circle_outlined,
    CupertinoIcons.person_crop_circle,
    fill: (Icons.account_circle, CupertinoIcons.person_crop_circle_fill),
    aliases: {'user', 'profile'},
  ),
  'dislike': IconPair(
    Icons.thumb_down_outlined,
    CupertinoIcons.hand_thumbsdown,
    fill: (Icons.thumb_down, CupertinoIcons.hand_thumbsdown_fill),
  ),
  'like': IconPair(
    Icons.thumb_up_outlined,
    CupertinoIcons.hand_thumbsup,
    fill: (Icons.thumb_up, CupertinoIcons.hand_thumbsup_fill),
  ),
  'alarm': IconPair(Icons.alarm_outlined, CupertinoIcons.alarm),
  'calendar': IconPair(Icons.calendar_month_outlined, CupertinoIcons.calendar),
  'arrowDown': IconPair(Icons.arrow_downward_outlined, CupertinoIcons.arrow_down),
  'arrowLeft': IconPair(Icons.west_outlined, CupertinoIcons.arrow_left),
  'arrowRight': IconPair(Icons.east_outlined, CupertinoIcons.arrow_right),
  'arrowUp': IconPair(Icons.arrow_upward_outlined, CupertinoIcons.arrow_up),
  'block': IconPair(Icons.block_outlined, CupertinoIcons.nosign),
  'branch': IconPair(Icons.call_split_outlined, CupertinoIcons.arrow_branch),
  'chat': IconPair(
    Icons.chat_bubble_outline,
    CupertinoIcons.chat_bubble,
    fill: (Icons.chat_bubble, CupertinoIcons.chat_bubble_fill),
  ),
  'crop': IconPair(Icons.crop_outlined, CupertinoIcons.crop),
  'error': IconPair(
    Icons.error_outline,
    CupertinoIcons.exclamationmark_circle,
    fill: (Icons.error, CupertinoIcons.exclamationmark_circle_fill),
  ),
  'info': IconPair(
    Icons.info_outlined,
    CupertinoIcons.info_circle,
    fill: (Icons.info, CupertinoIcons.info_circle_fill),
  ),
  'layers': IconPair(
    Icons.layers_outlined,
    CupertinoIcons.layers,
    fill: (Icons.layers, CupertinoIcons.layers_fill),
  ),
  'list': IconPair(
    Icons.list_alt_outlined,
    CupertinoIcons.square_list,
    fill: (Icons.list_alt, CupertinoIcons.square_list_fill),
  ),
  'settings': IconPair(
    Icons.settings_outlined,
    CupertinoIcons.gear,
    fill: (Icons.settings, CupertinoIcons.gear_solid),
  ),
  'smartphone': IconPair(Icons.smartphone_outlined, CupertinoIcons.device_phone_portrait),
  'star': IconPair(
    Icons.star_border,
    CupertinoIcons.star,
    fill: (Icons.star, CupertinoIcons.star_fill),
  ),
  'textFormat': IconPair(Icons.text_fields_outlined, CupertinoIcons.textformat),
  'tune': IconPair(Icons.tune_outlined, CupertinoIcons.slider_horizontal_3),
};

/// Each glyph's icons, by the getter's name: one shape on both looks.
const glyphs = {
  'archivebox': IconPair(
    Icons.inventory_2_outlined,
    CupertinoIcons.archivebox,
    fill: (Icons.inventory_2, CupertinoIcons.archivebox_fill),
  ),
  'chevronBackward': IconPair(Icons.chevron_left_outlined, CupertinoIcons.left_chevron),
  'chevronForward': IconPair(Icons.chevron_right_outlined, CupertinoIcons.right_chevron),
  'chevronUpChevronDown': IconPair(
    Icons.unfold_more_outlined,
    CupertinoIcons.chevron_up_chevron_down,
  ),
  'ellipsis': IconPair(Icons.more_horiz_outlined, CupertinoIcons.ellipsis),
  'ellipsisVertical': IconPair(Icons.more_vert_outlined, CupertinoIcons.ellipsis_vertical),
  'plusSquareOnSquare': IconPair(
    Icons.library_add_outlined,
    CupertinoIcons.plus_square_on_square,
    fill: (Icons.library_add, CupertinoIcons.plus_square_fill_on_square_fill),
  ),
  'squareArrowUp': IconPair(Icons.ios_share_outlined, CupertinoIcons.square_arrow_up),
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

  /// The `…Fill` twin's icons, where both sides draw a filled one.
  final (IconData, IconData)? fill,

  /// Other names people search for, like `cancel` for `close`.
  final Set<String> aliases = const {},

  /// What decided it, where the pairing rules didn't.
  final String? note,
});
