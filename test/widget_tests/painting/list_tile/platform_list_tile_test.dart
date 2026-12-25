import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

void main() {
  final feature = BddFeature('PlatformListTile');

  // Material's ListTile leaves it working by itself.
  Bdd(feature)
      .scenario('leaves a control inside a disabled row working')
      .runWidgets((tester) async {
        var toggles = 0;
        await pumpInPlatformScaffold(
          tester,
          PlatformListTile(
            title: const Text('Wi-Fi'),
            isEnabled: false,
            trailing: PlatformSwitch(value: true, onChanged: (_) => toggles++),
          ),
        );
        await tester.tap(find.byType(PlatformSwitch));
        await tester.pump();

        check(toggles).equals(1);
      }, variant: iosOnly);

  // Material's ListTile does both of these by itself.
  Bdd(feature)
      .scenario('reads a live button in a disabled row on its own')
      .runWidgets((tester) async {
        const buttonLabel = 'Forget';
        final semantics = tester.ensureSemantics();
        await pumpInPlatformScaffold(
          tester,
          const PlatformListTile(
            title: Text('Wi-Fi'),
            isEnabled: false,
            trailing: PlatformButton(onPressed: noop, emphasis: .low, child: Text(buttonLabel)),
          ),
        );

        check(buttonsNamed(buttonLabel).evaluate()).length.equals(1);
        semantics.dispose();
      }, variant: iosOnly);

  Bdd(feature).scenario('reads a row with nothing to tap in one go').runWidgets((tester) async {
    const title = 'Network';
    const subtitle = 'Home';
    final semantics = tester.ensureSemantics();
    await pumpInPlatformScaffold(
      tester,
      const PlatformListTile(title: Text(title), subtitle: Text(subtitle)),
    );

    final titleSemanticsNode = tester.getSemantics(find.text(title));
    final subtitleSemanticsNode = tester.getSemantics(find.text(subtitle));
    semantics.dispose();

    check(subtitleSemanticsNode).identicalTo(titleSemanticsNode);
  }, variant: iosOnly);
}
