import 'dart:async';

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoDatePicker;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

final _today = Date.now();
final _longAgo = Date.of(1900).getOrThrow();
final _shownDate = Date.of(2030, 6, 10).getOrThrow();
final _nextDate = _shownDate.tryAddDays(1)!;

bool _isNotNextDate(DateTime dateTime) => dateTime != _nextDate.toDateTime();

/// Opens a picker, and gives back the list its answer lands in.
Future<List<Date?>> _open(
  WidgetTester tester, {
  Date? firstDate,
  Date? lastDate,
  Date? initialDate,
  SelectableDayPredicate? selectableDayPredicate,
}) async {
  final answers = <Date?>[];
  unawaited(
    showPlatformDatePicker(
      context: await pumpForContext(tester),
      firstDate: firstDate ?? _longAgo,
      lastDate: lastDate ?? _nextDate,
      initialDate: initialDate,
      selectableDayPredicate: selectableDayPredicate,
    ).then(answers.add),
  );
  await pumpTransition(tester);

  return answers;
}

Future<void> _turnToNextDate(WidgetTester tester) async {
  await tester.drag(
    find.text('${_shownDate.day}'),
    const Offset(0, -32 - kDragSlopDefault),
    warnIfMissed: false,
  );
  await pumpTransition(tester);
}

Future<void> _tapOutside(WidgetTester tester) async {
  await tester.tapAt(const Offset(4, 4));
  await pumpTransition(tester);
}

/// Goes for [_nextDate] and closes the picker, as each look has people do it.
Future<void> _tryNextDate(WidgetTester tester) async {
  switch (designLanguage) {
    case .material:
      await tester.tap(find.text('${_nextDate.day}'));
      await tester.pump();
      await tester.tap(find.text('OK'));
      await pumpTransition(tester);
    case .cupertino:
      await _turnToNextDate(tester);
      await _tapOutside(tester);
  }
}

void main() {
  final feature = BddFeature('showPlatformDatePicker');

  Bdd(feature)
      .scenario('opens on the day given, and answers the one picked')
      .runWidgets((tester) async {
        final answers = await _open(tester, initialDate: _shownDate);
        await _tryNextDate(tester);

        check(answers).deepEquals([_nextDate]);
      });

  Bdd(feature).scenario('never answers a blocked day').runWidgets((tester) async {
    final answers = await _open(
      tester,
      initialDate: _shownDate,
      selectableDayPredicate: _isNotNextDate,
    );
    await _tryNextDate(tester);

    check(answers.single).not(.it()..equals(_nextDate));
  });

  Bdd(feature)
      .scenario('starts on the day nearest today when none is given, as SwiftUI does')
      .runOutlineWidgets<({Date firstDate, Date lastDate, Date startDate})>(
        examples: {
          'in a range that ends today': (firstDate: _longAgo, lastDate: _today, startDate: _today),
          'in one before today': (
            firstDate: _longAgo,
            lastDate: _today.trySubtractDays(9)!,
            startDate: _today.trySubtractDays(9)!,
          ),
          'in one after today': (
            firstDate: _today.tryAddDays(9)!,
            lastDate: _today.tryAddDays(99)!,
            startDate: _today.tryAddDays(9)!,
          ),
        },
        outline: (tester, row) async {
          final answers = await _open(tester, firstDate: row.firstDate, lastDate: row.lastDate);
          await _tapOutside(tester);

          check(answers).deepEquals([row.startDate]);
        },
        // Material starts with none picked.
        variant: iosOnly,
      );

  Bdd(feature).scenario('flags a picker with no way out').runWidgets(
    (tester) async {
      final errors = <Object>[];
      unawaited(
        showPlatformDatePicker(
          context: await pumpForContext(tester),
          firstDate: _longAgo,
          lastDate: _nextDate,
          barrierDismissible: false,
        ).then<void>(noopValue, onError: errors.add),
      );
      await pumpTransition(tester);

      check(errors.single).isA<AssertionError>();
    },
    // Material's has buttons.
    variant: iosOnly,
  );

  final untilUpstream = BddFeature('showPlatformDatePicker, until upstream');

  Bdd(untilUpstream)
      .scenario("cupertino_ui's date wheel stops on a blocked day")
      .runWidgets((tester) async {
        var pickedDateTime = _shownDate.toDateTime();
        await pumpInPlatformScaffold(
          tester,
          SizedBox(
            height: 216,
            child: CupertinoDatePicker(
              mode: .date,
              initialDateTime: pickedDateTime,
              selectableDayPredicate: _isNotNextDate,
              onDateTimeChanged: (dateTime) => pickedDateTime = dateTime,
            ),
          ),
        );
        await _turnToNextDate(tester);

        check(
          because:
              'Upstream skips it now (https://github.com/flutter/flutter/issues/199451). Hand '
              '`selectableDayPredicate` to the wheel, start on a day it allows, and drop the null '
              'answer.',
          pickedDateTime,
        ).equals(_nextDate.toDateTime());
      }, variant: iosOnly);
}
