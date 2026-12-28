import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

// Linux draws the same look as Windows.
const _desktopPerLook = TargetPlatformVariant({TargetPlatform.macOS, TargetPlatform.windows});

void main() {
  final feature = BddFeature('PlatformScrollbar');

  Bdd(feature)
      .scenario('is the only bar on desktop, where Flutter adds one itself')
      .runWidgets((tester) async {
        final scrollController = ScrollController();
        addTearDown(scrollController.dispose);
        await pumpInPlatformScaffold(
          tester,
          PlatformScrollbar(
            controller: scrollController,
            child: ListView(controller: scrollController),
          ),
        );

        check(find.bySubtype<RawScrollbar>().evaluate()).length.equals(1);
      }, variant: _desktopPerLook);
}
