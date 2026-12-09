// Named after the library it tests, reached through the widgets that show its header.
// ignore_for_file: prefer-match-file-name

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

enum _Fruit() {
  apple,
  pear,
}

void main() {
  final feature = BddFeature('Section header');

  Bdd(feature)
      .scenario('makes the header a heading for screen readers')
      .runOutlineWidgets(
        examples: {
          'single select list': PlatformSingleSelectList<_Fruit>(
            options: _Fruit.values.toSet(),
            selected: .apple,
            label: (fruit) => fruit.name,
            onChanged: (_) => noop(),
            header: 'Fruit',
          ),
          'multi select list': PlatformMultiSelectList<_Fruit>(
            options: _Fruit.values.toSet(),
            selected: const {},
            label: (fruit) => fruit.name,
            onChanged: (_) => noop(),
            header: 'Fruit',
          ),
          'form section': const PlatformFormSection(
            header: Text('Fruit'),
            children: [Text('Apple')],
          ),
        },
        outline: (tester, section) async {
          final semantics = tester.ensureSemantics();
          await pumpInPlatformScaffold(tester, section);

          final header = tester.getSemantics(find.text('Fruit')).getSemanticsData();
          semantics.dispose();

          // Its own node, so the rows aren't read as part of it.
          check(header.label).equals('Fruit');
          check(header.headingLevel).isGreaterThan(0);
        },
      );
}
