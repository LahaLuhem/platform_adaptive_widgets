// Named after what it tests, not after its helper class.
// ignore_for_file: prefer-match-file-name

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TextButton;
import 'package:platform_adaptive_widgets/src/interaction/internal/material_busy_hold.dart';

import '../../../support/support.dart';

const _print = 'Print';
const _save = 'Save';

// Print turns off while busy, as the real ones do.
class const _Buttons({required final bool isBusy, final WidgetStatesController? statesController})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    children: [
      MaterialBusyHold(
        isBusy: isBusy,
        isOff: isBusy,
        statesController: statesController,
        builder: (statesController, style) => TextButton(
          onPressed: isBusy ? null : noop,
          statesController: statesController,
          style: style,
          child: const Text(_print),
        ),
      ),
      const TextButton(onPressed: noop, child: Text(_save)),
    ],
  );
}

Future<void> _pump(
  WidgetTester tester, {
  required bool isBusy,
  WidgetStatesController? statesController,
}) async {
  await pumpInPlatformScaffold(
    tester,
    _Buttons(isBusy: isBusy, statesController: statesController),
  );
  await pumpTransition(tester);
}

// Only Material turns a busy button off.
void main() {
  final feature = BddFeature('Material busy hold');

  Bdd(feature)
      .scenario("keeps its button's colour with a states controller of the app's own")
      .runWidgets((tester) async {
        final statesController = WidgetStatesController();
        addTearDown(statesController.dispose);
        await _pump(tester, isBusy: false, statesController: statesController);
        final idleColour = labelStyle(tester, _print).color;

        await _pump(tester, isBusy: true, statesController: statesController);

        check(labelStyle(tester, _print).color).equals(idleColour);
      }, variant: androidOnly);

  Bdd(feature)
      .scenario("tells a states controller of the app's own, even one swapped in while busy")
      .runWidgets((tester) async {
        final statesController = WidgetStatesController();
        addTearDown(statesController.dispose);
        await _pump(tester, isBusy: true);

        await _pump(tester, isBusy: true, statesController: statesController);

        check(statesController.value).contains(.disabled);
      }, variant: androidOnly);

  // Nobody could see the focus there.
  Bdd(feature).scenario("isn't a stop for Tab while busy").runWidgets((tester) async {
    await _pump(tester, isBusy: false);
    await pressKey(tester, .tab);
    await _pump(tester, isBusy: true);
    await pressKey(tester, .tab);

    await tester.sendKeyDownEvent(LogicalKeyboardKey.shiftLeft);
    await pressKey(tester, .tab);
    await tester.sendKeyUpEvent(LogicalKeyboardKey.shiftLeft);

    check(Focus.of(tester.element(find.text(_save))).hasFocus).isTrue;
  }, variant: androidOnly);
}
