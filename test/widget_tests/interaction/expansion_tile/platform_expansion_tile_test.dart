import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

void main() {
  Bdd(BddFeature('PlatformExpansionTile'))
      .scenario('shows its content once its title is tapped')
      .runWidgets((tester) async {
        await pumpInPlatformScaffold(
          tester,
          const Column(
            children: [PlatformExpansionTile(title: Text('Title'), child: Text('Content'))],
          ),
        );
        check(find.text('Content').hitTestable().evaluate()).isEmpty;

        await tester.tap(find.text('Title'));
        await pumpTransition(tester);

        check(find.text('Content').hitTestable().evaluate()).isNotEmpty;
      });
}
