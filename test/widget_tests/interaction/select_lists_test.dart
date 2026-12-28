import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/support.dart';

void main() {
  final feature = BddFeature('Both select lists');

  Bdd(feature)
      .scenario("list the options top to bottom, in the set's order")
      .runOutlineWidgets(
        examples: selectLists,
        outline: (tester, selectList) async {
          // Not the alphabet's, so a sort shows.
          const options = {plum, apple, pear};
          await pumpInPlatformScaffold(tester, selectList(options: options));

          final corners = [for (final option in options) tester.getTopLeft(find.text(option))];
          final tops = [for (final corner in corners) corner.dy];

          check(corners.map((corner) => corner.dx).toSet()).length.equals(1);
          check(tops).deepEquals([...tops]..sort());
        },
      );

  Bdd(feature)
      .scenario("flag a selected value that isn't an option")
      .runOutlineWidgets(
        examples: selectLists,
        outline: (tester, selectList) async {
          await pumpInPlatformScaffold(tester, selectList(options: const {pear}));

          check(tester.takeException()).isA<AssertionError>();
        },
      );
}
