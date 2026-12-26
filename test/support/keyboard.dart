import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import 'pixels.dart';

Future<void> pressKey(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
}

/// The colour where each look shows the keyboard's focus: on a Material button, and in a ring around
/// an iOS one.
Future<int> focusColourOf(WidgetTester tester, Finder button) async {
  final startInset = switch (designLanguage) {
    .material => 4.0,
    .cupertino => -2.0,
  };

  return rgbaAt(
    await pixelsOf(tester, find.byType(PlatformApp)),
    (tester.getRect(button).centerLeft + Offset(startInset, 0)) * tester.view.devicePixelRatio,
  );
}
