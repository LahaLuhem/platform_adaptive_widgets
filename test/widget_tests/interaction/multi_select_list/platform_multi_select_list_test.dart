import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/foundation.dart' show ValueChanged;
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

Future<void> _pump(
  WidgetTester tester, {
  required Set<String> selected,
  Set<String> options = fruits,
  ValueChanged<Set<String>> onChanged = noopValue,
}) => pumpInPlatformScaffold(
  tester,
  PlatformMultiSelectList(
    options: options,
    selected: selected,
    label: (fruit) => fruit,
    onChanged: onChanged,
  ),
);

Future<Set<String>> _newSetAfterTapping(
  WidgetTester tester,
  String option, {
  required Set<String> selected,
}) async {
  final picks = <Set<String>>[];
  await _pump(tester, selected: selected, onChanged: picks.add);

  await tester.tap(find.text(option));

  return picks.single;
}

void main() {
  final feature = BddFeature('PlatformMultiSelectList');

  Bdd(feature)
      .scenario('adds or drops the tapped option')
      .runOutlineWidgets<({String tapped, Set<String> after})>(
        examples: {
          'adds an unpicked one': (tapped: plum, after: {pear, plum}),
          'drops a picked one': (tapped: pear, after: {}),
        },
        outline: (tester, example) async {
          final after = await _newSetAfterTapping(tester, example.tapped, selected: const {pear});

          check(after).unorderedEquals(example.after);
        },
      );

  Bdd(feature)
      .scenario("hands back the set in the options' order, not the taps'")
      .runWidgets((tester) async {
        final after = await _newSetAfterTapping(tester, apple, selected: const {plum});

        check(after).deepEquals([apple, plum]);
      });

  Bdd(feature)
      .scenario('tells a screen reader which options are picked')
      .runWidgets((tester) async {
        await _pump(tester, selected: const {apple, plum});

        check(fruitsReadAsPicked(tester)).deepEquals([apple, plum]);
      });

  Bdd(feature).scenario('flags a list with no options').runWidgets(
    (tester) async {
      await _pump(tester, selected: const {}, options: const {});

      check(tester.takeException()).isA<AssertionError>();
    },
    // cupertino_ui asserts it on iOS too, so a run there would test it instead of the package.
    variant: androidOnly,
  );
}
