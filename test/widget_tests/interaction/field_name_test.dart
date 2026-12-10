// Named after what it tests, across both fields.
// ignore_for_file: prefer-match-file-name

import 'package:bdd_framework/flutter_widget_test.dart';
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../support/support.dart';

const _label = 'Email';

/// Both fields with their label at [position], on their own and in a section.
Map<String, Widget> _placements(PlatformLabelPosition position) => {
  for (final MapEntry(key: name, value: field) in {
    'text field': PlatformTextField(label: _label, labelPosition: position),
    'text form field': PlatformTextFormField(label: _label, labelPosition: position),
  }.entries) ...{
    '$name on its own, label ${position.name}': field,
    '$name in a section, label ${position.name}': PlatformFormSection(children: [field]),
  },
};

/// Reads [read] with the field empty, then again once something's typed.
Future<({T empty, T filled})> _emptyAndFilled<T>(
  WidgetTester tester,
  Widget placement,
  T Function() read,
) async {
  final semantics = tester.ensureSemantics();
  await pumpInPlatformScaffold(tester, placement);
  final empty = read();

  await tester.enterText(find.byType(EditableText), 'ada@example.com');
  await tester.pump();
  final filled = read();
  semantics.dispose();

  return (empty: empty, filled: filled);
}

void main() {
  final feature = BddFeature("A field's name for screen readers");

  Bdd(feature)
      .scenario("reads the label as the field's name, empty or filled")
      .runOutlineWidgets(
        examples: {for (final position in PlatformLabelPosition.values) ..._placements(position)},
        outline: (tester, placement) async {
          final names = await _emptyAndFilled(
            tester,
            placement,
            () => readNodes().singleWhere((data) => data.flagsCollection.isTextField).label,
          );

          check(names.empty).contains(_label);
          check(names.filled).contains(_label);
        },
      );

  Bdd(feature)
      .scenario('reads a label outside the field once, empty or filled')
      .runOutlineWidgets(
        examples: _placements(.outside),
        outline: (tester, placement) async {
          final timesHeard = await _emptyAndFilled(
            tester,
            placement,
            () =>
                readNodes().fold(0, (count, data) => count + _label.allMatches(data.label).length),
          );

          check(timesHeard.empty).equals(1);
          check(timesHeard.filled).equals(1);
        },
      );

  final untilUpstream = BddFeature("A field's name for screen readers, until upstream");

  Bdd(
    untilUpstream,
  ).scenario("cupertino_ui's text field loses its placeholder's name once filled").runWidgets((
    tester,
  ) async {
    final names = await _emptyAndFilled(
      tester,
      const CupertinoTextField(placeholder: _label),
      () => readNodes().singleWhere((data) => data.flagsCollection.isTextField).label,
    );

    check(because: 'the placeholder names it while empty', names.empty).equals(_label);
    check(
      because:
          'Upstream keeps it now (https://github.com/flutter/flutter/issues/198330). Drop the '
          "fields' `Semantics` label where the placeholder is the label, so it isn't read twice.",
      names.filled,
    ).isEmpty;
  }, variant: iosOnly);
}
