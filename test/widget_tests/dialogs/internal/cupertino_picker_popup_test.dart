import 'dart:async';
import 'dart:ui' show SemanticsAction;

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoDatePicker, CupertinoDynamicColor, CupertinoTheme, CupertinoThemeData;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

const _backgroundColor = CupertinoDynamicColor.withBrightness(
  color: Color(0xFFD0E8FF),
  darkColor: Color(0xFF102040),
);

/// iOS's body text goes from 17 to 53.
const _biggestTextScale = 53 / 17;

const _shownTime = TimeOfDay(hour: 9, minute: 41);
const _nextTime = TimeOfDay(hour: 9, minute: 42);

/// Gives back the list its answer lands in. The date picker shares its popup.
Future<List<TimeOfDay?>> _pumpTimePicker(
  WidgetTester tester, {
  Color? backgroundColor,
  TransitionBuilder? builder,
  Locale? locale,
}) async {
  final answers = <TimeOfDay?>[];
  unawaited(
    showPlatformTimePicker(
      context: await pumpForContext(tester, locale: locale),
      initialTime: _shownTime,
      builder: builder,
      cupertinoTimePickerData: CupertinoDatePickerData(backgroundColor: backgroundColor),
    ).then(answers.add),
  );
  await pumpTransition(tester);

  return answers;
}

Future<void> _turnToNextTime(WidgetTester tester) async {
  await tester.drag(
    find.text('${_shownTime.minute}'),
    const Offset(0, -32 - kDragSlopDefault),
    warnIfMissed: false,
  );
  await pumpTransition(tester);
}

Future<void> _tapButton(WidgetTester tester, String label) async {
  await tester.tap(find.text(label));
  await pumpTransition(tester);
}

/// Like an app whose session ends.
Future<void> _goToFirstPage(WidgetTester tester) async {
  tester.state<NavigatorState>(find.byType(Navigator)).popUntil((route) => route.isFirst);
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
      .scenario("answers by how it's closed")
      .runOutlineWidgets<
        ({bool turnsFirst, Future<void> Function(WidgetTester tester) close, TimeOfDay? answer})
      >(
        examples: {
          'Cancel after a turn': (
            turnsFirst: true,
            close: (tester) => _tapButton(tester, 'Cancel'),
            answer: null,
          ),
          'a tap outside after a turn': (turnsFirst: true, close: tapOutside, answer: _nextTime),
          'a tap outside, untouched': (turnsFirst: false, close: tapOutside, answer: null),
          'the app leaving after a turn': (turnsFirst: true, close: _goToFirstPage, answer: null),
        },
        outline: (tester, row) async {
          final answers = await _pumpTimePicker(tester);
          if (row.turnsFirst) await _turnToNextTime(tester);
          await row.close(tester);

          check(answers).deepEquals([row.answer]);
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario("labels its buttons in the app's language")
      .runOutlineWidgets<({Locale locale, String doneLabel})>(
        examples: {
          'one iOS has': (locale: const Locale('nl'), doneLabel: 'Gereed'),
          "one it doesn't have": (locale: const Locale('lv'), doneLabel: 'Labi'),
        },
        outline: (tester, row) async {
          await _pumpTimePicker(tester, locale: row.locale);

          final context = tester.element(find.byType(CupertinoDatePicker));
          check(find.text(cancelLabel(context)).evaluate()).isNotEmpty;
          check(find.text(row.doneLabel).evaluate()).isNotEmpty;
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario('fits its buttons on the screen at the biggest text size')
      .runWidgets((tester) async {
        tester.platformDispatcher.textScaleFactorTestValue = _biggestTextScale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

        await _pumpTimePicker(tester);

        check(tester.getRect(find.text('Done')).right).isLessThan(phoneSize.width);
      }, variant: iosOnly);

  Bdd(feature)
      .scenario('keeps its buttons in a builder that only wraps it in a theme')
      .runWidgets((tester) async {
        final answers = await _pumpTimePicker(
          tester,
          builder: (_, child) => CupertinoTheme(data: const CupertinoThemeData(), child: child!),
        );
        await _tapButton(tester, 'Done');

        check(answers).deepEquals([_shownTime]);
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
