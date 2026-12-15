/// Left out by `doc/icons/README.md`'s rules. The generator reads this file as text, it never runs.
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart' show IconData;

/// Icons left out for more than a missing counterpart, with why. One that only lacks a counterpart
/// needs no line.
const List<(IconData, String)> leftOut = [
  (CupertinoIcons.battery_charging, 'Draws the full battery, with no bolt'),
  (CupertinoIcons.folder_open, 'Draws the closed folder'),
];
