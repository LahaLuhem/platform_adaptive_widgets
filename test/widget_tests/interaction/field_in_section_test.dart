// Named after what it tests, across both fields.
// ignore_for_file: prefer-match-file-name

import 'package:bdd_framework/flutter_widget_test.dart';
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../support/support.dart';

const _fields = {
  'text field': PlatformTextField(label: 'Email'),
  'text form field': PlatformTextFormField(label: 'Email'),
};

void main() {
  final feature = BddFeature('A field in a section');

  Bdd(feature)
      .scenario('draws as a row inside a section, and in its own style outside one')
      .runOutlineWidgets<({Widget field, bool isInSection, bool isBordered})>(
        examples: {
          for (final MapEntry(key: name, value: field) in _fields.entries) ...{
            '$name inside a section': (field: field, isInSection: true, isBordered: false),
            '$name on its own': (field: field, isInSection: false, isBordered: true),
          },
          'plain text field on its own': (
            field: const PlatformTextField(
              label: 'Email',
              cupertinoTextFieldData: CupertinoTextFieldData(style: .plain),
            ),
            isInSection: false,
            isBordered: false,
          ),
        },
        outline: (tester, example) async {
          await pumpInPlatformScaffold(
            tester,
            example.isInSection ? PlatformFormSection(children: [example.field]) : example.field,
          );

          final decoration = tester
              .widget<CupertinoTextField>(find.byType(CupertinoTextField))
              .decoration;
          check(decoration?.border != null).equals(example.isBordered);
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario('keeps its own height outside a section')
      .runOutlineWidgets(
        examples: _fields,
        outline: (tester, field) async {
          await pumpPlatformWidget(
            tester,
            PlatformScaffold(
              body: Center(child: SizedBox(width: 300, child: field)),
            ),
          );

          check(tester.getSize(find.byWidget(field)).height)
              .equals(tester.getSize(find.byType(CupertinoTextField)).height);
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario("lines up with the section's header inside a section")
      .runOutlineWidgets(
        examples: _fields,
        outline: (tester, field) async {
          await pumpInPlatformScaffold(
            tester,
            PlatformFormSection(header: const Text('Account'), children: [field]),
          );

          check(tester.getTopLeft(find.byType(TextField)).dx)
              .equals(tester.getTopLeft(find.text('Account')).dx);
        },
        variant: androidOnly,
      );
}
