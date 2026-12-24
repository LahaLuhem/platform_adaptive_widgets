import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show InputDecoration, InputDecorator, TextField;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

const _label = 'Email';
const _message = 'Already taken';
const _box = BoxDecoration(border: Border.fromBorderSide(BorderSide()));

/// A keyboard setting only one look reads: where it's set, and how to read it off the [T] built.
typedef _KeyboardSetting<T> = ({
  PlatformTextField field,
  Object? Function(T built) read,
  Object expected,
});

/// What the field draws its box from, on either look.
Object? _drawnBox(WidgetTester tester) => switch (designLanguage) {
  .material => tester.widget<InputDecorator>(find.byType(InputDecorator)).decoration,
  .cupertino => tester.widget<CupertinoTextField>(find.byType(CupertinoTextField)).decoration,
};

/// [name] set through its record, and through the deprecated flat setting it replaces.
Map<String, _KeyboardSetting<T>> _recordAndFlat<T>(
  String name, {
  required PlatformTextField record,
  required PlatformTextField flat,
  required Object? Function(T built) read,
  required Object expected,
}) => {
  name: (field: record, read: read, expected: expected),
  '$name, flat': (field: flat, read: read, expected: expected),
};

Future<void> _checkBuiltGets<T extends Widget>(
  WidgetTester tester,
  _KeyboardSetting<T> setting,
) async {
  await pumpInPlatformScaffold(tester, setting.field);

  check(setting.read(tester.widget<T>(find.byType(T)))).equals(setting.expected);
}

void main() {
  final feature = BddFeature('PlatformTextField');

  Bdd(feature)
      .scenario('draws the same with or without a deprecated decoration')
      .runWidgets((tester) async {
        await pumpInPlatformScaffold(tester, const PlatformTextField(label: _label));
        final plain = _drawnBox(tester);

        await pumpInPlatformScaffold(
          tester,
          const PlatformTextField(
            label: _label,
            materialTextFieldData: MaterialTextFieldData(decoration: InputDecoration(filled: true)),
            cupertinoTextFieldData: CupertinoTextFieldData(decoration: _box),
          ),
        );

        check(_drawnBox(tester)).equals(plain);
      });

  Bdd(feature)
      .scenario("shows an invalid validity's message under the field")
      .runWidgets((tester) async {
        await pumpInPlatformScaffold(
          tester,
          const PlatformTextField(label: _label, validity: .invalid(_message)),
        );

        check(tester.getRect(find.text(_message)).top)
            .isGreaterOrEqual(tester.getRect(find.byType(EditableText)).bottom);
      });

  Bdd(feature).scenario('shows no error while disabled').runWidgets((tester) async {
    await pumpInPlatformScaffold(
      tester,
      const PlatformTextField(label: _label, validity: .invalid(_message), isEnabled: false),
    );
    await pumpTransition(tester);

    check(find.text(_message).evaluate()).isEmpty;
  });

  Bdd(feature).scenario("keeps what's typed when a validity arrives").runWidgets((tester) async {
    await pumpInPlatformScaffold(tester, const PlatformTextField(label: _label));
    await tester.enterText(find.byType(EditableText), 'ada');

    await pumpInPlatformScaffold(
      tester,
      const PlatformTextField(label: _label, validity: .invalid(_message)),
    );

    check(tester.widget<EditableText>(find.byType(EditableText)).controller.text).equals('ada');
  }, variant: iosOnly);

  Bdd(feature)
      .scenario('hands its field an iOS-only keyboard setting from its record or the flat one')
      .runOutlineWidgets<_KeyboardSetting<CupertinoTextField>>(
        examples: {
          ..._recordAndFlat(
            'smart dashes',
            record: const PlatformTextField(
              label: _label,
              cupertinoTextFieldData: CupertinoTextFieldData(smartDashesType: .disabled),
            ),
            flat: const PlatformTextField(label: _label, smartDashesType: .disabled),
            read: (built) => built.smartDashesType,
            expected: SmartDashesType.disabled,
          ),
          ..._recordAndFlat(
            'smart quotes',
            record: const PlatformTextField(
              label: _label,
              cupertinoTextFieldData: CupertinoTextFieldData(smartQuotesType: .disabled),
            ),
            flat: const PlatformTextField(label: _label, smartQuotesType: .disabled),
            read: (built) => built.smartQuotesType,
            expected: SmartQuotesType.disabled,
          ),
          ..._recordAndFlat(
            'keyboard appearance',
            record: const PlatformTextField(
              label: _label,
              cupertinoTextFieldData: CupertinoTextFieldData(keyboardAppearance: .dark),
            ),
            flat: const PlatformTextField(label: _label, keyboardAppearance: .dark),
            read: (built) => built.keyboardAppearance,
            expected: Brightness.dark,
          ),
          ..._recordAndFlat(
            'inline prediction',
            record: const PlatformTextField(
              label: _label,
              cupertinoTextFieldData: CupertinoTextFieldData(enableInlinePrediction: true),
            ),
            flat: const PlatformTextField(label: _label, enableInlinePrediction: true),
            read: (built) => built.enableInlinePrediction,
            expected: true,
          ),
        },
        outline: _checkBuiltGets<CupertinoTextField>,
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario('hands its field an Android-only keyboard setting from its record or the flat one')
      .runOutlineWidgets<_KeyboardSetting<TextField>>(
        examples: {
          ..._recordAndFlat(
            'suggestions',
            record: const PlatformTextField(
              label: _label,
              materialTextFieldData: MaterialTextFieldData(enableSuggestions: false),
            ),
            flat: const PlatformTextField(label: _label, enableSuggestions: false),
            read: (built) => built.enableSuggestions,
            expected: false,
          ),
          ..._recordAndFlat(
            'personalised learning',
            record: const PlatformTextField(
              label: _label,
              materialTextFieldData: MaterialTextFieldData(enableIMEPersonalizedLearning: false),
            ),
            flat: const PlatformTextField(label: _label, enableIMEPersonalizedLearning: false),
            read: (built) => built.enableIMEPersonalizedLearning,
            expected: false,
          ),
        },
        outline: _checkBuiltGets<TextField>,
        variant: androidOnly,
      );
}
