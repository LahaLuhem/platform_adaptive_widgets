// Named after the widget it tests, not after its helper enum.
// ignore_for_file: prefer-match-file-name

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:flutter/semantics.dart' show SemanticsData;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TextFormField;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

const _label = 'Email';
const _message = 'Enter a valid email address';
const _otherKey = Key('other');

String? _alwaysInvalid(String? _) => _message;

/// The ways an error reaches a field. The form's auto-validation only redraws it once another field
/// changes.
enum _ValidationPath() {
  ownAutovalidation,
  formValidate,
  formAutovalidation,
}

SemanticsData _fieldNode() => find.semantics
    .byPredicate((node) => node.getSemanticsData().flagsCollection.isTextField)
    .evaluate()
    .single
    .getSemanticsData();

void main() {
  final feature = BddFeature('PlatformTextFormField');

  Bdd(feature)
      .scenario('draws as a row inside a section, and as a bordered field outside one')
      .runOutlineWidgets(
        examples: {'inside a section': true, 'on its own': false},
        outline: (tester, isInSection) async {
          const field = PlatformTextFormField(label: _label);
          await pumpInPlatformScaffold(
            tester,
            isInSection ? const PlatformFormSection(children: [field]) : field,
          );

          final border = tester
              .widget<CupertinoTextField>(find.byType(CupertinoTextField))
              .decoration
              ?.border;
          check(border == null).equals(isInSection);
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario("shows a failing validator's message under the field")
      .runWidgets((tester) async {
        final formKey = GlobalKey<FormState>();
        await pumpInPlatformScaffold(
          tester,
          Form(
            key: formKey,
            child: const PlatformTextFormField(label: _label, validator: _alwaysInvalid),
          ),
        );

        formKey.currentState!.validate();
        await pumpTransition(tester);

        check(tester.getRect(find.text(_message)).top)
            .isGreaterOrEqual(tester.getRect(find.byType(EditableText)).bottom);
      });

  Bdd(feature)
      .scenario('shows no error on a disabled field')
      .runOutlineWidgets(
        examples: {for (final path in _ValidationPath.values) path.name: path},
        outline: (tester, path) async {
          final formKey = GlobalKey<FormState>();
          await pumpInPlatformScaffold(
            tester,
            Form(
              key: formKey,
              autovalidateMode: path == .formAutovalidation ? .always : .disabled,
              child: Column(
                children: [
                  PlatformTextFormField(
                    label: _label,
                    initialValue: 'ada@',
                    isEnabled: false,
                    validator: _alwaysInvalid,
                    autovalidateMode: path == .ownAutovalidation ? .always : .disabled,
                  ),
                  const PlatformTextFormField(widgetKey: _otherKey, label: 'Name'),
                ],
              ),
            ),
          );

          switch (path) {
            case .ownAutovalidation:
              break;
            case .formValidate:
              formKey.currentState!.validate();
            case .formAutovalidation:
              await tester.enterText(find.byKey(_otherKey), 'Ada');
          }
          await tester.pump();

          check(find.text(_message).evaluate()).isEmpty;
        },
      );

  Bdd(feature)
      .scenario("reads the label to screen readers as the field's name, empty or filled")
      .runOutlineWidgets(
        examples: {'without a hint': null, 'with a hint': 'name@example.com'},
        outline: (tester, hintText) async {
          final semantics = tester.ensureSemantics();
          await pumpInPlatformScaffold(
            tester,
            PlatformTextFormField(label: _label, hintText: hintText),
          );
          final emptyLabel = _fieldNode().label;

          await tester.enterText(find.byType(EditableText), 'ada@example.com');
          await tester.pump();
          final filledLabel = _fieldNode().label;
          semantics.dispose();

          check(emptyLabel).contains(_label);
          check(filledLabel).contains(_label);
        },
      );

  Bdd(feature).scenario('keeps its own height outside a section').runWidgets((tester) async {
    await pumpPlatformWidget(
      tester,
      const PlatformScaffold(
        body: Center(
          child: SizedBox(width: 300, child: PlatformTextFormField(label: _label)),
        ),
      ),
    );

    check(tester.getSize(find.byType(PlatformTextFormField)).height)
        .equals(tester.getSize(find.byType(CupertinoTextField)).height);
  }, variant: iosOnly);

  Bdd(feature)
      .scenario("lines up with the section's header inside a section")
      .runWidgets((tester) async {
        await pumpInPlatformScaffold(
          tester,
          const PlatformFormSection(
            header: Text('Account'),
            children: [PlatformTextFormField(label: _label)],
          ),
        );

        check(tester.getTopLeft(find.byType(TextFormField)).dx)
            .equals(tester.getTopLeft(find.text('Account')).dx);
      }, variant: androidOnly);
}
