import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

void main() {
  final feature = BddFeature('PlatformSwitch');

  Bdd(feature)
      .scenario('shows the mouse cursor for the state it is in')
      .runOutlineWidgets<({bool isEnabled, MouseCursor cursor})>(
        examples: {
          'enabled': (isEnabled: true, cursor: SystemMouseCursors.click),
          'disabled': (isEnabled: false, cursor: SystemMouseCursors.forbidden),
        },
        outline: (tester, row) async {
          await pumpInPlatformScaffold(
            tester,
            Center(
              child: PlatformSwitch(
                value: false,
                onChanged: noopValue,
                isEnabled: row.isEnabled,
                mouseCursor: const WidgetStateProperty<MouseCursor>.fromMap({
                  WidgetState.disabled: SystemMouseCursors.forbidden,
                  WidgetState.any: SystemMouseCursors.click,
                }),
              ),
            ),
          );
          final mouseGesture = await tester.createGesture(kind: .mouse);
          addTearDown(mouseGesture.removePointer);
          await mouseGesture.addPointer(location: tester.getCenter(find.byType(PlatformSwitch)));
          await tester.pump();

          check(RendererBinding.instance.mouseTracker.debugDeviceActiveCursor(1))
              .equals(row.cursor);
        },
        // cupertino_ui takes the states as they are, so a run there would test it instead.
        variant: androidOnly,
      );
}
