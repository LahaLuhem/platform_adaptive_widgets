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

        check(toggles).equals(1);
      }, variant: iosOnly);

  // Material's ListTile does both of these by itself.
  Bdd(feature)
      .scenario('reads a live button in a disabled row on its own')
      .runWidgets((tester) async {
        const buttonLabel = 'Forget';
        await pumpInPlatformScaffold(
          tester,
          const PlatformListTile(
            title: Text('Wi-Fi'),
            isEnabled: false,
            trailing: PlatformButton(onPressed: noop, emphasis: .low, child: Text(buttonLabel)),
          ),
        );

        check(buttonsNamed(buttonLabel).evaluate()).length.equals(1);
      }, variant: iosOnly);

  Bdd(feature).scenario('reads a row with nothing to tap in one go').runWidgets((tester) async {
    const title = 'Network';
    const subtitle = 'Home';
    await pumpInPlatformScaffold(
      tester,
      const PlatformListTile(title: Text(title), subtitle: Text(subtitle)),
    );

    final titleSemanticsNode = tester.getSemantics(find.text(title));
    final subtitleSemanticsNode = tester.getSemantics(find.text(subtitle));
    check(subtitleSemanticsNode).identicalTo(titleSemanticsNode);
  }, variant: iosOnly);

  Bdd(feature).scenario('draws the notched row only when asked to').runWidgets((tester) async {
    Future<double> rowHeight({required bool isNotched}) async {
      await pumpInPlatformScaffold(
        tester,
        Column(
          children: [
            PlatformListTile(
              title: const Text('Wi-Fi'),
              cupertinoListTileData: CupertinoListTileData(isNotched: isNotched),
            ),
          ],
        ),
      );

      return tester.getSize(find.byType(PlatformListTile)).height;
    }

    final plainHeight = await rowHeight(isNotched: false);
    check(await rowHeight(isNotched: true)).isGreaterThan(plainHeight);
  }, variant: iosOnly);
}
