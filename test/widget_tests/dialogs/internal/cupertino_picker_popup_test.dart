import 'dart:async';
import 'dart:ui' show SemanticsAction;

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePicker, CupertinoDynamicColor;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

const _backgroundColor = CupertinoDynamicColor.withBrightness(
  color: Color(0xFFD0E8FF),
  darkColor: Color(0xFF102040),
);

/// The date picker shares its popup.
Future<void> _pumpTimePicker(
  WidgetTester tester, {
  Color? backgroundColor,
  TransitionBuilder? builder,
}) async {
  unawaited(
    showPlatformTimePicker(
      context: await pumpForContext(tester),
      initialTime: const TimeOfDay(hour: 9, minute: 41),
      builder: builder,
      cupertinoTimePickerData: CupertinoDatePickerData(backgroundColor: backgroundColor),
    ),
  );
  await pumpTransition(tester);
}

/// The colours at the popup's edges and in its wheel, clear of any text.
Future<Set<Color>> _popupColours(WidgetTester tester) async {
  final wheelRect = tester.getRect(find.byType(CupertinoDatePicker));
  final popupRect = tester.getRect(
    find.ancestor(of: find.byType(CupertinoDatePicker), matching: find.byType(Container)),
  );
  final pixels = await screenPixels(tester);

  return [
    popupRect.topLeft.translate(1, 1),
    wheelRect.centerLeft.translate(1, 0),
    wheelRect.topCenter.translate(0, 1),
    popupRect.bottomRight.translate(-2, -2),
  ].map((point) => colourAt(pixels, point)).toSet();
}

void main() {
  final feature = BddFeature('Cupertino picker popup');

  Bdd(feature)
      .scenario('fills the whole popup with backgroundColor, dark shade included')
      .runWidgets((tester) async {
        tester.platformDispatcher.platformBrightnessTestValue = .dark;
        addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

        await _pumpTimePicker(tester, backgroundColor: _backgroundColor);

        check(await _popupColours(tester)).deepEquals({_backgroundColor.darkColor});
      }, variant: iosOnly);

  Bdd(feature).scenario('draws a see-through backgroundColor evenly').runWidgets((tester) async {
    await _pumpTimePicker(tester, backgroundColor: const Color(0x80D0E8FF));

    check(await _popupColours(tester)).length.equals(1);
  }, variant: iosOnly);

  Bdd(feature)
      .scenario("colours the wheel itself in an app's own popup")
      .runWidgets((tester) async {
        await _pumpTimePicker(
          tester,
          backgroundColor: _backgroundColor,
          builder: (_, wheel) => Align(
            alignment: .bottomCenter,
            child: Container(height: 216, color: const Color(0xFFFFFFFF), child: wheel),
          ),
        );

        check(await _popupColours(tester)).contains(_backgroundColor.color);
      }, variant: iosOnly);

  Bdd(feature)
      .scenario('keeps the wheel clear of what covers the bottom')
      .runOutlineWidgets<({void Function(WidgetTester tester) cover, double height})>(
        examples: {
          'the home bar': (cover: noopValue, height: homeBarHeight),
          'the keyboard': (cover: openKeyboard, height: keyboardHeight),
        },
        outline: (tester, row) async {
          await _pumpTimePicker(tester);

          row.cover(tester);
          await tester.pump();

          check(tester.getRect(find.byType(CupertinoDatePicker)).bottom)
              .equals(phoneSize.height - row.height);
        },
        variant: iosOnly,
      );

  // The time picker shares this popup.
  Bdd(feature)
      .scenario('lets a screen reader close it, as a tap outside can')
      .runWidgets((tester) async {
        final today = Date.now();
        unawaited(
          showPlatformDatePicker(
            context: await pumpForContext(tester),
            firstDate: today,
            lastDate: today.tryAddDays(30)!,
          ),
        );
        await pumpTransition(tester);
        check(find.byType(CupertinoDatePicker).evaluate()).isNotEmpty;

        check(find.semantics.byAction(SemanticsAction.dismiss).evaluate()).isNotEmpty;
      }, variant: iosOnly);
}
