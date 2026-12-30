import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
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

void main() {
  final feature = BddFeature('PlatformTextFormField');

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

  // Material floats the label over the hint by itself.
  Bdd(feature)
      .scenario('shows its hint in the field, or its label without one')
      .runOutlineWidgets<({String? hintText, String shown})>(
        examples: const {
          'a hint': (hintText: 'name@example.com', shown: 'name@example.com'),
          'no hint': (hintText: null, shown: _label),
        },
        outline: (tester, row) async {
          await pumpInPlatformScaffold(
            tester,
            PlatformTextFormField(label: _label, hintText: row.hintText),
          );

          // Once, so not beside the field as well.
          check(find.text(row.shown).evaluate()).length.equals(1);
        },
        variant: iosOnly,
      );
}
