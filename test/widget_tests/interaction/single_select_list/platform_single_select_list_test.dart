import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

/// The picks a tap on [option] reports.
Future<List<String>> _picksAfterTapping(WidgetTester tester, String option) async {
  final picks = <String>[];
  await pumpInPlatformScaffold(
    tester,
    PlatformSingleSelectList(
      options: fruits,
      selected: pickedFruit,
      label: (fruit) => fruit,
      onChanged: picks.add,
    ),
  );

  await tester.tap(find.text(option));

  return picks;
}

void main() {
  final feature = BddFeature('PlatformSingleSelectList');

  Bdd(feature).scenario('picks the tapped option').runWidgets((tester) async {
    check(await _picksAfterTapping(tester, pear)).deepEquals([pear]);
  });

  // Material's radio ignores it by itself.
  Bdd(feature).scenario('ignores a tap on the picked option').runWidgets((tester) async {
    check(await _picksAfterTapping(tester, pickedFruit)).isEmpty;
  }, variant: iosOnly);

  Bdd(feature).scenario('tells a screen reader which option is picked').runWidgets((tester) async {
    await pumpInPlatformScaffold(tester, const SingleFruitList());

    check(fruitsReadAsPicked(tester)).deepEquals([pickedFruit]);
  });
}
