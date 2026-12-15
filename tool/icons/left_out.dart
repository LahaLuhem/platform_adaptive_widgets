/// Left out by `doc/icons/README.md`'s rules. The generator reads this file as text, it never runs.
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart' show IconData;

/// Icons with no counterpart on the other side, each with why.
const List<(IconData, String)> leftOut = [
  (CupertinoIcons.doc_on_doc_fill, 'Material has no filled copy'),
  (CupertinoIcons.doc_on_clipboard_fill, 'Material has no filled paste'),
  (CupertinoIcons.alarm_fill, 'Material has no filled alarm'),
  (CupertinoIcons.location_fill, 'Material has no filled location crosshair'),
  (CupertinoIcons.location_slash_fill, 'Material has no filled location crosshair'),
  (CupertinoIcons.arrow_up_circle_fill, 'Material has no filled up arrow in a circle'),
  (CupertinoIcons.arrow_down_circle_fill, 'Material has no filled down arrow in a circle'),
  (CupertinoIcons.arrowshape_turn_up_left_fill, 'Material has no filled reply'),
  (CupertinoIcons.arrowshape_turn_up_left_2_fill, 'Material has no filled reply all'),
  (CupertinoIcons.arrowshape_turn_up_right_fill, 'Material has no filled forward'),
  (CupertinoIcons.signature, 'Material has no signature'),
  (CupertinoIcons.capslock_fill, 'Material has no filled caps lock'),
  (CupertinoIcons.news_solid, 'Material has no filled newspaper'),
  (CupertinoIcons.cart_fill_badge_plus, 'Material has no filled add-to-cart'),
  (CupertinoIcons.cart_fill_badge_minus, 'Material has no filled remove-from-cart'),
  (CupertinoIcons.arrow_up_right_square_fill, 'Material has no filled open-in-new'),
  (CupertinoIcons.smiley_fill, 'Material has no filled smiley'),
  (CupertinoIcons.timer_fill, 'Material has no filled timer'),
  (CupertinoIcons.triangle_fill, 'Material has no filled triangle'),
];
