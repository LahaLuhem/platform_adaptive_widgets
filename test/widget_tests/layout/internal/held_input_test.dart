import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/src/layout/internal/held_input.dart';

import '../../../support/support.dart';

// Pumped once, so only the input can turn the button on or off.
Future<void> _pump(WidgetTester tester, AwaitedInput input) => pumpInPlatformScaffold(
  tester,
  HeldInput(
    requiredInput: input.requiredInput,
    onPressed: noop,
    builder: (onPressed, child) => GestureDetector(onTap: onPressed, child: child),
    child: const Text('Save'),
  ),
);

bool _isOn(WidgetTester tester) =>
    tester.widget<GestureDetector>(find.byType(GestureDetector).last).onTap != null;

void main() {
  final feature = BddFeature('Held input');

  Bdd(feature)
      .scenario('turns its button on and off with the input on iOS')
      .runWidgets((tester) async {
        final input = AwaitedInput();
        await _pump(tester, input);
        check(because: 'before the input is in', _isOn(tester)).isFalse;

        input.isIn = true;
        await tester.pump();
        check(because: 'once it is in', _isOn(tester)).isTrue;

        input.isIn = false;
        await tester.pump();
        check(because: 'once it is gone again', _isOn(tester)).isFalse;
      }, variant: iosOnly);

  // M3 shows what's missing on a tap, so there has to be one.
  Bdd(feature)
      .scenario('leaves its button on without the input on Android')
      .runWidgets((tester) async {
        await _pump(tester, AwaitedInput());

        check(_isOn(tester)).isTrue;
      }, variant: androidOnly);
}
