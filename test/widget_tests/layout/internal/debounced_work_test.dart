import 'dart:async';

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/src/layout/internal/debounced_work.dart';

import '../../../support/support.dart';

final Finder _button = find.byType(GestureDetector).last;

Future<void> _pump(WidgetTester tester, SlowWork work) => pumpInPlatformScaffold(
  tester,
  DebouncedWork(
    work: work.run,
    builder: (onPressed, _) => GestureDetector(onTap: onPressed, child: const Text('Publish')),
  ),
);

// Neither look decides any of it, so each scenario runs once.
void main() {
  final feature = BddFeature('Debounced work');

  Bdd(feature)
      .scenario('ignores taps while its work runs, then takes the next one')
      .runWidgets((tester) async {
        final work = SlowWork();
        await _pump(tester, work);

        await tester.tap(_button);
        await tester.tap(_button);
        check(because: 'before anything rebuilds', work.starts).equals(1);

        await tester.pump();
        await tester.tap(_button);
        check(because: 'while it runs', work.starts).equals(1);

        work.end();
        await tester.idle();
        await tester.tap(_button);

        check(because: 'once it is done', work.starts).equals(2);
      }, variant: androidOnly);

  Bdd(feature).scenario('takes taps again once its work fails').runWidgets((tester) async {
    final work = SlowWork();
    await _pump(tester, work);
    // A zone of its own, where the error can land.
    await runZonedGuarded(() => tester.tap(_button), (_, _) => noop());

    work.fail(StateError('offline'));
    await tester.idle();
    await tester.tap(_button);

    check(work.starts).equals(2);
  }, variant: androidOnly);

  Bdd(feature).scenario("lets its work's error through").runWidgets((tester) async {
    final work = SlowWork();
    final errors = <Object>[];
    final error = StateError('offline');
    await _pump(tester, work);
    // As an app's error handler would catch it.
    await runZonedGuarded(() => tester.tap(_button), (error, _) => errors.add(error));

    work.fail(error);
    await tester.idle();

    check(errors).deepEquals([error]);
  }, variant: androidOnly);
}
