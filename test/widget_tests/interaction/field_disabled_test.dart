// Named after what it tests, across both fields.
// ignore_for_file: prefer-match-file-name

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoButton, CupertinoTextField;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../support/support.dart';

Future<void> _pumpFieldWithButton(WidgetTester tester, {required bool isEnabled}) =>
    pumpInPlatformScaffold(
      tester,
      PlatformFormSection(
        children: [
          PlatformTextField(
            label: 'Password',
            isEnabled: isEnabled,
            suffix: const PlatformButton(emphasis: .low, onPressed: noop, child: Text('Show')),
          ),
        ],
      ),
    );

void main() {
  final feature = BddFeature('A disabled field');

  Bdd(feature)
      .scenario("shows what's behind it when it has no box of its own")
      .runOutlineWidgets(
        examples: const {
          'text field in a section': PlatformFormSection(
            children: [PlatformTextField(label: 'Email', isEnabled: false)],
          ),
          'text form field in a section': PlatformFormSection(
            children: [PlatformTextFormField(label: 'Email', isEnabled: false)],
          ),
          'plain text field on its own': PlatformTextField(
            label: 'Email',
            isEnabled: false,
            cupertinoTextFieldData: CupertinoTextFieldData(style: .plain),
          ),
        },
        outline: (tester, placement) async {
          await pumpInPlatformScaffold(tester, placement);

          final pixels = await pixelsOf(tester, find.byType(PlatformApp));
          final devicePixelRatio = tester.view.devicePixelRatio;
          // Clear of the placeholder.
          final edgeOffset = tester.getRect(find.byType(CupertinoTextField)).bottomCenter;
          final insideColour = colourAt(pixels, edgeOffset.translate(0, -2) * devicePixelRatio);
          final outsideColour = colourAt(pixels, edgeOffset.translate(0, 2) * devicePixelRatio);

          check(insideColour).equals(outsideColour);
        },
        variant: iosOnly,
      );

  Bdd(feature).scenario("keeps its suffix's state").runWidgets((tester) async {
    await _pumpFieldWithButton(tester, isEnabled: true);
    final buttonState = tester.state(find.byType(CupertinoButton));
    await _pumpFieldWithButton(tester, isEnabled: false);

    check(tester.state(find.byType(CupertinoButton))).identicalTo(buttonState);
  }, variant: iosOnly);
}
