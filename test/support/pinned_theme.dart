import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoThemeData;
import 'package:material_ui/material_ui.dart';

const _pinnedFill = Color(0xFF2E7D32);
const _pinnedContent = Color(0xFF222222);

const _pinnedContentStyle = ButtonStyle(
  foregroundColor: WidgetStatePropertyAll(_pinnedContent),
  iconColor: WidgetStatePropertyAll(_pinnedContent),
);

/// Pins every colour a destructive control reads, as an app theme might, so a test shows the red
/// still wins. Fills are pinned only where a fill is the control's own.
ThemeData pinnedColoursTheme({ColorScheme? colorScheme}) => ThemeData(
  colorScheme: colorScheme,
  filledButtonTheme: FilledButtonThemeData(
    style: _pinnedContentStyle.copyWith(backgroundColor: const WidgetStatePropertyAll(_pinnedFill)),
  ),
  outlinedButtonTheme: const OutlinedButtonThemeData(style: _pinnedContentStyle),
  textButtonTheme: const TextButtonThemeData(style: _pinnedContentStyle),
  iconButtonTheme: const IconButtonThemeData(style: _pinnedContentStyle),
  menuButtonTheme: const MenuButtonThemeData(style: _pinnedContentStyle),
  listTileTheme: const ListTileThemeData(
    titleTextStyle: TextStyle(color: _pinnedContent),
    textColor: _pinnedContent,
    iconColor: _pinnedContent,
  ),
);

/// iOS's side of [pinnedColoursTheme]: an app's own accent and the colour it puts on that accent.
const pinnedCupertinoTheme = CupertinoThemeData(
  primaryColor: Color(0xFF1565C0),
  primaryContrastingColor: Color(0xFFEF6C00),
);
