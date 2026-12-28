import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoThemeData;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations, ThemeData;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

/// Android and iOS, the default for every scenario. Each look has widgets of its own, so a green
/// Android row says nothing about iOS.
const bothPlatforms = TargetPlatformVariant({TargetPlatform.android, TargetPlatform.iOS});

/// The Android half of [bothPlatforms].
const androidOnly = TargetPlatformVariant({TargetPlatform.android});

/// The iOS half of [bothPlatforms].
const iosOnly = TargetPlatformVariant({TargetPlatform.iOS});

/// Pumps [child] inside a [PlatformApp]. Call it again to drive a rebuild.
Future<void> pumpPlatformWidget(
  WidgetTester tester,
  Widget child, {
  ThemeData? materialTheme,
  CupertinoThemeData? cupertinoTheme,
  Locale? locale,
}) => tester.pumpWidget(
  PlatformApp(
    materialAppData: MaterialAppData(theme: materialTheme),
    cupertinoAppData: CupertinoAppData(theme: cupertinoTheme),
    supportedLocales: locale == null ? kDefaultSupportedLocales : [locale],
    // Only with a locale. A plain iOS app has no Material labels, and a test has to notice.
    localizationsDelegates: locale == null ? null : GlobalMaterialLocalizations.delegates,
    home: child,
  ),
);

/// Pumps [child] inside a [PlatformScaffold], since most Material widgets need a Material above them. A
/// widget that is a scaffold itself takes [pumpPlatformWidget].
Future<void> pumpInPlatformScaffold(
  WidgetTester tester,
  Widget child, {
  ThemeData? materialTheme,
  CupertinoThemeData? cupertinoTheme,
  Locale? locale,
}) => pumpPlatformWidget(
  tester,
  PlatformScaffold(body: child),
  materialTheme: materialTheme,
  cupertinoTheme: cupertinoTheme,
  locale: locale,
);

/// Pumps frame by frame through [duration], so timers fire and animations run on the way.
Future<void> pumpThrough(WidgetTester tester, Duration duration) async {
  const frame = Duration(milliseconds: 16);
  for (var elapsed = Duration.zero; elapsed < duration; elapsed += frame) {
    await tester.pump(frame);
  }
}

/// Pumps through a second, which every transition here finishes in.
Future<void> pumpTransition(WidgetTester tester) => pumpThrough(tester, const Duration(seconds: 1));

/// Pumps a bare [PlatformApp] and returns a context beneath it, for the `showPlatformXxx` functions.
Future<BuildContext> pumpForContext(
  WidgetTester tester, {
  ThemeData? materialTheme,
  Locale? locale,
}) async {
  await pumpPlatformWidget(tester, const SizedBox(), materialTheme: materialTheme, locale: locale);

  return tester.element(find.byType(SizedBox));
}
