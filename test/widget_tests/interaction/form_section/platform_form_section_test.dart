import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

const _color = Color(0xFF3366CC);
const _rowKey = Key('row');
const _swatchKey = Key('swatch');

void main() {
  final feature = BddFeature('PlatformFormSection');

  Bdd(feature)
      .scenario('paints its Cupertino background around the card')
      .runWidgets((tester) async {
        await pumpInPlatformScaffold(
          tester,
          ListView(
            children: const [
              ColoredBox(key: _swatchKey, color: _color, child: SizedBox(height: 20)),
              PlatformFormSection(
                cupertinoFormSectionData: CupertinoFormSectionData(backgroundColor: _color),
                children: [SizedBox(key: _rowKey, height: 44)],
              ),
            ],
          ),
        );

        final pixels = await pixelsOf(tester, find.byType(PlatformApp));
        final ratio = tester.view.devicePixelRatio;
        final row = tester.getRect(find.byKey(_rowKey));

        // In the margin beside the card.
        check(rgbaAt(pixels, row.centerLeft.translate(-4, 0) * ratio))
            .equals(rgbaAt(pixels, tester.getCenter(find.byKey(_swatchKey)) * ratio));
      }, variant: iosOnly);
}
