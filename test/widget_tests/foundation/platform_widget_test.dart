import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../support/support.dart';

void main() {
  // Goes with it in the next major.
  Bdd(BddFeature('PlatformWidget'))
      .scenario("builds its own platform's widget")
      .runWidgets((tester) async {
        await pumpPlatformWidget(
          tester,
          PlatformWidget(
            materialBuilder: (_) => Text(DesignLanguage.material.name),
            cupertinoBuilder: (_) => Text(DesignLanguage.cupertino.name),
          ),
        );

        check(find.text(designLanguage.name).evaluate()).isNotEmpty;
      });
}
