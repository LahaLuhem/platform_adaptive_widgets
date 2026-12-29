import 'dart:async';

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TimeOfDay;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

const _shownTime = TimeOfDay(hour: 9, minute: 41);

void main() {
  final feature = BddFeature('showPlatformTimePicker');

  Bdd(feature)
      .scenario('opens on the time given, and answers the one picked')
      .runWidgets((tester) async {
        final answers = <TimeOfDay?>[];
        unawaited(
          showPlatformTimePicker(
            context: await pumpForContext(tester),
            initialTime: _shownTime,
            materialTimePickerData: const MaterialTimePickerData(initialEntryMode: .input),
          ).then(answers.add),
        );
        await pumpTransition(tester);

        switch (designLanguage) {
          case .material:
            await tester.enterText(find.text('41'), '42');
            await tester.tap(find.text('OK'));
            await pumpTransition(tester);
          case .cupertino:
            await tester.drag(
              find.text('41'),
              const Offset(0, -32 - kDragSlopDefault),
              warnIfMissed: false,
            );
            await pumpTransition(tester);
            await tester.tap(find.text('Done'));
            await pumpTransition(tester);
        }

        check(answers).deepEquals([const TimeOfDay(hour: 9, minute: 42)]);
      });
}
