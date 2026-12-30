// Generated from tool/icons/pairs.dart: edit that, then `dart run tool/generate_icons.dart`.
// A test would only repeat that file, which the icons guard already checks.
// coverage:ignore-file

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart' show IconData;
import 'package:material_ui/material_ui.dart' show Icons;

import '/src/utils/design_language.dart';

const _materialIconFont = 'MaterialIcons';

/// Icons that draw Material's icon or Cupertino's, whichever look `designLanguage` picks. The pairs
/// follow [the pairing rules](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/icons/README.md).
///
/// A release build keeps only its own look's icons ([measured](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/costs.md#icon-per-look)).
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

  /// [Icons.playlist_add_check_outlined] on Material, [CupertinoIcons.text_badge_checkmark] on Cupertino.
  /// Mirrored in right-to-left on both looks.
  static IconData get addedToPlaylist => switch (designLanguage) {
    .material => const IconData(0xf2b5, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf84e,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.playlist_add_outlined] on Material, [CupertinoIcons.text_badge_plus] on Cupertino. Mirrored
  /// in right-to-left on both looks.
  static IconData get addToPlaylist => switch (designLanguage) {
    .material => Icons.playlist_add_outlined,
    .cupertino => const IconData(
      0xf850,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.flight_outlined] on Material, [CupertinoIcons.airplane] on Cupertino. Mirrored in right-to-left
  /// on Cupertino.
  static IconData get airplane => switch (designLanguage) {
    .material => Icons.flight_outlined,
    .cupertino => const IconData(
      0xf4d4,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.photo_album_outlined] on Material, [CupertinoIcons.rectangle_stack] on Cupertino.
  static IconData get album => switch (designLanguage) {
    .material => Icons.photo_album_outlined,
    .cupertino => CupertinoIcons.rectangle_stack,
  };

  /// [Icons.photo_album] on Material, [CupertinoIcons.rectangle_stack_fill] on Cupertino.
  static IconData get albumFill => switch (designLanguage) {
    .material => Icons.photo_album,
    .cupertino => CupertinoIcons.rectangle_stack_fill,
  };

  /// [Icons.how_to_reg_outlined] on Material, [CupertinoIcons.person_crop_circle_badge_checkmark] on
  /// Cupertino.
  static IconData get approvePerson => switch (designLanguage) {
    .material => Icons.how_to_reg_outlined,
    .cupertino => CupertinoIcons.person_crop_circle_badge_checkmark,
  };

  /// [Icons.how_to_reg] on Material, [CupertinoIcons.person_crop_circle_fill_badge_checkmark] on Cupertino.
  static IconData get approvePersonFill => switch (designLanguage) {
    .material => Icons.how_to_reg,
    .cupertino => CupertinoIcons.person_crop_circle_fill_badge_checkmark,
  };

  /// [Icons.arrow_back_outlined] on Material, [CupertinoIcons.back] on Cupertino. Mirrored in right-to-left
  /// on both looks.
  static IconData get back => switch (designLanguage) {
    .material => Icons.arrow_back_outlined,
    .cupertino => CupertinoIcons.back,
  };

  /// [Icons.barcode_reader] on Material, [CupertinoIcons.barcode_viewfinder] on Cupertino.
  static IconData get barcodeScanner => switch (designLanguage) {
    .material => Icons.barcode_reader,
    .cupertino => CupertinoIcons.barcode_viewfinder,
  };

  /// [Icons.battery_0_bar_outlined] on Material, [CupertinoIcons.battery_0] on Cupertino. Mirrored in
  /// right-to-left on Cupertino.
  static IconData get batteryEmpty => switch (designLanguage) {
    .material => Icons.battery_0_bar_outlined,
    .cupertino => const IconData(
      0xf112,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.battery_full_outlined] on Material, [CupertinoIcons.battery_100] on Cupertino. Mirrored
  /// in right-to-left on Cupertino.
  static IconData get batteryFull => switch (designLanguage) {
    .material => Icons.battery_full_outlined,
    .cupertino => const IconData(
      0xf113,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.battery_2_bar_outlined] on Material, [CupertinoIcons.battery_25] on Cupertino. Mirrored
  /// in right-to-left on Cupertino.
  static IconData get batteryLow => switch (designLanguage) {
    .material => Icons.battery_2_bar_outlined,
    .cupertino => const IconData(
      0xf115,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.book_outlined] on Material, [CupertinoIcons.book] on Cupertino.
  static IconData get book => switch (designLanguage) {
    .material => Icons.book_outlined,
    .cupertino => CupertinoIcons.book,
  };

  /// [Icons.book] on Material, [CupertinoIcons.book_fill] on Cupertino.
  static IconData get bookFill => switch (designLanguage) {
    .material => Icons.book,
    .cupertino => CupertinoIcons.book_fill,
  };

  /// [Icons.brightness_low_outlined] on Material, [CupertinoIcons.sun_min] on Cupertino.
  static IconData get brightnessLow => switch (designLanguage) {
    .material => Icons.brightness_low_outlined,
    .cupertino => CupertinoIcons.sun_min,
  };

  /// [Icons.brightness_low] on Material, [CupertinoIcons.sun_min_fill] on Cupertino.
  static IconData get brightnessLowFill => switch (designLanguage) {
    .material => Icons.brightness_low,
    .cupertino => CupertinoIcons.sun_min_fill,
  };

  /// [Icons.bug_report_outlined] on Material, [CupertinoIcons.ant] on Cupertino.
  static IconData get bug => switch (designLanguage) {
    .material => Icons.bug_report_outlined,
    .cupertino => CupertinoIcons.ant,
  };

  /// [Icons.bug_report] on Material, [CupertinoIcons.ant_fill] on Cupertino.
  static IconData get bugFill => switch (designLanguage) {
    .material => Icons.bug_report,
    .cupertino => CupertinoIcons.ant_fill,
  };

  /// [Icons.keyboard_capslock_outlined] on Material, [CupertinoIcons.capslock] on Cupertino.
  static IconData get capsLock => switch (designLanguage) {
    .material => Icons.keyboard_capslock_outlined,
    .cupertino => CupertinoIcons.capslock,
  };

  /// [Icons.category_outlined] on Material, [CupertinoIcons.square_on_circle] on Cupertino.
  static IconData get category => switch (designLanguage) {
    .material => Icons.category_outlined,
    .cupertino => CupertinoIcons.square_on_circle,
  };

  /// [Icons.category] on Material, [CupertinoIcons.square_fill_on_circle_fill] on Cupertino.
  static IconData get categoryFill => switch (designLanguage) {
    .material => Icons.category,
    .cupertino => CupertinoIcons.square_fill_on_circle_fill,
  };

  /// [Icons.code_outlined] on Material, [CupertinoIcons.chevron_left_slash_chevron_right] on Cupertino.
  static IconData get code => switch (designLanguage) {
    .material => Icons.code_outlined,
    .cupertino => CupertinoIcons.chevron_left_slash_chevron_right,
  };

  /// [Icons.unfold_less_outlined] on Material, [CupertinoIcons.rectangle_compress_vertical] on Cupertino.
  static IconData get collapse => switch (designLanguage) {
    .material => Icons.unfold_less_outlined,
    .cupertino => CupertinoIcons.rectangle_compress_vertical,
  };

  /// [Icons.business_outlined] on Material, [CupertinoIcons.building_2_fill] on Cupertino.
  ///
  /// Cupertino draws no outline buildings.
  static IconData get company => switch (designLanguage) {
    .material => Icons.business_outlined,
    .cupertino => CupertinoIcons.building_2_fill,
  };

  /// [Icons.folder_delete_outlined] on Material, [CupertinoIcons.folder_badge_minus] on Cupertino.
  static IconData get deleteFolder => switch (designLanguage) {
    .material => Icons.folder_delete_outlined,
    .cupertino => CupertinoIcons.folder_badge_minus,
  };

  /// [Icons.folder_delete] on Material, [CupertinoIcons.folder_fill_badge_minus] on Cupertino.
  static IconData get deleteFolderFill => switch (designLanguage) {
    .material => Icons.folder_delete,
    .cupertino => CupertinoIcons.folder_fill_badge_minus,
  };

  /// [Icons.download_outlined] on Material, [CupertinoIcons.square_arrow_down] on Cupertino.
  static IconData get download => switch (designLanguage) {
    .material => Icons.download_outlined,
    .cupertino => CupertinoIcons.square_arrow_down,
  };

  /// [Icons.download] on Material, [CupertinoIcons.square_arrow_down_fill] on Cupertino.
  static IconData get downloadFill => switch (designLanguage) {
    .material => Icons.download,
    .cupertino => CupertinoIcons.square_arrow_down_fill,
  };

  /// [Icons.drag_handle_outlined] on Material, [CupertinoIcons.line_horizontal_3] on Cupertino.
  static IconData get dragHandle => switch (designLanguage) {
    .material => Icons.drag_handle_outlined,
    .cupertino => CupertinoIcons.line_horizontal_3,
  };

  /// [Icons.fullscreen_exit_outlined] on Material, [CupertinoIcons.fullscreen_exit] on Cupertino.
  static IconData get exitFullscreen => switch (designLanguage) {
    .material => Icons.fullscreen_exit_outlined,
    .cupertino => CupertinoIcons.fullscreen_exit,
  };

  /// [Icons.unfold_more_outlined] on Material, [CupertinoIcons.rectangle_expand_vertical] on Cupertino.
  static IconData get expand => switch (designLanguage) {
    .material => Icons.unfold_more_outlined,
    .cupertino => CupertinoIcons.rectangle_expand_vertical,
  };

  /// [Icons.exposure_outlined] on Material, [CupertinoIcons.plusminus_circle] on Cupertino.
  static IconData get exposure => switch (designLanguage) {
    .material => Icons.exposure_outlined,
    .cupertino => CupertinoIcons.plusminus_circle,
  };

  /// [Icons.exposure] on Material, [CupertinoIcons.plusminus_circle_fill] on Cupertino.
  static IconData get exposureFill => switch (designLanguage) {
    .material => Icons.exposure,
    .cupertino => CupertinoIcons.plusminus_circle_fill,
  };

  /// [Icons.arrow_forward_outlined] on Material, [CupertinoIcons.forward] on Cupertino. Mirrored in
  /// right-to-left on both looks.
  static IconData get forward => switch (designLanguage) {
    .material => Icons.arrow_forward_outlined,
    .cupertino => CupertinoIcons.forward,
  };

  /// [Icons.forward_outlined] on Material, [CupertinoIcons.arrowshape_turn_up_right] on Cupertino. Mirrored
  /// in right-to-left on both looks.
  static IconData get forwardMessage => switch (designLanguage) {
    .material => Icons.forward_outlined,
    .cupertino => const IconData(
      0xf556,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.forward] on Material, [CupertinoIcons.arrowshape_turn_up_right_fill] on Cupertino. Mirrored
  /// in right-to-left on both looks.
  static IconData get forwardMessageFill => switch (designLanguage) {
    .material => Icons.forward,
    .cupertino => const IconData(
      0xf559,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.fullscreen_outlined] on Material, [CupertinoIcons.fullscreen] on Cupertino.
  static IconData get fullscreen => switch (designLanguage) {
    .material => Icons.fullscreen_outlined,
    .cupertino => CupertinoIcons.fullscreen,
  };

  /// [Icons.speed_outlined] on Material, [CupertinoIcons.gauge] on Cupertino.
  static IconData get gauge => switch (designLanguage) {
    .material => Icons.speed_outlined,
    .cupertino => CupertinoIcons.gauge,
  };

  /// [Icons.card_giftcard_outlined] on Material, [CupertinoIcons.gift] on Cupertino.
  static IconData get gift => switch (designLanguage) {
    .material => Icons.card_giftcard_outlined,
    .cupertino => CupertinoIcons.gift,
  };

  /// [Icons.card_giftcard] on Material, [CupertinoIcons.gift_fill] on Cupertino.
  static IconData get giftFill => switch (designLanguage) {
    .material => Icons.card_giftcard,
    .cupertino => CupertinoIcons.gift_fill,
  };

  /// [Icons.hearing_outlined] on Material, [CupertinoIcons.ear] on Cupertino.
  static IconData get hearing => switch (designLanguage) {
    .material => Icons.hearing_outlined,
    .cupertino => CupertinoIcons.ear,
  };

  /// [Icons.monitor_heart_outlined] on Material, [CupertinoIcons.waveform_path_ecg] on Cupertino.
  static IconData get heartRate => switch (designLanguage) {
    .material => Icons.monitor_heart_outlined,
    .cupertino => CupertinoIcons.waveform_path_ecg,
  };

  /// [Icons.account_tree_outlined] on Material, [CupertinoIcons.list_bullet_indent] on Cupertino. Mirrored
  /// in right-to-left on Cupertino.
  static IconData get hierarchy => switch (designLanguage) {
    .material => Icons.account_tree_outlined,
    .cupertino => const IconData(
      0xf6ea,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.wifi_tethering_outlined] on Material, [CupertinoIcons.personalhotspot] on Cupertino.
  static IconData get hotspot => switch (designLanguage) {
    .material => Icons.wifi_tethering_outlined,
    .cupertino => CupertinoIcons.personalhotspot,
  };

  /// [Icons.cyclone_outlined] on Material, [CupertinoIcons.hurricane] on Cupertino.
  static IconData get hurricane => switch (designLanguage) {
    .material => Icons.cyclone_outlined,
    .cupertino => CupertinoIcons.hurricane,
  };

  /// [Icons.call_received] on Material, [CupertinoIcons.phone_arrow_down_left] on Cupertino. Mirrored
  /// in right-to-left on Material.
  static IconData get incomingCall => switch (designLanguage) {
    .material => Icons.call_received,
    .cupertino => CupertinoIcons.phone_arrow_down_left,
  };

  /// [Icons.dialpad_outlined] on Material, [CupertinoIcons.circle_grid_3x3] on Cupertino.
  ///
  /// Material draws no outline keypad, so both its getters are solid.
  static IconData get keypad => switch (designLanguage) {
    .material => Icons.dialpad_outlined,
    .cupertino => CupertinoIcons.circle_grid_3x3,
  };

  /// [Icons.dialpad] on Material, [CupertinoIcons.circle_grid_3x3_fill] on Cupertino.
  static IconData get keypadFill => switch (designLanguage) {
    .material => Icons.dialpad,
    .cupertino => CupertinoIcons.circle_grid_3x3_fill,
  };

  /// [Icons.show_chart_outlined] on Material, [CupertinoIcons.graph_square] on Cupertino. Mirrored in
  /// right-to-left on both looks.
  ///
  /// Cupertino's isn't an SF Symbol, so it mirrors like Apple's line charts.
  static IconData get lineChart => switch (designLanguage) {
    .material => Icons.show_chart_outlined,
    .cupertino => const IconData(
      0xf8e1,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.my_location_outlined] on Material, [CupertinoIcons.location] on Cupertino.
  static IconData get location => switch (designLanguage) {
    .material => Icons.my_location_outlined,
    .cupertino => CupertinoIcons.location,
  };

  /// [Icons.location_disabled_outlined] on Material, [CupertinoIcons.location_slash] on Cupertino.
  static IconData get locationOff => switch (designLanguage) {
    .material => Icons.location_disabled_outlined,
    .cupertino => CupertinoIcons.location_slash,
  };

  /// [Icons.lyrics_outlined] on Material, [CupertinoIcons.quote_bubble] on Cupertino.
  static IconData get lyrics => switch (designLanguage) {
    .material => Icons.lyrics_outlined,
    .cupertino => CupertinoIcons.quote_bubble,
  };

  /// [Icons.lyrics] on Material, [CupertinoIcons.quote_bubble_fill] on Cupertino.
  static IconData get lyricsFill => switch (designLanguage) {
    .material => Icons.lyrics,
    .cupertino => CupertinoIcons.quote_bubble_fill,
  };

  /// [Icons.pin_drop_outlined] on Material, [CupertinoIcons.map_pin_ellipse] on Cupertino.
  static IconData get mapPin => switch (designLanguage) {
    .material => Icons.pin_drop_outlined,
    .cupertino => CupertinoIcons.map_pin_ellipse,
  };

  /// [Icons.movie_outlined] on Material, [CupertinoIcons.film] on Cupertino.
  static IconData get movie => switch (designLanguage) {
    .material => Icons.movie_outlined,
    .cupertino => CupertinoIcons.film,
  };

  /// [Icons.movie] on Material, [CupertinoIcons.film_fill] on Cupertino.
  static IconData get movieFill => switch (designLanguage) {
    .material => Icons.movie,
    .cupertino => CupertinoIcons.film_fill,
  };

  /// [Icons.library_music_outlined] on Material, [CupertinoIcons.music_albums] on Cupertino.
  static IconData get musicLibrary => switch (designLanguage) {
    .material => Icons.library_music_outlined,
    .cupertino => CupertinoIcons.music_albums,
  };

  /// [Icons.library_music] on Material, [CupertinoIcons.music_albums_fill] on Cupertino.
  static IconData get musicLibraryFill => switch (designLanguage) {
    .material => Icons.library_music,
    .cupertino => CupertinoIcons.music_albums_fill,
  };

  /// [Icons.music_video_outlined] on Material, [CupertinoIcons.tv_music_note] on Cupertino.
  static IconData get musicVideo => switch (designLanguage) {
    .material => Icons.music_video_outlined,
    .cupertino => CupertinoIcons.tv_music_note,
  };

  /// [Icons.music_video] on Material, [CupertinoIcons.tv_music_note_fill] on Cupertino.
  static IconData get musicVideoFill => switch (designLanguage) {
    .material => Icons.music_video,
    .cupertino => CupertinoIcons.tv_music_note_fill,
  };

  /// [Icons.newspaper_outlined] on Material, [CupertinoIcons.news] on Cupertino. Mirrored in right-to-left
  /// on Cupertino.
  static IconData get newspaper => switch (designLanguage) {
    .material => Icons.newspaper_outlined,
    .cupertino => const IconData(
      0xf471,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.call_made] on Material, [CupertinoIcons.phone_arrow_up_right] on Cupertino. Mirrored in
  /// right-to-left on Material.
  static IconData get outgoingCall => switch (designLanguage) {
    .material => Icons.call_made,
    .cupertino => CupertinoIcons.phone_arrow_up_right,
  };

  /// [Icons.inventory_2_outlined] on Material, [CupertinoIcons.cube_box] on Cupertino.
  static IconData get package => switch (designLanguage) {
    .material => Icons.inventory_2_outlined,
    .cupertino => CupertinoIcons.cube_box,
  };

  /// [Icons.inventory_2] on Material, [CupertinoIcons.cube_box_fill] on Cupertino.
  static IconData get packageFill => switch (designLanguage) {
    .material => Icons.inventory_2,
    .cupertino => CupertinoIcons.cube_box_fill,
  };

  /// [Icons.location_off_outlined] on Material, [CupertinoIcons.map_pin_slash] on Cupertino.
  static IconData get placeOff => switch (designLanguage) {
    .material => Icons.location_off_outlined,
    .cupertino => CupertinoIcons.map_pin_slash,
  };

  /// [Icons.add_to_queue_outlined] on Material, [CupertinoIcons.text_append] on Cupertino. Mirrored
  /// in right-to-left on Cupertino.
  static IconData get playLast => switch (designLanguage) {
    .material => Icons.add_to_queue_outlined,
    .cupertino => const IconData(
      0xf84d,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.queue_play_next_outlined] on Material, [CupertinoIcons.text_insert] on Cupertino. Mirrored
  /// in right-to-left on Cupertino.
  static IconData get playNext => switch (designLanguage) {
    .material => Icons.queue_play_next_outlined,
    .cupertino => const IconData(
      0xf856,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.format_quote_outlined] on Material, [CupertinoIcons.text_quote] on Cupertino.
  static IconData get quote => switch (designLanguage) {
    .material => Icons.format_quote_outlined,
    .cupertino => CupertinoIcons.text_quote,
  };

  /// [Icons.event_busy_outlined] on Material, [CupertinoIcons.calendar_badge_minus] on Cupertino. Mirrored
  /// in right-to-left on Cupertino.
  static IconData get removeEvent => switch (designLanguage) {
    .material => Icons.event_busy_outlined,
    .cupertino => const IconData(
      0xf5b1,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.playlist_remove_outlined] on Material, [CupertinoIcons.text_badge_xmark] on Cupertino. Mirrored
  /// in right-to-left on Cupertino.
  static IconData get removeFromPlaylist => switch (designLanguage) {
    .material => Icons.playlist_remove_outlined,
    .cupertino => const IconData(
      0xf852,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.rotate_left_outlined] on Material, [CupertinoIcons.rotate_left] on Cupertino.
  ///
  /// Material draws no outline rotate arrow, so both its getters are solid.
  static IconData get rotateLeft => switch (designLanguage) {
    .material => Icons.rotate_left_outlined,
    .cupertino => CupertinoIcons.rotate_left,
  };

  /// [Icons.rotate_left] on Material, [CupertinoIcons.rotate_left_fill] on Cupertino.
  static IconData get rotateLeftFill => switch (designLanguage) {
    .material => Icons.rotate_left,
    .cupertino => CupertinoIcons.rotate_left_fill,
  };

  /// [Icons.rotate_right_outlined] on Material, [CupertinoIcons.rotate_right] on Cupertino.
  ///
  /// Material draws no outline rotate arrow, so both its getters are solid.
  static IconData get rotateRight => switch (designLanguage) {
    .material => Icons.rotate_right_outlined,
    .cupertino => CupertinoIcons.rotate_right,
  };

  /// [Icons.rotate_right] on Material, [CupertinoIcons.rotate_right_fill] on Cupertino.
  static IconData get rotateRightFill => switch (designLanguage) {
    .material => Icons.rotate_right,
    .cupertino => CupertinoIcons.rotate_right_fill,
  };

  /// [Icons.screen_lock_rotation_outlined] on Material, [CupertinoIcons.lock_rotation] on Cupertino.
  static IconData get rotationLock => switch (designLanguage) {
    .material => Icons.screen_lock_rotation_outlined,
    .cupertino => CupertinoIcons.lock_rotation,
  };

  /// [Icons.screen_rotation_outlined] on Material, [CupertinoIcons.lock_rotation_open] on Cupertino.
  static IconData get rotationUnlocked => switch (designLanguage) {
    .material => Icons.screen_rotation_outlined,
    .cupertino => CupertinoIcons.lock_rotation_open,
  };

  /// [Icons.security_outlined] on Material, [CupertinoIcons.lock_shield] on Cupertino.
  static IconData get security => switch (designLanguage) {
    .material => Icons.security_outlined,
    .cupertino => CupertinoIcons.lock_shield,
  };

  /// [Icons.logout_outlined] on Material, [CupertinoIcons.square_arrow_left] on Cupertino. Mirrored
  /// in right-to-left on both looks.
  static IconData get signOut => switch (designLanguage) {
    .material => const IconData(0xf199, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf90c,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.bedtime_outlined] on Material, [CupertinoIcons.moon_zzz] on Cupertino.
  static IconData get sleep => switch (designLanguage) {
    .material => Icons.bedtime_outlined,
    .cupertino => CupertinoIcons.moon_zzz,
  };

  /// [Icons.bedtime] on Material, [CupertinoIcons.moon_zzz_fill] on Cupertino.
  static IconData get sleepFill => switch (designLanguage) {
    .material => Icons.bedtime,
    .cupertino => CupertinoIcons.moon_zzz_fill,
  };

  /// [Icons.slow_motion_video_outlined] on Material, [CupertinoIcons.slowmo] on Cupertino.
  static IconData get slowMotion => switch (designLanguage) {
    .material => Icons.slow_motion_video_outlined,
    .cupertino => CupertinoIcons.slowmo,
  };

  /// [Icons.snooze_outlined] on Material, [CupertinoIcons.zzz] on Cupertino.
  static IconData get snooze => switch (designLanguage) {
    .material => Icons.snooze_outlined,
    .cupertino => CupertinoIcons.zzz,
  };

  /// [Icons.sort_outlined] on Material, [CupertinoIcons.sort_down] on Cupertino. Mirrored in right-to-left
  /// on Material.
  static IconData get sort => switch (designLanguage) {
    .material => Icons.sort_outlined,
    .cupertino => CupertinoIcons.sort_down,
  };

  /// [Icons.spellcheck_outlined] on Material, [CupertinoIcons.textformat_abc_dottedunderline] on Cupertino.
  static IconData get spellCheck => switch (designLanguage) {
    .material => Icons.spellcheck_outlined,
    .cupertino => CupertinoIcons.textformat_abc_dottedunderline,
  };

  /// [Icons.sports_outlined] on Material, [CupertinoIcons.sportscourt] on Cupertino.
  ///
  /// Material draws no outline whistle, so both its getters are solid.
  static IconData get sports => switch (designLanguage) {
    .material => Icons.sports_outlined,
    .cupertino => CupertinoIcons.sportscourt,
  };

  /// [Icons.sports] on Material, [CupertinoIcons.sportscourt_fill] on Cupertino.
  static IconData get sportsFill => switch (designLanguage) {
    .material => Icons.sports,
    .cupertino => CupertinoIcons.sportscourt_fill,
  };

  /// [Icons.subtitles_outlined] on Material, [CupertinoIcons.captions_bubble] on Cupertino. Mirrored
  /// in right-to-left on Cupertino.
  static IconData get subtitles => switch (designLanguage) {
    .material => Icons.subtitles_outlined,
    .cupertino => const IconData(
      0xf5be,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.subtitles] on Material, [CupertinoIcons.captions_bubble_fill] on Cupertino. Mirrored in
  /// right-to-left on Cupertino.
  static IconData get subtitlesFill => switch (designLanguage) {
    .material => Icons.subtitles,
    .cupertino => const IconData(
      0xf5bf,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.tab_outlined] on Material, [CupertinoIcons.square_on_square] on Cupertino.
  static IconData get tabs => switch (designLanguage) {
    .material => Icons.tab_outlined,
    .cupertino => CupertinoIcons.square_on_square,
  };

  /// [Icons.format_size_outlined] on Material, [CupertinoIcons.textformat_size] on Cupertino.
  static IconData get textSize => switch (designLanguage) {
    .material => Icons.format_size_outlined,
    .cupertino => CupertinoIcons.textformat_size,
  };

  /// [Icons.timelapse_outlined] on Material, [CupertinoIcons.timelapse] on Cupertino.
  static IconData get timelapse => switch (designLanguage) {
    .material => Icons.timelapse_outlined,
    .cupertino => CupertinoIcons.timelapse,
  };

  /// [Icons.today_outlined] on Material, [CupertinoIcons.calendar_today] on Cupertino. Mirrored in right-to-left
  /// on Cupertino.
  static IconData get today => switch (designLanguage) {
    .material => Icons.today_outlined,
    .cupertino => const IconData(
      0xf8b6,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.tornado_outlined] on Material, [CupertinoIcons.tornado] on Cupertino.
  static IconData get tornado => switch (designLanguage) {
    .material => Icons.tornado_outlined,
    .cupertino => CupertinoIcons.tornado,
  };

  /// [Icons.park_outlined] on Material, [CupertinoIcons.tree] on Cupertino.
  static IconData get tree => switch (designLanguage) {
    .material => Icons.park_outlined,
    .cupertino => CupertinoIcons.tree,
  };

  /// [Icons.umbrella_outlined] on Material, [CupertinoIcons.umbrella] on Cupertino.
  static IconData get umbrella => switch (designLanguage) {
    .material => Icons.umbrella_outlined,
    .cupertino => CupertinoIcons.umbrella,
  };

  /// [Icons.umbrella] on Material, [CupertinoIcons.umbrella_fill] on Cupertino.
  static IconData get umbrellaFill => switch (designLanguage) {
    .material => Icons.umbrella,
    .cupertino => CupertinoIcons.umbrella_fill,
  };

  /// [Icons.signal_wifi_statusbar_connected_no_internet_4_outlined] on Material, [CupertinoIcons.wifi_exclamationmark]
  /// on Cupertino.
  static IconData get wifiNoInternet => switch (designLanguage) {
    .material => Icons.signal_wifi_statusbar_connected_no_internet_4_outlined,
    .cupertino => CupertinoIcons.wifi_exclamationmark,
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

  /// [Icons.add_call] on Material, [CupertinoIcons.phone_badge_plus] on Cupertino.
  static IconData get addCall => switch (designLanguage) {
    .material => Icons.add_call,
    .cupertino => CupertinoIcons.phone_badge_plus,
  };

  /// [Icons.add_comment_outlined] on Material, [CupertinoIcons.plus_bubble] on Cupertino. Mirrored in
  /// right-to-left on Cupertino.
  static IconData get addComment => switch (designLanguage) {
    .material => Icons.add_comment_outlined,
    .cupertino => const IconData(
      0xf777,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.add_comment] on Material, [CupertinoIcons.plus_bubble_fill] on Cupertino. Mirrored in right-to-left
  /// on Cupertino.
  static IconData get addCommentFill => switch (designLanguage) {
    .material => Icons.add_comment,
    .cupertino => const IconData(
      0xf778,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.person_add_outlined] on Material, [CupertinoIcons.person_badge_plus] on Cupertino.
  static IconData get addPerson => switch (designLanguage) {
    .material => Icons.person_add_outlined,
    .cupertino => CupertinoIcons.person_badge_plus,
  };

  /// [Icons.person_add] on Material, [CupertinoIcons.person_badge_plus_fill] on Cupertino.
  static IconData get addPersonFill => switch (designLanguage) {
    .material => Icons.person_add,
    .cupertino => CupertinoIcons.person_badge_plus_fill,
  };

  /// [Icons.add_shopping_cart_outlined] on Material, [CupertinoIcons.cart_badge_plus] on Cupertino.
  /// Mirrored in right-to-left on Cupertino.
  static IconData get addToCart => switch (designLanguage) {
    .material => Icons.add_shopping_cart_outlined,
    .cupertino => const IconData(
      0xf5c1,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.apps_outlined] on Material, [CupertinoIcons.square_grid_4x3_fill] on Cupertino.
  ///
  /// Neither look draws an outline app grid.
  static IconData get allApps => switch (designLanguage) {
    .material => Icons.apps_outlined,
    .cupertino => CupertinoIcons.square_grid_4x3_fill,
  };

  /// [Icons.all_inbox_outlined] on Material, [CupertinoIcons.tray_2] on Cupertino.
  static IconData get allInboxes => switch (designLanguage) {
    .material => Icons.all_inbox_outlined,
    .cupertino => CupertinoIcons.tray_2,
  };

  /// [Icons.all_inbox] on Material, [CupertinoIcons.tray_2_fill] on Cupertino.
  static IconData get allInboxesFill => switch (designLanguage) {
    .material => Icons.all_inbox,
    .cupertino => CupertinoIcons.tray_2_fill,
  };

  /// [Icons.arrow_downward_outlined] on Material, [CupertinoIcons.arrow_down] on Cupertino.
  static IconData get arrowDown => switch (designLanguage) {
    .material => Icons.arrow_downward_outlined,
    .cupertino => CupertinoIcons.arrow_down,
  };

  /// [Icons.south_west_outlined] on Material, [CupertinoIcons.arrow_down_left] on Cupertino.
  static IconData get arrowDownLeft => switch (designLanguage) {
    .material => Icons.south_west_outlined,
    .cupertino => CupertinoIcons.arrow_down_left,
  };

  /// [Icons.south_east_outlined] on Material, [CupertinoIcons.arrow_down_right] on Cupertino.
  static IconData get arrowDownRight => switch (designLanguage) {
    .material => Icons.south_east_outlined,
    .cupertino => CupertinoIcons.arrow_down_right,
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

  /// [Icons.north_west_outlined] on Material, [CupertinoIcons.arrow_up_left] on Cupertino.
  static IconData get arrowUpLeft => switch (designLanguage) {
    .material => Icons.north_west_outlined,
    .cupertino => CupertinoIcons.arrow_up_left,
  };

  /// [Icons.north_east_outlined] on Material, [CupertinoIcons.arrow_up_right] on Cupertino.
  static IconData get arrowUpRight => switch (designLanguage) {
    .material => Icons.north_east_outlined,
    .cupertino => CupertinoIcons.arrow_up_right,
  };

  /// [Icons.article_outlined] on Material, [CupertinoIcons.doc_plaintext] on Cupertino. Mirrored in
  /// right-to-left on both looks.
  static IconData get article => switch (designLanguage) {
    .material => const IconData(0xee93, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf636,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.alternate_email_outlined] on Material, [CupertinoIcons.at] on Cupertino.
  static IconData get at => switch (designLanguage) {
    .material => Icons.alternate_email_outlined,
    .cupertino => CupertinoIcons.at,
  };

  /// [Icons.file_present_outlined] on Material, [CupertinoIcons.rectangle_paperclip] on Cupertino.
  static IconData get attachedFile => switch (designLanguage) {
    .material => Icons.file_present_outlined,
    .cupertino => CupertinoIcons.rectangle_paperclip,
  };

  /// [Icons.backspace_outlined] on Material, [CupertinoIcons.delete_left] on Cupertino. Mirrored in
  /// right-to-left on both looks.
  static IconData get backspace => switch (designLanguage) {
    .material => Icons.backspace_outlined,
    .cupertino => const IconData(
      0xf621,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.backspace] on Material, [CupertinoIcons.delete_left_fill] on Cupertino. Mirrored in right-to-left
  /// on both looks.
  static IconData get backspaceFill => switch (designLanguage) {
    .material => Icons.backspace,
    .cupertino => const IconData(
      0xf622,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.healing_outlined] on Material, [CupertinoIcons.bandage] on Cupertino.
  static IconData get bandage => switch (designLanguage) {
    .material => Icons.healing_outlined,
    .cupertino => CupertinoIcons.bandage,
  };

  /// [Icons.healing] on Material, [CupertinoIcons.bandage_fill] on Cupertino.
  static IconData get bandageFill => switch (designLanguage) {
    .material => Icons.healing,
    .cupertino => CupertinoIcons.bandage_fill,
  };

  /// [Icons.bar_chart_outlined] on Material, [CupertinoIcons.chart_bar] on Cupertino. Mirrored in right-to-left
  /// on Cupertino.
  ///
  /// Material draws no outline bar chart, so both its getters are solid.
  static IconData get barChart => switch (designLanguage) {
    .material => Icons.bar_chart_outlined,
    .cupertino => const IconData(
      0xf5c5,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.bar_chart] on Material, [CupertinoIcons.chart_bar_fill] on Cupertino. Mirrored in right-to-left
  /// on Cupertino.
  static IconData get barChartFill => switch (designLanguage) {
    .material => Icons.bar_chart,
    .cupertino => const IconData(
      0xf5c6,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.bed_outlined] on Material, [CupertinoIcons.bed_double] on Cupertino.
  static IconData get bed => switch (designLanguage) {
    .material => Icons.bed_outlined,
    .cupertino => CupertinoIcons.bed_double,
  };

  /// [Icons.bed] on Material, [CupertinoIcons.bed_double_fill] on Cupertino.
  static IconData get bedFill => switch (designLanguage) {
    .material => Icons.bed,
    .cupertino => CupertinoIcons.bed_double_fill,
  };

  /// [Icons.currency_bitcoin_outlined] on Material, [CupertinoIcons.bitcoin] on Cupertino.
  static IconData get bitcoin => switch (designLanguage) {
    .material => Icons.currency_bitcoin_outlined,
    .cupertino => CupertinoIcons.bitcoin,
  };

  /// [Icons.block_outlined] on Material, [CupertinoIcons.nosign] on Cupertino.
  static IconData get block => switch (designLanguage) {
    .material => Icons.block_outlined,
    .cupertino => CupertinoIcons.nosign,
  };

  /// [Icons.bluetooth_outlined] on Material, [CupertinoIcons.bluetooth] on Cupertino.
  static IconData get bluetooth => switch (designLanguage) {
    .material => Icons.bluetooth_outlined,
    .cupertino => CupertinoIcons.bluetooth,
  };

  /// [Icons.bookmark_border] on Material, [CupertinoIcons.bookmark] on Cupertino.
  static IconData get bookmark => switch (designLanguage) {
    .material => Icons.bookmark_border,
    .cupertino => CupertinoIcons.bookmark,
  };

  /// [Icons.bookmark] on Material, [CupertinoIcons.bookmark_fill] on Cupertino.
  static IconData get bookmarkFill => switch (designLanguage) {
    .material => Icons.bookmark,
    .cupertino => CupertinoIcons.bookmark_fill,
  };

  /// [Icons.call_split_outlined] on Material, [CupertinoIcons.arrow_branch] on Cupertino. Mirrored in
  /// right-to-left on Material.
  static IconData get branch => switch (designLanguage) {
    .material => Icons.call_split_outlined,
    .cupertino => CupertinoIcons.arrow_branch,
  };

  /// [Icons.business_center_outlined] on Material, [CupertinoIcons.briefcase] on Cupertino.
  static IconData get briefcase => switch (designLanguage) {
    .material => Icons.business_center_outlined,
    .cupertino => CupertinoIcons.briefcase,
  };

  /// [Icons.business_center] on Material, [CupertinoIcons.briefcase_fill] on Cupertino.
  static IconData get briefcaseFill => switch (designLanguage) {
    .material => Icons.business_center,
    .cupertino => CupertinoIcons.briefcase_fill,
  };

  /// [Icons.brush_outlined] on Material, [CupertinoIcons.paintbrush] on Cupertino.
  static IconData get brush => switch (designLanguage) {
    .material => Icons.brush_outlined,
    .cupertino => CupertinoIcons.paintbrush,
  };

  /// [Icons.brush] on Material, [CupertinoIcons.paintbrush_fill] on Cupertino.
  static IconData get brushFill => switch (designLanguage) {
    .material => Icons.brush,
    .cupertino => CupertinoIcons.paintbrush_fill,
  };

  /// [Icons.format_list_bulleted_outlined] on Material, [CupertinoIcons.list_bullet] on Cupertino. Mirrored
  /// in right-to-left on both looks.
  static IconData get bulletedList => switch (designLanguage) {
    .material => Icons.format_list_bulleted_outlined,
    .cupertino => const IconData(
      0xf6e8,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.directions_bus_outlined] on Material, [CupertinoIcons.bus] on Cupertino.
  static IconData get bus => switch (designLanguage) {
    .material => Icons.directions_bus_outlined,
    .cupertino => CupertinoIcons.bus,
  };

  /// [Icons.photo_camera_outlined] on Material, [CupertinoIcons.camera] on Cupertino.
  static IconData get camera => switch (designLanguage) {
    .material => Icons.photo_camera_outlined,
    .cupertino => CupertinoIcons.camera,
  };

  /// [Icons.photo_camera] on Material, [CupertinoIcons.camera_fill] on Cupertino.
  static IconData get cameraFill => switch (designLanguage) {
    .material => Icons.photo_camera,
    .cupertino => CupertinoIcons.camera_fill,
  };

  /// [Icons.directions_car_outlined] on Material, [CupertinoIcons.car] on Cupertino.
  ///
  /// CupertinoIcons has no outline car.
  static IconData get car => switch (designLanguage) {
    .material => Icons.directions_car_outlined,
    .cupertino => CupertinoIcons.car,
  };

  /// [Icons.shopping_cart_outlined] on Material, [CupertinoIcons.cart] on Cupertino. Mirrored in right-to-left
  /// on Cupertino.
  static IconData get cart => switch (designLanguage) {
    .material => Icons.shopping_cart_outlined,
    .cupertino => const IconData(
      0xf3f7,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.shopping_cart] on Material, [CupertinoIcons.cart_fill] on Cupertino. Mirrored in right-to-left
  /// on Cupertino.
  static IconData get cartFill => switch (designLanguage) {
    .material => Icons.shopping_cart,
    .cupertino => const IconData(
      0xf5c2,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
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

  /// [Icons.schedule_outlined] on Material, [CupertinoIcons.clock] on Cupertino.
  static IconData get clock => switch (designLanguage) {
    .material => Icons.schedule_outlined,
    .cupertino => CupertinoIcons.clock,
  };

  /// [Icons.access_time_filled] on Material, [CupertinoIcons.clock_fill] on Cupertino.
  static IconData get clockFill => switch (designLanguage) {
    .material => Icons.access_time_filled,
    .cupertino => CupertinoIcons.clock_fill,
  };

  /// [Icons.cloud_outlined] on Material, [CupertinoIcons.cloud] on Cupertino.
  static IconData get cloud => switch (designLanguage) {
    .material => Icons.cloud_outlined,
    .cupertino => CupertinoIcons.cloud,
  };

  /// [Icons.cloud] on Material, [CupertinoIcons.cloud_fill] on Cupertino.
  static IconData get cloudFill => switch (designLanguage) {
    .material => Icons.cloud,
    .cupertino => CupertinoIcons.cloud_fill,
  };

  /// [Icons.cloud_download_outlined] on Material, [CupertinoIcons.cloud_download] on Cupertino.
  static IconData get cloudDownload => switch (designLanguage) {
    .material => Icons.cloud_download_outlined,
    .cupertino => CupertinoIcons.cloud_download,
  };

  /// [Icons.cloud_download] on Material, [CupertinoIcons.cloud_download_fill] on Cupertino.
  static IconData get cloudDownloadFill => switch (designLanguage) {
    .material => Icons.cloud_download,
    .cupertino => CupertinoIcons.cloud_download_fill,
  };

  /// [Icons.cloud_upload_outlined] on Material, [CupertinoIcons.cloud_upload] on Cupertino.
  static IconData get cloudUpload => switch (designLanguage) {
    .material => Icons.cloud_upload_outlined,
    .cupertino => CupertinoIcons.cloud_upload,
  };

  /// [Icons.cloud_upload] on Material, [CupertinoIcons.cloud_upload_fill] on Cupertino.
  static IconData get cloudUploadFill => switch (designLanguage) {
    .material => Icons.cloud_upload,
    .cupertino => CupertinoIcons.cloud_upload_fill,
  };

  /// [Icons.colorize_outlined] on Material, [CupertinoIcons.eyedropper] on Cupertino.
  static IconData get colorPicker => switch (designLanguage) {
    .material => Icons.colorize_outlined,
    .cupertino => CupertinoIcons.eyedropper,
  };

  /// [Icons.colorize] on Material, [CupertinoIcons.eyedropper_full] on Cupertino.
  static IconData get colorPickerFill => switch (designLanguage) {
    .material => Icons.colorize,
    .cupertino => CupertinoIcons.eyedropper_full,
  };

  /// [Icons.keyboard_command_key_outlined] on Material, [CupertinoIcons.command] on Cupertino.
  static IconData get command => switch (designLanguage) {
    .material => Icons.keyboard_command_key_outlined,
    .cupertino => CupertinoIcons.command,
  };

  /// [Icons.explore_outlined] on Material, [CupertinoIcons.compass] on Cupertino.
  static IconData get compass => switch (designLanguage) {
    .material => Icons.explore_outlined,
    .cupertino => CupertinoIcons.compass,
  };

  /// [Icons.explore] on Material, [CupertinoIcons.compass_fill] on Cupertino.
  static IconData get compassFill => switch (designLanguage) {
    .material => Icons.explore,
    .cupertino => CupertinoIcons.compass_fill,
  };

  /// [Icons.compost_outlined] on Material, [CupertinoIcons.leaf_arrow_circlepath] on Cupertino.
  static IconData get compost => switch (designLanguage) {
    .material => Icons.compost_outlined,
    .cupertino => CupertinoIcons.leaf_arrow_circlepath,
  };

  /// [Icons.contactless_outlined] on Material, [CupertinoIcons.radiowaves_right] on Cupertino.
  static IconData get contactless => switch (designLanguage) {
    .material => Icons.contactless_outlined,
    .cupertino => CupertinoIcons.radiowaves_right,
  };

  /// [Icons.contact_page_outlined] on Material, [CupertinoIcons.doc_person] on Cupertino.
  static IconData get contactPage => switch (designLanguage) {
    .material => Icons.contact_page_outlined,
    .cupertino => CupertinoIcons.doc_person,
  };

  /// [Icons.contact_page] on Material, [CupertinoIcons.doc_person_fill] on Cupertino.
  static IconData get contactPageFill => switch (designLanguage) {
    .material => Icons.contact_page,
    .cupertino => CupertinoIcons.doc_person_fill,
  };

  /// [Icons.contrast_outlined] on Material, [CupertinoIcons.circle_lefthalf_fill] on Cupertino. Mirrored
  /// in right-to-left on Material.
  static IconData get contrast => switch (designLanguage) {
    .material => const IconData(0xf05d2, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => CupertinoIcons.circle_lefthalf_fill,
  };

  /// [Icons.keyboard_control_key_outlined] on Material, [CupertinoIcons.control] on Cupertino.
  static IconData get control => switch (designLanguage) {
    .material => Icons.keyboard_control_key_outlined,
    .cupertino => CupertinoIcons.control,
  };

  /// [Icons.forum_outlined] on Material, [CupertinoIcons.bubble_left_bubble_right] on Cupertino.
  static IconData get conversation => switch (designLanguage) {
    .material => Icons.forum_outlined,
    .cupertino => CupertinoIcons.bubble_left_bubble_right,
  };

  /// [Icons.forum] on Material, [CupertinoIcons.bubble_left_bubble_right_fill] on Cupertino.
  static IconData get conversationFill => switch (designLanguage) {
    .material => Icons.forum,
    .cupertino => CupertinoIcons.bubble_left_bubble_right_fill,
  };

  /// [Icons.credit_card_outlined] on Material, [CupertinoIcons.creditcard] on Cupertino.
  static IconData get creditCard => switch (designLanguage) {
    .material => Icons.credit_card_outlined,
    .cupertino => CupertinoIcons.creditcard,
  };

  /// [Icons.credit_card] on Material, [CupertinoIcons.creditcard_fill] on Cupertino.
  static IconData get creditCardFill => switch (designLanguage) {
    .material => Icons.credit_card,
    .cupertino => CupertinoIcons.creditcard_fill,
  };

  /// [Icons.crop_outlined] on Material, [CupertinoIcons.crop] on Cupertino.
  static IconData get crop => switch (designLanguage) {
    .material => Icons.crop_outlined,
    .cupertino => CupertinoIcons.crop,
  };

  /// [Icons.crop_rotate_outlined] on Material, [CupertinoIcons.crop_rotate] on Cupertino.
  static IconData get cropRotate => switch (designLanguage) {
    .material => Icons.crop_rotate_outlined,
    .cupertino => CupertinoIcons.crop_rotate,
  };

  /// [Icons.dashboard_outlined] on Material, [CupertinoIcons.rectangle_3_offgrid] on Cupertino.
  static IconData get dashboard => switch (designLanguage) {
    .material => Icons.dashboard_outlined,
    .cupertino => CupertinoIcons.rectangle_3_offgrid,
  };

  /// [Icons.dashboard] on Material, [CupertinoIcons.rectangle_3_offgrid_fill] on Cupertino.
  static IconData get dashboardFill => switch (designLanguage) {
    .material => Icons.dashboard,
    .cupertino => CupertinoIcons.rectangle_3_offgrid_fill,
  };

  /// [Icons.delete_forever_outlined] on Material, [CupertinoIcons.bin_xmark] on Cupertino.
  static IconData get deleteForever => switch (designLanguage) {
    .material => Icons.delete_forever_outlined,
    .cupertino => CupertinoIcons.bin_xmark,
  };

  /// [Icons.delete_forever] on Material, [CupertinoIcons.bin_xmark_fill] on Cupertino.
  static IconData get deleteForeverFill => switch (designLanguage) {
    .material => Icons.delete_forever,
    .cupertino => CupertinoIcons.bin_xmark_fill,
  };

  /// [Icons.desktop_windows_outlined] on Material, [CupertinoIcons.desktopcomputer] on Cupertino.
  static IconData get desktop => switch (designLanguage) {
    .material => Icons.desktop_windows_outlined,
    .cupertino => CupertinoIcons.desktopcomputer,
  };

  /// [Icons.directions_outlined] on Material, [CupertinoIcons.arrow_up_right_diamond] on Cupertino.
  /// Mirrored in right-to-left on Material.
  static IconData get directions => switch (designLanguage) {
    .material => const IconData(0xefc8, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => CupertinoIcons.arrow_up_right_diamond,
  };

  /// [Icons.directions] on Material, [CupertinoIcons.arrow_up_right_diamond_fill] on Cupertino. Mirrored
  /// in right-to-left on Material.
  static IconData get directionsFill => switch (designLanguage) {
    .material => const IconData(0xe1d1, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => CupertinoIcons.arrow_up_right_diamond_fill,
  };

  /// [Icons.insert_drive_file_outlined] on Material, [CupertinoIcons.doc] on Cupertino. Mirrored in
  /// right-to-left on Material.
  static IconData get document => switch (designLanguage) {
    .material => const IconData(0xf12d, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => CupertinoIcons.doc,
  };

  /// [Icons.insert_drive_file] on Material, [CupertinoIcons.doc_fill] on Cupertino. Mirrored in right-to-left
  /// on Material.
  static IconData get documentFill => switch (designLanguage) {
    .material => const IconData(0xe342, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => CupertinoIcons.doc_fill,
  };

  /// [Icons.attach_money_outlined] on Material, [CupertinoIcons.money_dollar] on Cupertino.
  static IconData get dollar => switch (designLanguage) {
    .material => Icons.attach_money_outlined,
    .cupertino => CupertinoIcons.money_dollar,
  };

  /// [Icons.download_for_offline_outlined] on Material, [CupertinoIcons.arrow_down_circle] on Cupertino.
  static IconData get downloadForOffline => switch (designLanguage) {
    .material => Icons.download_for_offline_outlined,
    .cupertino => CupertinoIcons.arrow_down_circle,
  };

  /// [Icons.download_for_offline] on Material, [CupertinoIcons.arrow_down_circle_fill] on Cupertino.
  static IconData get downloadForOfflineFill => switch (designLanguage) {
    .material => Icons.download_for_offline,
    .cupertino => CupertinoIcons.arrow_down_circle_fill,
  };

  /// [Icons.draw_outlined] on Material, [CupertinoIcons.pencil_outline] on Cupertino.
  static IconData get draw => switch (designLanguage) {
    .material => Icons.draw_outlined,
    .cupertino => CupertinoIcons.pencil_outline,
  };

  /// [Icons.edit_outlined] on Material, [CupertinoIcons.pen] on Cupertino.
  static IconData get edit => switch (designLanguage) {
    .material => Icons.edit_outlined,
    .cupertino => CupertinoIcons.pen,
  };

  /// [Icons.edit_off_outlined] on Material, [CupertinoIcons.pencil_slash] on Cupertino.
  static IconData get editOff => switch (designLanguage) {
    .material => Icons.edit_off_outlined,
    .cupertino => CupertinoIcons.pencil_slash,
  };

  /// [Icons.eject_outlined] on Material, [CupertinoIcons.eject] on Cupertino.
  static IconData get eject => switch (designLanguage) {
    .material => Icons.eject_outlined,
    .cupertino => CupertinoIcons.eject,
  };

  /// [Icons.eject] on Material, [CupertinoIcons.eject_fill] on Cupertino.
  static IconData get ejectFill => switch (designLanguage) {
    .material => Icons.eject,
    .cupertino => CupertinoIcons.eject_fill,
  };

  /// [Icons.emergency_outlined] on Material, [CupertinoIcons.staroflife] on Cupertino.
  static IconData get emergency => switch (designLanguage) {
    .material => Icons.emergency_outlined,
    .cupertino => CupertinoIcons.staroflife,
  };

  /// [Icons.emergency] on Material, [CupertinoIcons.staroflife_fill] on Cupertino.
  static IconData get emergencyFill => switch (designLanguage) {
    .material => Icons.emergency,
    .cupertino => CupertinoIcons.staroflife_fill,
  };

  /// [Icons.call_end_outlined] on Material, [CupertinoIcons.phone_down] on Cupertino.
  static IconData get endCall => switch (designLanguage) {
    .material => Icons.call_end_outlined,
    .cupertino => CupertinoIcons.phone_down,
  };

  /// [Icons.call_end] on Material, [CupertinoIcons.phone_down_fill] on Cupertino.
  static IconData get endCallFill => switch (designLanguage) {
    .material => Icons.call_end,
    .cupertino => CupertinoIcons.phone_down_fill,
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

  /// [Icons.euro_outlined] on Material, [CupertinoIcons.money_euro] on Cupertino.
  static IconData get euro => switch (designLanguage) {
    .material => Icons.euro_outlined,
    .cupertino => CupertinoIcons.money_euro,
  };

  /// [Icons.fast_forward_outlined] on Material, [CupertinoIcons.forward_fill] on Cupertino.
  ///
  /// CupertinoIcons has no outline fast-forward: its plain forward is the old chevron.
  static IconData get fastForward => switch (designLanguage) {
    .material => Icons.fast_forward_outlined,
    .cupertino => CupertinoIcons.forward_fill,
  };

  /// [Icons.favorite_border] on Material, [CupertinoIcons.heart] on Cupertino.
  static IconData get favorite => switch (designLanguage) {
    .material => Icons.favorite_border,
    .cupertino => CupertinoIcons.heart,
  };

  /// [Icons.favorite] on Material, [CupertinoIcons.heart_fill] on Cupertino.
  static IconData get favoriteFill => switch (designLanguage) {
    .material => Icons.favorite,
    .cupertino => CupertinoIcons.heart_fill,
  };

  /// [Icons.feedback_outlined] on Material, [CupertinoIcons.exclamationmark_bubble] on Cupertino. Mirrored
  /// in right-to-left on Cupertino.
  static IconData get feedback => switch (designLanguage) {
    .material => Icons.feedback_outlined,
    .cupertino => const IconData(
      0xf656,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.feedback] on Material, [CupertinoIcons.exclamationmark_bubble_fill] on Cupertino. Mirrored
  /// in right-to-left on Cupertino.
  static IconData get feedbackFill => switch (designLanguage) {
    .material => Icons.feedback,
    .cupertino => const IconData(
      0xf657,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.flag_outlined] on Material, [CupertinoIcons.flag] on Cupertino. Mirrored in right-to-left
  /// on Material.
  static IconData get flag => switch (designLanguage) {
    .material => const IconData(0xf07b, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => CupertinoIcons.flag,
  };

  /// [Icons.flag] on Material, [CupertinoIcons.flag_fill] on Cupertino. Mirrored in right-to-left on
  /// Material.
  static IconData get flagFill => switch (designLanguage) {
    .material => const IconData(0xe28e, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => CupertinoIcons.flag_fill,
  };

  /// [Icons.local_fire_department_outlined] on Material, [CupertinoIcons.flame] on Cupertino.
  static IconData get flame => switch (designLanguage) {
    .material => Icons.local_fire_department_outlined,
    .cupertino => CupertinoIcons.flame,
  };

  /// [Icons.local_fire_department] on Material, [CupertinoIcons.flame_fill] on Cupertino.
  static IconData get flameFill => switch (designLanguage) {
    .material => Icons.local_fire_department,
    .cupertino => CupertinoIcons.flame_fill,
  };

  /// [Icons.flash_on_outlined] on Material, [CupertinoIcons.bolt] on Cupertino.
  ///
  /// Material draws no outline bolt, so both its getters are solid.
  static IconData get flash => switch (designLanguage) {
    .material => Icons.flash_on_outlined,
    .cupertino => CupertinoIcons.bolt,
  };

  /// [Icons.flash_on] on Material, [CupertinoIcons.bolt_fill] on Cupertino.
  static IconData get flashFill => switch (designLanguage) {
    .material => Icons.flash_on,
    .cupertino => CupertinoIcons.bolt_fill,
  };

  /// [Icons.flash_auto] on Material, [CupertinoIcons.bolt_badge_a] on Cupertino.
  ///
  /// Material draws no outline flash_auto.
  static IconData get flashAuto => switch (designLanguage) {
    .material => Icons.flash_auto,
    .cupertino => CupertinoIcons.bolt_badge_a,
  };

  /// [Icons.flash_off_outlined] on Material, [CupertinoIcons.bolt_slash] on Cupertino.
  ///
  /// Material draws no outline bolt, so both its getters are solid.
  static IconData get flashOff => switch (designLanguage) {
    .material => Icons.flash_off_outlined,
    .cupertino => CupertinoIcons.bolt_slash,
  };

  /// [Icons.flash_off] on Material, [CupertinoIcons.bolt_slash_fill] on Cupertino.
  static IconData get flashOffFill => switch (designLanguage) {
    .material => Icons.flash_off,
    .cupertino => CupertinoIcons.bolt_slash_fill,
  };

  /// [Icons.science_outlined] on Material, [CupertinoIcons.lab_flask] on Cupertino.
  static IconData get flask => switch (designLanguage) {
    .material => Icons.science_outlined,
    .cupertino => CupertinoIcons.lab_flask,
  };

  /// [Icons.science] on Material, [CupertinoIcons.lab_flask_solid] on Cupertino.
  static IconData get flaskFill => switch (designLanguage) {
    .material => Icons.science,
    .cupertino => CupertinoIcons.lab_flask_solid,
  };

  /// [Icons.flip_outlined] on Material, [CupertinoIcons.square_fill_line_vertical_square] on Cupertino.
  static IconData get flip => switch (designLanguage) {
    .material => Icons.flip_outlined,
    .cupertino => CupertinoIcons.square_fill_line_vertical_square,
  };

  /// [Icons.save_outlined] on Material, [CupertinoIcons.floppy_disk] on Cupertino.
  ///
  /// CupertinoIcons has no outline floppy disk.
  static IconData get floppyDisk => switch (designLanguage) {
    .material => Icons.save_outlined,
    .cupertino => CupertinoIcons.floppy_disk,
  };

  /// [Icons.schema_outlined] on Material, [CupertinoIcons.flowchart] on Cupertino.
  static IconData get flowchart => switch (designLanguage) {
    .material => Icons.schema_outlined,
    .cupertino => CupertinoIcons.flowchart,
  };

  /// [Icons.schema] on Material, [CupertinoIcons.flowchart_fill] on Cupertino.
  static IconData get flowchartFill => switch (designLanguage) {
    .material => Icons.schema,
    .cupertino => CupertinoIcons.flowchart_fill,
  };

  /// [Icons.foggy] on Material, [CupertinoIcons.cloud_fog] on Cupertino.
  static IconData get fog => switch (designLanguage) {
    .material => Icons.foggy,
    .cupertino => CupertinoIcons.cloud_fog,
  };

  /// [Icons.sports_esports_outlined] on Material, [CupertinoIcons.gamecontroller] on Cupertino.
  static IconData get gameController => switch (designLanguage) {
    .material => Icons.sports_esports_outlined,
    .cupertino => CupertinoIcons.gamecontroller,
  };

  /// [Icons.sports_esports] on Material, [CupertinoIcons.gamecontroller_fill] on Cupertino.
  static IconData get gameControllerFill => switch (designLanguage) {
    .material => Icons.sports_esports,
    .cupertino => CupertinoIcons.gamecontroller_fill,
  };

  /// [Icons.language_outlined] on Material, [CupertinoIcons.globe] on Cupertino.
  static IconData get globe => switch (designLanguage) {
    .material => Icons.language_outlined,
    .cupertino => CupertinoIcons.globe,
  };

  /// [Icons.grid_view_outlined] on Material, [CupertinoIcons.square_grid_2x2] on Cupertino.
  static IconData get gridView => switch (designLanguage) {
    .material => Icons.grid_view_outlined,
    .cupertino => CupertinoIcons.square_grid_2x2,
  };

  /// [Icons.grid_view] on Material, [CupertinoIcons.square_grid_2x2_fill] on Cupertino.
  static IconData get gridViewFill => switch (designLanguage) {
    .material => Icons.grid_view,
    .cupertino => CupertinoIcons.square_grid_2x2_fill,
  };

  /// [Icons.groups_outlined] on Material, [CupertinoIcons.person_3] on Cupertino.
  ///
  /// Material draws no outline group, so both its getters are solid.
  static IconData get group => switch (designLanguage) {
    .material => Icons.groups_outlined,
    .cupertino => CupertinoIcons.person_3,
  };

  /// [Icons.groups] on Material, [CupertinoIcons.person_3_fill] on Cupertino.
  static IconData get groupFill => switch (designLanguage) {
    .material => Icons.groups,
    .cupertino => CupertinoIcons.person_3_fill,
  };

  /// [Icons.hardware_outlined] on Material, [CupertinoIcons.hammer] on Cupertino.
  static IconData get hammer => switch (designLanguage) {
    .material => Icons.hardware_outlined,
    .cupertino => CupertinoIcons.hammer,
  };

  /// [Icons.hardware] on Material, [CupertinoIcons.hammer_fill] on Cupertino.
  static IconData get hammerFill => switch (designLanguage) {
    .material => Icons.hardware,
    .cupertino => CupertinoIcons.hammer_fill,
  };

  /// [Icons.headphones_outlined] on Material, [CupertinoIcons.headphones] on Cupertino.
  static IconData get headphones => switch (designLanguage) {
    .material => Icons.headphones_outlined,
    .cupertino => CupertinoIcons.headphones,
  };

  /// [Icons.help_outline] on Material, [CupertinoIcons.question_circle] on Cupertino. Mirrored in right-to-left
  /// on Material.
  static IconData get help => switch (designLanguage) {
    .material => Icons.help_outline,
    .cupertino => CupertinoIcons.question_circle,
  };

  /// [Icons.help] on Material, [CupertinoIcons.question_circle_fill] on Cupertino. Mirrored in right-to-left
  /// on Material.
  static IconData get helpFill => switch (designLanguage) {
    .material => Icons.help,
    .cupertino => CupertinoIcons.question_circle_fill,
  };

  /// [Icons.visibility_off_outlined] on Material, [CupertinoIcons.eye_slash] on Cupertino.
  static IconData get hide => switch (designLanguage) {
    .material => Icons.visibility_off_outlined,
    .cupertino => CupertinoIcons.eye_slash,
  };

  /// [Icons.visibility_off] on Material, [CupertinoIcons.eye_slash_fill] on Cupertino.
  static IconData get hideFill => switch (designLanguage) {
    .material => Icons.visibility_off,
    .cupertino => CupertinoIcons.eye_slash_fill,
  };

  /// [Icons.keyboard_hide_outlined] on Material, [CupertinoIcons.keyboard_chevron_compact_down] on Cupertino.
  static IconData get hideKeyboard => switch (designLanguage) {
    .material => Icons.keyboard_hide_outlined,
    .cupertino => CupertinoIcons.keyboard_chevron_compact_down,
  };

  /// [Icons.home_outlined] on Material, [CupertinoIcons.house] on Cupertino.
  static IconData get home => switch (designLanguage) {
    .material => Icons.home_outlined,
    .cupertino => CupertinoIcons.house,
  };

  /// [Icons.home] on Material, [CupertinoIcons.house_fill] on Cupertino.
  static IconData get homeFill => switch (designLanguage) {
    .material => Icons.home,
    .cupertino => CupertinoIcons.house_fill,
  };

  /// [Icons.hourglass_empty_outlined] on Material, [CupertinoIcons.hourglass] on Cupertino.
  static IconData get hourglass => switch (designLanguage) {
    .material => Icons.hourglass_empty_outlined,
    .cupertino => CupertinoIcons.hourglass,
  };

  /// [Icons.house_outlined] on Material, [CupertinoIcons.house_alt] on Cupertino.
  static IconData get house => switch (designLanguage) {
    .material => Icons.house_outlined,
    .cupertino => CupertinoIcons.house_alt,
  };

  /// [Icons.house] on Material, [CupertinoIcons.house_alt_fill] on Cupertino.
  static IconData get houseFill => switch (designLanguage) {
    .material => Icons.house,
    .cupertino => CupertinoIcons.house_alt_fill,
  };

  /// [Icons.badge_outlined] on Material, [CupertinoIcons.person_crop_rectangle] on Cupertino.
  static IconData get idBadge => switch (designLanguage) {
    .material => Icons.badge_outlined,
    .cupertino => CupertinoIcons.person_crop_rectangle,
  };

  /// [Icons.badge] on Material, [CupertinoIcons.person_crop_rectangle_fill] on Cupertino.
  static IconData get idBadgeFill => switch (designLanguage) {
    .material => Icons.badge,
    .cupertino => CupertinoIcons.person_crop_rectangle_fill,
  };

  /// [Icons.inbox_outlined] on Material, [CupertinoIcons.tray] on Cupertino.
  static IconData get inbox => switch (designLanguage) {
    .material => Icons.inbox_outlined,
    .cupertino => CupertinoIcons.tray,
  };

  /// [Icons.inbox] on Material, [CupertinoIcons.tray_fill] on Cupertino.
  static IconData get inboxFill => switch (designLanguage) {
    .material => Icons.inbox,
    .cupertino => CupertinoIcons.tray_fill,
  };

  /// [Icons.format_indent_increase_outlined] on Material, [CupertinoIcons.increase_indent] on Cupertino.
  /// Mirrored in right-to-left on Material.
  static IconData get indent => switch (designLanguage) {
    .material => Icons.format_indent_increase_outlined,
    .cupertino => CupertinoIcons.increase_indent,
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

  /// [Icons.keyboard_outlined] on Material, [CupertinoIcons.keyboard] on Cupertino.
  static IconData get keyboard => switch (designLanguage) {
    .material => Icons.keyboard_outlined,
    .cupertino => CupertinoIcons.keyboard,
  };

  /// [Icons.laptop_outlined] on Material, [CupertinoIcons.device_laptop] on Cupertino.
  static IconData get laptop => switch (designLanguage) {
    .material => Icons.laptop_outlined,
    .cupertino => CupertinoIcons.device_laptop,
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

  /// [Icons.layers_clear_outlined] on Material, [CupertinoIcons.square_stack_3d_up_slash] on Cupertino.
  static IconData get layersOff => switch (designLanguage) {
    .material => Icons.layers_clear_outlined,
    .cupertino => CupertinoIcons.square_stack_3d_up_slash,
  };

  /// [Icons.layers_clear] on Material, [CupertinoIcons.square_stack_3d_up_slash_fill] on Cupertino.
  static IconData get layersOffFill => switch (designLanguage) {
    .material => Icons.layers_clear,
    .cupertino => CupertinoIcons.square_stack_3d_up_slash_fill,
  };

  /// [Icons.lightbulb_outline] on Material, [CupertinoIcons.lightbulb] on Cupertino.
  static IconData get lightbulb => switch (designLanguage) {
    .material => Icons.lightbulb_outline,
    .cupertino => CupertinoIcons.lightbulb,
  };

  /// [Icons.lightbulb] on Material, [CupertinoIcons.lightbulb_fill] on Cupertino.
  static IconData get lightbulbFill => switch (designLanguage) {
    .material => Icons.lightbulb,
    .cupertino => CupertinoIcons.lightbulb_fill,
  };

  /// [Icons.link_outlined] on Material, [CupertinoIcons.link] on Cupertino.
  static IconData get link => switch (designLanguage) {
    .material => Icons.link_outlined,
    .cupertino => CupertinoIcons.link,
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

  /// [Icons.lock_outline] on Material, [CupertinoIcons.lock] on Cupertino.
  static IconData get lock => switch (designLanguage) {
    .material => Icons.lock_outline,
    .cupertino => CupertinoIcons.lock,
  };

  /// [Icons.lock] on Material, [CupertinoIcons.lock_fill] on Cupertino.
  static IconData get lockFill => switch (designLanguage) {
    .material => Icons.lock,
    .cupertino => CupertinoIcons.lock_fill,
  };

  /// [Icons.lock_open_outlined] on Material, [CupertinoIcons.lock_open] on Cupertino.
  static IconData get lockOpen => switch (designLanguage) {
    .material => Icons.lock_open_outlined,
    .cupertino => CupertinoIcons.lock_open,
  };

  /// [Icons.lock_open] on Material, [CupertinoIcons.lock_open_fill] on Cupertino.
  static IconData get lockOpenFill => switch (designLanguage) {
    .material => Icons.lock_open,
    .cupertino => CupertinoIcons.lock_open_fill,
  };

  /// [Icons.auto_fix_high_outlined] on Material, [CupertinoIcons.wand_stars] on Cupertino.
  static IconData get magicWand => switch (designLanguage) {
    .material => Icons.auto_fix_high_outlined,
    .cupertino => CupertinoIcons.wand_stars,
  };

  /// [Icons.mail_outlined] on Material, [CupertinoIcons.envelope] on Cupertino.
  static IconData get mail => switch (designLanguage) {
    .material => Icons.mail_outlined,
    .cupertino => CupertinoIcons.envelope,
  };

  /// [Icons.mail] on Material, [CupertinoIcons.envelope_fill] on Cupertino.
  static IconData get mailFill => switch (designLanguage) {
    .material => Icons.mail,
    .cupertino => CupertinoIcons.envelope_fill,
  };

  /// [Icons.drafts_outlined] on Material, [CupertinoIcons.envelope_open] on Cupertino.
  static IconData get mailOpen => switch (designLanguage) {
    .material => Icons.drafts_outlined,
    .cupertino => CupertinoIcons.envelope_open,
  };

  /// [Icons.drafts] on Material, [CupertinoIcons.envelope_open_fill] on Cupertino.
  static IconData get mailOpenFill => switch (designLanguage) {
    .material => Icons.drafts,
    .cupertino => CupertinoIcons.envelope_open_fill,
  };

  /// [Icons.mark_email_unread_outlined] on Material, [CupertinoIcons.envelope_badge] on Cupertino. Mirrored
  /// in right-to-left on Cupertino.
  static IconData get mailUnread => switch (designLanguage) {
    .material => Icons.mark_email_unread_outlined,
    .cupertino => const IconData(
      0xf649,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.mark_email_unread] on Material, [CupertinoIcons.envelope_badge_fill] on Cupertino. Mirrored
  /// in right-to-left on Cupertino.
  static IconData get mailUnreadFill => switch (designLanguage) {
    .material => Icons.mark_email_unread,
    .cupertino => const IconData(
      0xf64a,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.map_outlined] on Material, [CupertinoIcons.map] on Cupertino.
  static IconData get map => switch (designLanguage) {
    .material => Icons.map_outlined,
    .cupertino => CupertinoIcons.map,
  };

  /// [Icons.map] on Material, [CupertinoIcons.map_fill] on Cupertino.
  static IconData get mapFill => switch (designLanguage) {
    .material => Icons.map,
    .cupertino => CupertinoIcons.map_fill,
  };

  /// [Icons.menu_outlined] on Material, [CupertinoIcons.bars] on Cupertino.
  static IconData get menu => switch (designLanguage) {
    .material => Icons.menu_outlined,
    .cupertino => CupertinoIcons.bars,
  };

  /// [Icons.merge_outlined] on Material, [CupertinoIcons.arrow_merge] on Cupertino.
  static IconData get merge => switch (designLanguage) {
    .material => Icons.merge_outlined,
    .cupertino => CupertinoIcons.arrow_merge,
  };

  /// [Icons.mic_none_outlined] on Material, [CupertinoIcons.mic] on Cupertino.
  static IconData get mic => switch (designLanguage) {
    .material => Icons.mic_none_outlined,
    .cupertino => CupertinoIcons.mic,
  };

  /// [Icons.mic] on Material, [CupertinoIcons.mic_fill] on Cupertino.
  static IconData get micFill => switch (designLanguage) {
    .material => Icons.mic,
    .cupertino => CupertinoIcons.mic_fill,
  };

  /// [Icons.mic_off_outlined] on Material, [CupertinoIcons.mic_slash] on Cupertino.
  ///
  /// Material draws no outline microphone, so both its getters are solid.
  static IconData get micOff => switch (designLanguage) {
    .material => Icons.mic_off_outlined,
    .cupertino => CupertinoIcons.mic_slash,
  };

  /// [Icons.mic_off] on Material, [CupertinoIcons.mic_slash_fill] on Cupertino.
  static IconData get micOffFill => switch (designLanguage) {
    .material => Icons.mic_off,
    .cupertino => CupertinoIcons.mic_slash_fill,
  };

  /// [Icons.dark_mode_outlined] on Material, [CupertinoIcons.moon] on Cupertino.
  static IconData get moon => switch (designLanguage) {
    .material => Icons.dark_mode_outlined,
    .cupertino => CupertinoIcons.moon,
  };

  /// [Icons.dark_mode] on Material, [CupertinoIcons.moon_fill] on Cupertino.
  static IconData get moonFill => switch (designLanguage) {
    .material => Icons.dark_mode,
    .cupertino => CupertinoIcons.moon_fill,
  };

  /// [Icons.move_to_inbox_outlined] on Material, [CupertinoIcons.tray_arrow_down] on Cupertino.
  static IconData get moveToInbox => switch (designLanguage) {
    .material => Icons.move_to_inbox_outlined,
    .cupertino => CupertinoIcons.tray_arrow_down,
  };

  /// [Icons.move_to_inbox] on Material, [CupertinoIcons.tray_arrow_down_fill] on Cupertino.
  static IconData get moveToInboxFill => switch (designLanguage) {
    .material => Icons.move_to_inbox,
    .cupertino => CupertinoIcons.tray_arrow_down_fill,
  };

  /// [Icons.music_note_outlined] on Material, [CupertinoIcons.music_note] on Cupertino.
  static IconData get music => switch (designLanguage) {
    .material => Icons.music_note_outlined,
    .cupertino => CupertinoIcons.music_note,
  };

  /// [Icons.volume_off_outlined] on Material, [CupertinoIcons.speaker_slash] on Cupertino. Mirrored
  /// in right-to-left on both looks.
  ///
  /// Material draws no outline speaker, so both its getters are solid.
  static IconData get mute => switch (designLanguage) {
    .material => const IconData(0xf4a7, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf7ee,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.volume_off] on Material, [CupertinoIcons.speaker_slash_fill] on Cupertino. Mirrored in right-to-left
  /// on both looks.
  static IconData get muteFill => switch (designLanguage) {
    .material => const IconData(0xe6c4, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf3b9,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.create_new_folder_outlined] on Material, [CupertinoIcons.folder_badge_plus] on Cupertino.
  static IconData get newFolder => switch (designLanguage) {
    .material => Icons.create_new_folder_outlined,
    .cupertino => CupertinoIcons.folder_badge_plus,
  };

  /// [Icons.create_new_folder] on Material, [CupertinoIcons.folder_fill_badge_plus] on Cupertino.
  static IconData get newFolderFill => switch (designLanguage) {
    .material => Icons.create_new_folder,
    .cupertino => CupertinoIcons.folder_fill_badge_plus,
  };

  /// [Icons.notifications_outlined] on Material, [CupertinoIcons.bell] on Cupertino.
  static IconData get notifications => switch (designLanguage) {
    .material => Icons.notifications_outlined,
    .cupertino => CupertinoIcons.bell,
  };

  /// [Icons.notifications] on Material, [CupertinoIcons.bell_fill] on Cupertino.
  static IconData get notificationsFill => switch (designLanguage) {
    .material => Icons.notifications,
    .cupertino => CupertinoIcons.bell_fill,
  };

  /// [Icons.notifications_off_outlined] on Material, [CupertinoIcons.bell_slash] on Cupertino.
  static IconData get notificationsOff => switch (designLanguage) {
    .material => Icons.notifications_off_outlined,
    .cupertino => CupertinoIcons.bell_slash,
  };

  /// [Icons.notifications_off] on Material, [CupertinoIcons.bell_slash_fill] on Cupertino.
  static IconData get notificationsOffFill => switch (designLanguage) {
    .material => Icons.notifications_off,
    .cupertino => CupertinoIcons.bell_slash_fill,
  };

  /// [Icons.format_list_numbered_outlined] on Material, [CupertinoIcons.list_number] on Cupertino.
  static IconData get numberedList => switch (designLanguage) {
    .material => Icons.format_list_numbered_outlined,
    .cupertino => CupertinoIcons.list_number,
  };

  /// [Icons.open_in_new_outlined] on Material, [CupertinoIcons.arrow_up_right_square] on Cupertino.
  /// Mirrored in right-to-left on both looks.
  static IconData get openInNew => switch (designLanguage) {
    .material => Icons.open_in_new_outlined,
    .cupertino => const IconData(
      0xf539,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.keyboard_option_key_outlined] on Material, [CupertinoIcons.option] on Cupertino.
  static IconData get option => switch (designLanguage) {
    .material => Icons.keyboard_option_key_outlined,
    .cupertino => CupertinoIcons.option,
  };

  /// [Icons.outbox_outlined] on Material, [CupertinoIcons.tray_arrow_up] on Cupertino.
  static IconData get outbox => switch (designLanguage) {
    .material => Icons.outbox_outlined,
    .cupertino => CupertinoIcons.tray_arrow_up,
  };

  /// [Icons.outbox] on Material, [CupertinoIcons.tray_arrow_up_fill] on Cupertino.
  static IconData get outboxFill => switch (designLanguage) {
    .material => Icons.outbox,
    .cupertino => CupertinoIcons.tray_arrow_up_fill,
  };

  /// [Icons.format_indent_decrease_outlined] on Material, [CupertinoIcons.decrease_indent] on Cupertino.
  /// Mirrored in right-to-left on Material.
  static IconData get outdent => switch (designLanguage) {
    .material => Icons.format_indent_decrease_outlined,
    .cupertino => CupertinoIcons.decrease_indent,
  };

  /// [Icons.panorama_horizontal_outlined] on Material, [CupertinoIcons.pano] on Cupertino.
  static IconData get panorama => switch (designLanguage) {
    .material => Icons.panorama_horizontal_outlined,
    .cupertino => CupertinoIcons.pano,
  };

  /// [Icons.pause_outlined] on Material, [CupertinoIcons.pause] on Cupertino.
  ///
  /// Material draws no outline pause, so both its getters are solid.
  static IconData get pause => switch (designLanguage) {
    .material => Icons.pause_outlined,
    .cupertino => CupertinoIcons.pause,
  };

  /// [Icons.pause] on Material, [CupertinoIcons.pause_fill] on Cupertino.
  static IconData get pauseFill => switch (designLanguage) {
    .material => Icons.pause,
    .cupertino => CupertinoIcons.pause_fill,
  };

  /// [Icons.people_outlined] on Material, [CupertinoIcons.person_2] on Cupertino.
  static IconData get people => switch (designLanguage) {
    .material => Icons.people_outlined,
    .cupertino => CupertinoIcons.person_2,
  };

  /// [Icons.people] on Material, [CupertinoIcons.person_2_fill] on Cupertino.
  static IconData get peopleFill => switch (designLanguage) {
    .material => Icons.people,
    .cupertino => CupertinoIcons.person_2_fill,
  };

  /// [Icons.percent_outlined] on Material, [CupertinoIcons.percent] on Cupertino.
  static IconData get percent => switch (designLanguage) {
    .material => Icons.percent_outlined,
    .cupertino => CupertinoIcons.percent,
  };

  /// [Icons.person_outlined] on Material, [CupertinoIcons.person] on Cupertino.
  static IconData get person => switch (designLanguage) {
    .material => Icons.person_outlined,
    .cupertino => CupertinoIcons.person,
  };

  /// [Icons.person] on Material, [CupertinoIcons.person_fill] on Cupertino.
  static IconData get personFill => switch (designLanguage) {
    .material => Icons.person,
    .cupertino => CupertinoIcons.person_fill,
  };

  /// [Icons.pets_outlined] on Material, [CupertinoIcons.paw] on Cupertino.
  static IconData get pets => switch (designLanguage) {
    .material => Icons.pets_outlined,
    .cupertino => CupertinoIcons.paw,
  };

  /// [Icons.phone_outlined] on Material, [CupertinoIcons.phone] on Cupertino.
  static IconData get phone => switch (designLanguage) {
    .material => Icons.phone_outlined,
    .cupertino => CupertinoIcons.phone,
  };

  /// [Icons.phone] on Material, [CupertinoIcons.phone_fill] on Cupertino.
  static IconData get phoneFill => switch (designLanguage) {
    .material => Icons.phone,
    .cupertino => CupertinoIcons.phone_fill,
  };

  /// [Icons.image_outlined] on Material, [CupertinoIcons.photo] on Cupertino.
  static IconData get photo => switch (designLanguage) {
    .material => Icons.image_outlined,
    .cupertino => CupertinoIcons.photo,
  };

  /// [Icons.image] on Material, [CupertinoIcons.photo_fill] on Cupertino.
  static IconData get photoFill => switch (designLanguage) {
    .material => Icons.image,
    .cupertino => CupertinoIcons.photo_fill,
  };

  /// [Icons.photo_library_outlined] on Material, [CupertinoIcons.photo_on_rectangle] on Cupertino.
  static IconData get photoLibrary => switch (designLanguage) {
    .material => Icons.photo_library_outlined,
    .cupertino => CupertinoIcons.photo_on_rectangle,
  };

  /// [Icons.photo_library] on Material, [CupertinoIcons.photo_fill_on_rectangle_fill] on Cupertino.
  static IconData get photoLibraryFill => switch (designLanguage) {
    .material => Icons.photo_library,
    .cupertino => CupertinoIcons.photo_fill_on_rectangle_fill,
  };

  /// [Icons.piano_outlined] on Material, [CupertinoIcons.piano] on Cupertino.
  static IconData get piano => switch (designLanguage) {
    .material => Icons.piano_outlined,
    .cupertino => CupertinoIcons.piano,
  };

  /// [Icons.pie_chart_outline] on Material, [CupertinoIcons.chart_pie] on Cupertino.
  static IconData get pieChart => switch (designLanguage) {
    .material => Icons.pie_chart_outline,
    .cupertino => CupertinoIcons.chart_pie,
  };

  /// [Icons.pie_chart] on Material, [CupertinoIcons.chart_pie_fill] on Cupertino.
  static IconData get pieChartFill => switch (designLanguage) {
    .material => Icons.pie_chart,
    .cupertino => CupertinoIcons.chart_pie_fill,
  };

  /// [Icons.location_on_outlined] on Material, [CupertinoIcons.placemark] on Cupertino.
  static IconData get place => switch (designLanguage) {
    .material => Icons.location_on_outlined,
    .cupertino => CupertinoIcons.placemark,
  };

  /// [Icons.location_on] on Material, [CupertinoIcons.placemark_fill] on Cupertino.
  static IconData get placeFill => switch (designLanguage) {
    .material => Icons.location_on,
    .cupertino => CupertinoIcons.placemark_fill,
  };

  /// [Icons.play_arrow_outlined] on Material, [CupertinoIcons.play] on Cupertino.
  static IconData get play => switch (designLanguage) {
    .material => Icons.play_arrow_outlined,
    .cupertino => CupertinoIcons.play,
  };

  /// [Icons.play_arrow] on Material, [CupertinoIcons.play_fill] on Cupertino.
  static IconData get playFill => switch (designLanguage) {
    .material => Icons.play_arrow,
    .cupertino => CupertinoIcons.play_fill,
  };

  /// [Icons.queue_music_outlined] on Material, [CupertinoIcons.music_note_list] on Cupertino. Mirrored
  /// in right-to-left on Material.
  static IconData get playlist => switch (designLanguage) {
    .material => Icons.queue_music_outlined,
    .cupertino => CupertinoIcons.music_note_list,
  };

  /// [Icons.currency_pound_outlined] on Material, [CupertinoIcons.money_pound] on Cupertino.
  static IconData get pound => switch (designLanguage) {
    .material => Icons.currency_pound_outlined,
    .cupertino => CupertinoIcons.money_pound,
  };

  /// [Icons.power_settings_new_outlined] on Material, [CupertinoIcons.power] on Cupertino.
  static IconData get powerButton => switch (designLanguage) {
    .material => Icons.power_settings_new_outlined,
    .cupertino => CupertinoIcons.power,
  };

  /// [Icons.sell_outlined] on Material, [CupertinoIcons.tag] on Cupertino.
  static IconData get priceTag => switch (designLanguage) {
    .material => Icons.sell_outlined,
    .cupertino => CupertinoIcons.tag,
  };

  /// [Icons.sell] on Material, [CupertinoIcons.tag_fill] on Cupertino.
  static IconData get priceTagFill => switch (designLanguage) {
    .material => Icons.sell,
    .cupertino => CupertinoIcons.tag_fill,
  };

  /// [Icons.push_pin_outlined] on Material, [CupertinoIcons.pin] on Cupertino.
  static IconData get pushPin => switch (designLanguage) {
    .material => Icons.push_pin_outlined,
    .cupertino => CupertinoIcons.pin,
  };

  /// [Icons.push_pin] on Material, [CupertinoIcons.pin_fill] on Cupertino.
  static IconData get pushPinFill => switch (designLanguage) {
    .material => Icons.push_pin,
    .cupertino => CupertinoIcons.pin_fill,
  };

  /// [Icons.qr_code_outlined] on Material, [CupertinoIcons.qrcode] on Cupertino.
  static IconData get qrCode => switch (designLanguage) {
    .material => Icons.qr_code_outlined,
    .cupertino => CupertinoIcons.qrcode,
  };

  /// [Icons.qr_code_scanner_outlined] on Material, [CupertinoIcons.qrcode_viewfinder] on Cupertino.
  static IconData get qrCodeScanner => switch (designLanguage) {
    .material => Icons.qr_code_scanner_outlined,
    .cupertino => CupertinoIcons.qrcode_viewfinder,
  };

  /// [Icons.front_hand_outlined] on Material, [CupertinoIcons.hand_raised] on Cupertino.
  static IconData get raiseHand => switch (designLanguage) {
    .material => Icons.front_hand_outlined,
    .cupertino => CupertinoIcons.hand_raised,
  };

  /// [Icons.front_hand] on Material, [CupertinoIcons.hand_raised_fill] on Cupertino.
  static IconData get raiseHandFill => switch (designLanguage) {
    .material => Icons.front_hand,
    .cupertino => CupertinoIcons.hand_raised_fill,
  };

  /// [Icons.recycling_outlined] on Material, [CupertinoIcons.arrow_3_trianglepath] on Cupertino.
  ///
  /// Material draws no outline recycling symbol.
  static IconData get recycle => switch (designLanguage) {
    .material => Icons.recycling_outlined,
    .cupertino => CupertinoIcons.arrow_3_trianglepath,
  };

  /// [Icons.refresh_outlined] on Material, [CupertinoIcons.arrow_clockwise] on Cupertino.
  static IconData get refresh => switch (designLanguage) {
    .material => Icons.refresh_outlined,
    .cupertino => CupertinoIcons.arrow_clockwise,
  };

  /// [Icons.remove_shopping_cart_outlined] on Material, [CupertinoIcons.cart_badge_minus] on Cupertino.
  /// Mirrored in right-to-left on Cupertino.
  static IconData get removeFromCart => switch (designLanguage) {
    .material => Icons.remove_shopping_cart_outlined,
    .cupertino => const IconData(
      0xf5c0,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.remove_shopping_cart] on Material, [CupertinoIcons.cart_fill_badge_minus] on Cupertino.
  /// Mirrored in right-to-left on Cupertino.
  static IconData get removeFromCartFill => switch (designLanguage) {
    .material => Icons.remove_shopping_cart,
    .cupertino => const IconData(
      0xf5c3,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.person_remove_outlined] on Material, [CupertinoIcons.person_badge_minus] on Cupertino.
  static IconData get removePerson => switch (designLanguage) {
    .material => Icons.person_remove_outlined,
    .cupertino => CupertinoIcons.person_badge_minus,
  };

  /// [Icons.person_remove] on Material, [CupertinoIcons.person_badge_minus_fill] on Cupertino.
  static IconData get removePersonFill => switch (designLanguage) {
    .material => Icons.person_remove,
    .cupertino => CupertinoIcons.person_badge_minus_fill,
  };

  /// [Icons.repeat_outlined] on Material, [CupertinoIcons.repeat] on Cupertino.
  static IconData get repeat => switch (designLanguage) {
    .material => Icons.repeat_outlined,
    .cupertino => CupertinoIcons.repeat,
  };

  /// [Icons.repeat_one_outlined] on Material, [CupertinoIcons.repeat_1] on Cupertino.
  static IconData get repeatOne => switch (designLanguage) {
    .material => Icons.repeat_one_outlined,
    .cupertino => CupertinoIcons.repeat_1,
  };

  /// [Icons.replay_outlined] on Material, [CupertinoIcons.gobackward] on Cupertino.
  static IconData get replay => switch (designLanguage) {
    .material => Icons.replay_outlined,
    .cupertino => CupertinoIcons.gobackward,
  };

  /// [Icons.reply_outlined] on Material, [CupertinoIcons.arrowshape_turn_up_left] on Cupertino. Mirrored
  /// in right-to-left on both looks.
  ///
  /// Material draws no outline reply arrow, so both its getters are solid.
  static IconData get reply => switch (designLanguage) {
    .material => Icons.reply_outlined,
    .cupertino => const IconData(
      0xf4c6,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.reply] on Material, [CupertinoIcons.arrowshape_turn_up_left_fill] on Cupertino. Mirrored
  /// in right-to-left on both looks.
  static IconData get replyFill => switch (designLanguage) {
    .material => Icons.reply,
    .cupertino => const IconData(
      0xf555,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.reply_all_outlined] on Material, [CupertinoIcons.arrowshape_turn_up_left_2] on Cupertino.
  /// Mirrored in right-to-left on both looks.
  ///
  /// Material draws no outline reply arrow, so both its getters are solid.
  static IconData get replyAll => switch (designLanguage) {
    .material => Icons.reply_all_outlined,
    .cupertino => const IconData(
      0xf21d,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.reply_all] on Material, [CupertinoIcons.arrowshape_turn_up_left_2_fill] on Cupertino. Mirrored
  /// in right-to-left on both looks.
  static IconData get replyAllFill => switch (designLanguage) {
    .material => Icons.reply_all,
    .cupertino => const IconData(
      0xf21e,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.report_outlined] on Material, [CupertinoIcons.exclamationmark_octagon] on Cupertino.
  static IconData get report => switch (designLanguage) {
    .material => Icons.report_outlined,
    .cupertino => CupertinoIcons.exclamationmark_octagon,
  };

  /// [Icons.report] on Material, [CupertinoIcons.exclamationmark_octagon_fill] on Cupertino.
  static IconData get reportFill => switch (designLanguage) {
    .material => Icons.report,
    .cupertino => CupertinoIcons.exclamationmark_octagon_fill,
  };

  /// [Icons.restart_alt_outlined] on Material, [CupertinoIcons.arrow_counterclockwise] on Cupertino.
  static IconData get restart => switch (designLanguage) {
    .material => Icons.restart_alt_outlined,
    .cupertino => CupertinoIcons.arrow_counterclockwise,
  };

  /// [Icons.restore_from_trash_outlined] on Material, [CupertinoIcons.arrow_up_bin] on Cupertino.
  static IconData get restoreFromTrash => switch (designLanguage) {
    .material => Icons.restore_from_trash_outlined,
    .cupertino => CupertinoIcons.arrow_up_bin,
  };

  /// [Icons.restore_from_trash] on Material, [CupertinoIcons.arrow_up_bin_fill] on Cupertino.
  static IconData get restoreFromTrashFill => switch (designLanguage) {
    .material => Icons.restore_from_trash,
    .cupertino => CupertinoIcons.arrow_up_bin_fill,
  };

  /// [Icons.keyboard_return_outlined] on Material, [CupertinoIcons.return_icon] on Cupertino. Mirrored
  /// in right-to-left on Material.
  static IconData get returnKey => switch (designLanguage) {
    .material => const IconData(0xf145, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => CupertinoIcons.return_icon,
  };

  /// [Icons.fast_rewind_outlined] on Material, [CupertinoIcons.backward] on Cupertino.
  static IconData get rewind => switch (designLanguage) {
    .material => Icons.fast_rewind_outlined,
    .cupertino => CupertinoIcons.backward,
  };

  /// [Icons.fast_rewind] on Material, [CupertinoIcons.backward_fill] on Cupertino.
  static IconData get rewindFill => switch (designLanguage) {
    .material => Icons.fast_rewind,
    .cupertino => CupertinoIcons.backward_fill,
  };

  /// [Icons.rocket_launch_outlined] on Material, [CupertinoIcons.rocket] on Cupertino.
  static IconData get rocket => switch (designLanguage) {
    .material => Icons.rocket_launch_outlined,
    .cupertino => CupertinoIcons.rocket,
  };

  /// [Icons.rocket_launch] on Material, [CupertinoIcons.rocket_fill] on Cupertino.
  static IconData get rocketFill => switch (designLanguage) {
    .material => Icons.rocket_launch,
    .cupertino => CupertinoIcons.rocket_fill,
  };

  /// [Icons.currency_ruble_outlined] on Material, [CupertinoIcons.money_rubl] on Cupertino.
  static IconData get ruble => switch (designLanguage) {
    .material => Icons.currency_ruble_outlined,
    .cupertino => CupertinoIcons.money_rubl,
  };

  /// [Icons.document_scanner_outlined] on Material, [CupertinoIcons.doc_text_viewfinder] on Cupertino.
  static IconData get scanDocument => switch (designLanguage) {
    .material => Icons.document_scanner_outlined,
    .cupertino => CupertinoIcons.doc_text_viewfinder,
  };

  /// [Icons.send_outlined] on Material, [CupertinoIcons.paperplane] on Cupertino. Mirrored in right-to-left
  /// on Material.
  static IconData get send => switch (designLanguage) {
    .material => Icons.send_outlined,
    .cupertino => CupertinoIcons.paperplane,
  };

  /// [Icons.send] on Material, [CupertinoIcons.paperplane_fill] on Cupertino. Mirrored in right-to-left
  /// on Material.
  static IconData get sendFill => switch (designLanguage) {
    .material => Icons.send,
    .cupertino => CupertinoIcons.paperplane_fill,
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

  /// [Icons.folder_shared_outlined] on Material, [CupertinoIcons.folder_badge_person_crop] on Cupertino.
  static IconData get sharedFolder => switch (designLanguage) {
    .material => Icons.folder_shared_outlined,
    .cupertino => CupertinoIcons.folder_badge_person_crop,
  };

  /// [Icons.folder_shared] on Material, [CupertinoIcons.folder_fill_badge_person_crop] on Cupertino.
  static IconData get sharedFolderFill => switch (designLanguage) {
    .material => Icons.folder_shared,
    .cupertino => CupertinoIcons.folder_fill_badge_person_crop,
  };

  /// [Icons.shield_outlined] on Material, [CupertinoIcons.shield] on Cupertino.
  static IconData get shield => switch (designLanguage) {
    .material => Icons.shield_outlined,
    .cupertino => CupertinoIcons.shield,
  };

  /// [Icons.shield] on Material, [CupertinoIcons.shield_fill] on Cupertino.
  static IconData get shieldFill => switch (designLanguage) {
    .material => Icons.shield,
    .cupertino => CupertinoIcons.shield_fill,
  };

  /// [Icons.shopping_bag_outlined] on Material, [CupertinoIcons.bag] on Cupertino.
  static IconData get shoppingBag => switch (designLanguage) {
    .material => Icons.shopping_bag_outlined,
    .cupertino => CupertinoIcons.bag,
  };

  /// [Icons.shopping_bag] on Material, [CupertinoIcons.bag_fill] on Cupertino.
  static IconData get shoppingBagFill => switch (designLanguage) {
    .material => Icons.shopping_bag,
    .cupertino => CupertinoIcons.bag_fill,
  };

  /// [Icons.visibility_outlined] on Material, [CupertinoIcons.eye] on Cupertino.
  static IconData get show => switch (designLanguage) {
    .material => Icons.visibility_outlined,
    .cupertino => CupertinoIcons.eye,
  };

  /// [Icons.visibility] on Material, [CupertinoIcons.eye_fill] on Cupertino.
  static IconData get showFill => switch (designLanguage) {
    .material => Icons.visibility,
    .cupertino => CupertinoIcons.eye_fill,
  };

  /// [Icons.shuffle_outlined] on Material, [CupertinoIcons.shuffle] on Cupertino. Mirrored in right-to-left
  /// on Cupertino.
  static IconData get shuffle => switch (designLanguage) {
    .material => Icons.shuffle_outlined,
    .cupertino => const IconData(
      0xf4a9,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.login_outlined] on Material, [CupertinoIcons.square_arrow_right] on Cupertino. Mirrored
  /// in right-to-left on both looks.
  static IconData get signIn => switch (designLanguage) {
    .material => const IconData(0xf198, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf90e,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.replay_10_outlined] on Material, [CupertinoIcons.gobackward_10] on Cupertino.
  static IconData get skipBackward10 => switch (designLanguage) {
    .material => Icons.replay_10_outlined,
    .cupertino => CupertinoIcons.gobackward_10,
  };

  /// [Icons.replay_30_outlined] on Material, [CupertinoIcons.gobackward_30] on Cupertino.
  static IconData get skipBackward30 => switch (designLanguage) {
    .material => Icons.replay_30_outlined,
    .cupertino => CupertinoIcons.gobackward_30,
  };

  /// [Icons.forward_10_outlined] on Material, [CupertinoIcons.goforward_10] on Cupertino.
  static IconData get skipForward10 => switch (designLanguage) {
    .material => Icons.forward_10_outlined,
    .cupertino => CupertinoIcons.goforward_10,
  };

  /// [Icons.forward_30_outlined] on Material, [CupertinoIcons.goforward_30] on Cupertino.
  static IconData get skipForward30 => switch (designLanguage) {
    .material => Icons.forward_30_outlined,
    .cupertino => CupertinoIcons.goforward_30,
  };

  /// [Icons.skip_next_outlined] on Material, [CupertinoIcons.forward_end] on Cupertino.
  static IconData get skipNext => switch (designLanguage) {
    .material => Icons.skip_next_outlined,
    .cupertino => CupertinoIcons.forward_end,
  };

  /// [Icons.skip_next] on Material, [CupertinoIcons.forward_end_fill] on Cupertino.
  static IconData get skipNextFill => switch (designLanguage) {
    .material => Icons.skip_next,
    .cupertino => CupertinoIcons.forward_end_fill,
  };

  /// [Icons.skip_previous_outlined] on Material, [CupertinoIcons.backward_end] on Cupertino.
  static IconData get skipPrevious => switch (designLanguage) {
    .material => Icons.skip_previous_outlined,
    .cupertino => CupertinoIcons.backward_end,
  };

  /// [Icons.skip_previous] on Material, [CupertinoIcons.backward_end_fill] on Cupertino.
  static IconData get skipPreviousFill => switch (designLanguage) {
    .material => Icons.skip_previous,
    .cupertino => CupertinoIcons.backward_end_fill,
  };

  /// [Icons.smartphone_outlined] on Material, [CupertinoIcons.device_phone_portrait] on Cupertino.
  static IconData get smartphone => switch (designLanguage) {
    .material => Icons.smartphone_outlined,
    .cupertino => CupertinoIcons.device_phone_portrait,
  };

  /// [Icons.sentiment_satisfied_outlined] on Material, [CupertinoIcons.smiley] on Cupertino.
  static IconData get smiley => switch (designLanguage) {
    .material => Icons.sentiment_satisfied_outlined,
    .cupertino => CupertinoIcons.smiley,
  };

  /// [Icons.cloudy_snowing] on Material, [CupertinoIcons.cloud_snow] on Cupertino.
  ///
  /// Material draws no outline snow cloud.
  static IconData get snow => switch (designLanguage) {
    .material => Icons.cloudy_snowing,
    .cupertino => CupertinoIcons.cloud_snow,
  };

  /// [Icons.speaker_outlined] on Material, [CupertinoIcons.hifispeaker] on Cupertino.
  static IconData get speaker => switch (designLanguage) {
    .material => Icons.speaker_outlined,
    .cupertino => CupertinoIcons.hifispeaker,
  };

  /// [Icons.speaker] on Material, [CupertinoIcons.hifispeaker_fill] on Cupertino.
  static IconData get speakerFill => switch (designLanguage) {
    .material => Icons.speaker,
    .cupertino => CupertinoIcons.hifispeaker_fill,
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

  /// [Icons.star_half_outlined] on Material, [CupertinoIcons.star_lefthalf_fill] on Cupertino. Mirrored
  /// in right-to-left on both looks.
  static IconData get starHalf => switch (designLanguage) {
    .material => Icons.star_half_outlined,
    .cupertino => const IconData(
      0xf823,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.stop_outlined] on Material, [CupertinoIcons.stop] on Cupertino.
  static IconData get stop => switch (designLanguage) {
    .material => Icons.stop_outlined,
    .cupertino => CupertinoIcons.stop,
  };

  /// [Icons.stop] on Material, [CupertinoIcons.stop_fill] on Cupertino.
  static IconData get stopFill => switch (designLanguage) {
    .material => Icons.stop,
    .cupertino => CupertinoIcons.stop_fill,
  };

  /// [Icons.timer_outlined] on Material, [CupertinoIcons.stopwatch] on Cupertino.
  static IconData get stopwatch => switch (designLanguage) {
    .material => Icons.timer_outlined,
    .cupertino => CupertinoIcons.stopwatch,
  };

  /// [Icons.timer] on Material, [CupertinoIcons.stopwatch_fill] on Cupertino.
  static IconData get stopwatchFill => switch (designLanguage) {
    .material => Icons.timer,
    .cupertino => CupertinoIcons.stopwatch_fill,
  };

  /// [Icons.strikethrough_s_outlined] on Material, [CupertinoIcons.strikethrough] on Cupertino.
  static IconData get strikethrough => switch (designLanguage) {
    .material => Icons.strikethrough_s_outlined,
    .cupertino => CupertinoIcons.strikethrough,
  };

  /// [Icons.functions_outlined] on Material, [CupertinoIcons.sum] on Cupertino. Mirrored in right-to-left
  /// on Material.
  static IconData get sum => switch (designLanguage) {
    .material => Icons.functions_outlined,
    .cupertino => CupertinoIcons.sum,
  };

  /// [Icons.light_mode_outlined] on Material, [CupertinoIcons.sun_max] on Cupertino.
  static IconData get sun => switch (designLanguage) {
    .material => Icons.light_mode_outlined,
    .cupertino => CupertinoIcons.sun_max,
  };

  /// [Icons.light_mode] on Material, [CupertinoIcons.sun_max_fill] on Cupertino.
  static IconData get sunFill => switch (designLanguage) {
    .material => Icons.light_mode,
    .cupertino => CupertinoIcons.sun_max_fill,
  };

  /// [Icons.wb_twilight_outlined] on Material, [CupertinoIcons.sunset] on Cupertino.
  ///
  /// Material draws no outline sunset, so both its getters are solid.
  static IconData get sunset => switch (designLanguage) {
    .material => Icons.wb_twilight_outlined,
    .cupertino => CupertinoIcons.sunset,
  };

  /// [Icons.wb_twilight] on Material, [CupertinoIcons.sunset_fill] on Cupertino.
  static IconData get sunsetFill => switch (designLanguage) {
    .material => Icons.wb_twilight,
    .cupertino => CupertinoIcons.sunset_fill,
  };

  /// [Icons.cameraswitch_outlined] on Material, [CupertinoIcons.camera_rotate] on Cupertino.
  static IconData get switchCamera => switch (designLanguage) {
    .material => Icons.cameraswitch_outlined,
    .cupertino => CupertinoIcons.camera_rotate,
  };

  /// [Icons.cameraswitch] on Material, [CupertinoIcons.camera_rotate_fill] on Cupertino.
  static IconData get switchCameraFill => switch (designLanguage) {
    .material => Icons.cameraswitch,
    .cupertino => CupertinoIcons.camera_rotate_fill,
  };

  /// [Icons.sync_outlined] on Material, [CupertinoIcons.arrow_2_circlepath] on Cupertino.
  static IconData get sync => switch (designLanguage) {
    .material => Icons.sync_outlined,
    .cupertino => CupertinoIcons.arrow_2_circlepath,
  };

  /// [Icons.table_chart_outlined] on Material, [CupertinoIcons.table] on Cupertino.
  static IconData get table => switch (designLanguage) {
    .material => Icons.table_chart_outlined,
    .cupertino => CupertinoIcons.table,
  };

  /// [Icons.table_chart] on Material, [CupertinoIcons.table_fill] on Cupertino.
  static IconData get tableFill => switch (designLanguage) {
    .material => Icons.table_chart,
    .cupertino => CupertinoIcons.table_fill,
  };

  /// [Icons.task_outlined] on Material, [CupertinoIcons.doc_checkmark] on Cupertino.
  static IconData get task => switch (designLanguage) {
    .material => Icons.task_outlined,
    .cupertino => CupertinoIcons.doc_checkmark,
  };

  /// [Icons.task] on Material, [CupertinoIcons.doc_checkmark_fill] on Cupertino.
  static IconData get taskFill => switch (designLanguage) {
    .material => Icons.task,
    .cupertino => CupertinoIcons.doc_checkmark_fill,
  };

  /// [Icons.description_outlined] on Material, [CupertinoIcons.doc_text] on Cupertino.
  static IconData get textDocument => switch (designLanguage) {
    .material => Icons.description_outlined,
    .cupertino => CupertinoIcons.doc_text,
  };

  /// [Icons.description] on Material, [CupertinoIcons.doc_text_fill] on Cupertino.
  static IconData get textDocumentFill => switch (designLanguage) {
    .material => Icons.description,
    .cupertino => CupertinoIcons.doc_text_fill,
  };

  /// [Icons.text_fields_outlined] on Material, [CupertinoIcons.textformat] on Cupertino.
  static IconData get textFormat => switch (designLanguage) {
    .material => Icons.text_fields_outlined,
    .cupertino => CupertinoIcons.textformat,
  };

  /// [Icons.thermostat_outlined] on Material, [CupertinoIcons.thermometer] on Cupertino. Mirrored in
  /// right-to-left on Material.
  static IconData get thermometer => switch (designLanguage) {
    .material => const IconData(0xf43a, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => CupertinoIcons.thermometer,
  };

  /// [Icons.thunderstorm_outlined] on Material, [CupertinoIcons.cloud_bolt] on Cupertino.
  static IconData get thunderstorm => switch (designLanguage) {
    .material => Icons.thunderstorm_outlined,
    .cupertino => CupertinoIcons.cloud_bolt,
  };

  /// [Icons.thunderstorm] on Material, [CupertinoIcons.cloud_bolt_fill] on Cupertino.
  static IconData get thunderstormFill => switch (designLanguage) {
    .material => Icons.thunderstorm,
    .cupertino => CupertinoIcons.cloud_bolt_fill,
  };

  /// [Icons.confirmation_number_outlined] on Material, [CupertinoIcons.ticket] on Cupertino.
  static IconData get ticket => switch (designLanguage) {
    .material => Icons.confirmation_number_outlined,
    .cupertino => CupertinoIcons.ticket,
  };

  /// [Icons.confirmation_number] on Material, [CupertinoIcons.ticket_fill] on Cupertino.
  static IconData get ticketFill => switch (designLanguage) {
    .material => Icons.confirmation_number,
    .cupertino => CupertinoIcons.ticket_fill,
  };

  /// [Icons.av_timer_outlined] on Material, [CupertinoIcons.timer] on Cupertino.
  static IconData get timer => switch (designLanguage) {
    .material => Icons.av_timer_outlined,
    .cupertino => CupertinoIcons.timer,
  };

  /// [Icons.train_outlined] on Material, [CupertinoIcons.train_style_one] on Cupertino.
  static IconData get train => switch (designLanguage) {
    .material => Icons.train_outlined,
    .cupertino => CupertinoIcons.train_style_one,
  };

  /// [Icons.tram_outlined] on Material, [CupertinoIcons.tram_fill] on Cupertino.
  ///
  /// Cupertino draws no outline tram.
  static IconData get tram => switch (designLanguage) {
    .material => Icons.tram_outlined,
    .cupertino => CupertinoIcons.tram_fill,
  };

  /// [Icons.storm_outlined] on Material, [CupertinoIcons.tropicalstorm] on Cupertino.
  static IconData get tropicalStorm => switch (designLanguage) {
    .material => Icons.storm_outlined,
    .cupertino => CupertinoIcons.tropicalstorm,
  };

  /// [Icons.tune_outlined] on Material, [CupertinoIcons.slider_horizontal_3] on Cupertino.
  static IconData get tune => switch (designLanguage) {
    .material => Icons.tune_outlined,
    .cupertino => CupertinoIcons.slider_horizontal_3,
  };

  /// [Icons.turn_left_outlined] on Material, [CupertinoIcons.arrow_turn_up_left] on Cupertino.
  static IconData get turnLeft => switch (designLanguage) {
    .material => Icons.turn_left_outlined,
    .cupertino => CupertinoIcons.arrow_turn_up_left,
  };

  /// [Icons.turn_right_outlined] on Material, [CupertinoIcons.arrow_turn_up_right] on Cupertino.
  static IconData get turnRight => switch (designLanguage) {
    .material => Icons.turn_right_outlined,
    .cupertino => CupertinoIcons.arrow_turn_up_right,
  };

  /// [Icons.tv_outlined] on Material, [CupertinoIcons.tv] on Cupertino.
  static IconData get tv => switch (designLanguage) {
    .material => Icons.tv_outlined,
    .cupertino => CupertinoIcons.tv,
  };

  /// [Icons.tv] on Material, [CupertinoIcons.tv_fill] on Cupertino.
  static IconData get tvFill => switch (designLanguage) {
    .material => Icons.tv,
    .cupertino => CupertinoIcons.tv_fill,
  };

  /// [Icons.upload_file_outlined] on Material, [CupertinoIcons.arrow_up_doc] on Cupertino.
  static IconData get uploadFile => switch (designLanguage) {
    .material => Icons.upload_file_outlined,
    .cupertino => CupertinoIcons.arrow_up_doc,
  };

  /// [Icons.upload_file] on Material, [CupertinoIcons.arrow_up_doc_fill] on Cupertino.
  static IconData get uploadFileFill => switch (designLanguage) {
    .material => Icons.upload_file,
    .cupertino => CupertinoIcons.arrow_up_doc_fill,
  };

  /// [Icons.verified_outlined] on Material, [CupertinoIcons.checkmark_seal] on Cupertino.
  static IconData get verified => switch (designLanguage) {
    .material => Icons.verified_outlined,
    .cupertino => CupertinoIcons.checkmark_seal,
  };

  /// [Icons.verified] on Material, [CupertinoIcons.checkmark_seal_fill] on Cupertino.
  static IconData get verifiedFill => switch (designLanguage) {
    .material => Icons.verified,
    .cupertino => CupertinoIcons.checkmark_seal_fill,
  };

  /// [Icons.videocam_outlined] on Material, [CupertinoIcons.video_camera] on Cupertino. Mirrored in
  /// right-to-left on Material.
  static IconData get video => switch (designLanguage) {
    .material => const IconData(0xf48c, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => CupertinoIcons.video_camera,
  };

  /// [Icons.videocam] on Material, [CupertinoIcons.video_camera_solid] on Cupertino. Mirrored in right-to-left
  /// on Material.
  static IconData get videoFill => switch (designLanguage) {
    .material => const IconData(0xe6a8, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => CupertinoIcons.video_camera_solid,
  };

  /// [Icons.voicemail_outlined] on Material, [CupertinoIcons.recordingtape] on Cupertino.
  static IconData get voicemail => switch (designLanguage) {
    .material => Icons.voicemail_outlined,
    .cupertino => CupertinoIcons.recordingtape,
  };

  /// [Icons.volume_mute_outlined] on Material, [CupertinoIcons.speaker] on Cupertino. Mirrored in right-to-left
  /// on both looks.
  ///
  /// Material draws no outline speaker, so both its getters are solid.
  static IconData get volume => switch (designLanguage) {
    .material => const IconData(0xf4a6, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf7e9,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.volume_mute] on Material, [CupertinoIcons.speaker_fill] on Cupertino. Mirrored in right-to-left
  /// on both looks.
  static IconData get volumeFill => switch (designLanguage) {
    .material => const IconData(0xe6c3, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf3b8,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.volume_down_outlined] on Material, [CupertinoIcons.speaker_1] on Cupertino. Mirrored in
  /// right-to-left on both looks.
  ///
  /// Material draws no outline speaker, so both its getters are solid.
  static IconData get volumeDown => switch (designLanguage) {
    .material => const IconData(0xf4a5, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf7ea,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.volume_down] on Material, [CupertinoIcons.speaker_1_fill] on Cupertino. Mirrored in right-to-left
  /// on both looks.
  static IconData get volumeDownFill => switch (designLanguage) {
    .material => const IconData(0xe6c2, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf3b7,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.volume_up_outlined] on Material, [CupertinoIcons.speaker_3] on Cupertino. Mirrored in right-to-left
  /// on both looks.
  ///
  /// Material draws no outline speaker, so both its getters are solid.
  static IconData get volumeUp => switch (designLanguage) {
    .material => const IconData(0xf4a8, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf7ed,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.volume_up] on Material, [CupertinoIcons.speaker_3_fill] on Cupertino. Mirrored in right-to-left
  /// on both looks.
  static IconData get volumeUpFill => switch (designLanguage) {
    .material => const IconData(0xe6c5, fontFamily: _materialIconFont, matchTextDirection: true),
    .cupertino => const IconData(
      0xf3ba,
      fontFamily: CupertinoIcons.iconFont,
      fontPackage: CupertinoIcons.iconFontPackage,
      matchTextDirection: true,
    ),
  };

  /// [Icons.warning_amber_outlined] on Material, [CupertinoIcons.exclamationmark_triangle] on Cupertino.
  static IconData get warning => switch (designLanguage) {
    .material => Icons.warning_amber_outlined,
    .cupertino => CupertinoIcons.exclamationmark_triangle,
  };

  /// [Icons.warning] on Material, [CupertinoIcons.exclamationmark_triangle_fill] on Cupertino.
  static IconData get warningFill => switch (designLanguage) {
    .material => Icons.warning,
    .cupertino => CupertinoIcons.exclamationmark_triangle_fill,
  };

  /// [Icons.water_drop_outlined] on Material, [CupertinoIcons.drop] on Cupertino.
  static IconData get waterDrop => switch (designLanguage) {
    .material => Icons.water_drop_outlined,
    .cupertino => CupertinoIcons.drop,
  };

  /// [Icons.water_drop] on Material, [CupertinoIcons.drop_fill] on Cupertino.
  static IconData get waterDropFill => switch (designLanguage) {
    .material => Icons.water_drop,
    .cupertino => CupertinoIcons.drop_fill,
  };

  /// [Icons.wifi_outlined] on Material, [CupertinoIcons.wifi] on Cupertino.
  static IconData get wifi => switch (designLanguage) {
    .material => Icons.wifi_outlined,
    .cupertino => CupertinoIcons.wifi,
  };

  /// [Icons.wifi_off_outlined] on Material, [CupertinoIcons.wifi_slash] on Cupertino.
  static IconData get wifiOff => switch (designLanguage) {
    .material => Icons.wifi_off_outlined,
    .cupertino => CupertinoIcons.wifi_slash,
  };

  /// [Icons.air_outlined] on Material, [CupertinoIcons.wind] on Cupertino.
  static IconData get wind => switch (designLanguage) {
    .material => Icons.air_outlined,
    .cupertino => CupertinoIcons.wind,
  };

  /// [Icons.build_outlined] on Material, [CupertinoIcons.wrench] on Cupertino.
  static IconData get wrench => switch (designLanguage) {
    .material => Icons.build_outlined,
    .cupertino => CupertinoIcons.wrench,
  };

  /// [Icons.build] on Material, [CupertinoIcons.wrench_fill] on Cupertino.
  static IconData get wrenchFill => switch (designLanguage) {
    .material => Icons.build,
    .cupertino => CupertinoIcons.wrench_fill,
  };

  /// [Icons.currency_yen_outlined] on Material, [CupertinoIcons.money_yen] on Cupertino.
  static IconData get yen => switch (designLanguage) {
    .material => Icons.currency_yen_outlined,
    .cupertino => CupertinoIcons.money_yen,
  };

  /// [Icons.zoom_in_outlined] on Material, [CupertinoIcons.zoom_in] on Cupertino.
  static IconData get zoomIn => switch (designLanguage) {
    .material => Icons.zoom_in_outlined,
    .cupertino => CupertinoIcons.zoom_in,
  };

  /// [Icons.zoom_out_outlined] on Material, [CupertinoIcons.zoom_out] on Cupertino.
  static IconData get zoomOut => switch (designLanguage) {
    .material => Icons.zoom_out_outlined,
    .cupertino => CupertinoIcons.zoom_out,
  };
}
