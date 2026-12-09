import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:flutter/semantics.dart' show SemanticsData;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show TextField;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../support/support.dart';

const _label = 'Email';
const _message = 'Already taken';
const _box = BoxDecoration(border: Border.fromBorderSide(BorderSide()));

/// A keyboard setting only one look reads, from where it's set to what the keyboard gets.
typedef _KeyboardSetting = ({PlatformTextField field, String key, Object value});

BoxDecoration? _drawnDecoration(WidgetTester tester) =>
    tester.widget<CupertinoTextField>(find.byType(CupertinoTextField)).decoration;

SemanticsData _fieldNode() => find.semantics
    .byPredicate((node) => node.getSemanticsData().flagsCollection.isTextField)
    .evaluate()
    .single
    .getSemanticsData();

Future<void> _checkKeyboardGets(WidgetTester tester, _KeyboardSetting setting) async {
  await pumpInPlatformScaffold(tester, setting.field);
  await tester.showKeyboard(find.byType(PlatformTextField));

  check(tester.testTextInput.setClientArgs?[setting.key]).equals(setting.value);
}

void main() {
  final feature = BddFeature('PlatformTextField');

  Bdd(feature).scenario('draws a decoration it was given instead').runWidgets((tester) async {
    await pumpPlatformWidget(
      tester,
      const PlatformTextField(cupertinoTextFieldData: CupertinoTextFieldData(decoration: _box)),
    );

    check(_drawnDecoration(tester)).equals(_box);
  }, variant: iosOnly);

  Bdd(feature)
      .scenario('draws as a row inside a section, and in its style outside one')
      .runOutlineWidgets(
        examples: {
          'inside a section': (
            field: const PlatformTextField(),
            isInSection: true,
            isBordered: false,
          ),
          'with a decoration, inside a section': (
            field: const PlatformTextField(
              cupertinoTextFieldData: CupertinoTextFieldData(decoration: _box),
            ),
            isInSection: true,
            isBordered: false,
          ),
          'on its own': (field: const PlatformTextField(), isInSection: false, isBordered: true),
          'plain, on its own': (
            field: const PlatformTextField(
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

          check(_drawnDecoration(tester)?.border != null).equals(example.isBordered);
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario("shows an invalid validity's message under the field")
      .runWidgets((tester) async {
        await pumpInPlatformScaffold(tester, const PlatformTextField(validity: .invalid(_message)));

        check(tester.getRect(find.text(_message)).top)
            .isGreaterOrEqual(tester.getRect(find.byType(EditableText)).bottom);
      });

  Bdd(feature).scenario('shows no error while disabled').runWidgets((tester) async {
    await pumpInPlatformScaffold(tester, const PlatformTextField(validity: .invalid(_message)));
    final enabledErrors = find.text(_message).evaluate().length;

    await pumpInPlatformScaffold(
      tester,
      const PlatformTextField(validity: .invalid(_message), isEnabled: false),
    );

    check(because: 'enabled', enabledErrors).equals(1);
    check(because: 'disabled', find.text(_message).evaluate()).isEmpty;
  });

  Bdd(feature).scenario("keeps what's typed when a validity arrives").runWidgets((tester) async {
    await pumpInPlatformScaffold(tester, const PlatformTextField());
    await tester.enterText(find.byType(EditableText), 'ada');

    await pumpInPlatformScaffold(tester, const PlatformTextField(validity: .invalid(_message)));

    check(tester.widget<EditableText>(find.byType(EditableText)).controller.text).equals('ada');
  });

  Bdd(feature)
      .scenario("reads the label to screen readers as the field's name, empty or filled")
      .runOutlineWidgets(
        examples: {'without a hint': null, 'with a hint': 'name@example.com'},
        outline: (tester, hintText) async {
          final semantics = tester.ensureSemantics();
          await pumpInPlatformScaffold(
            tester,
            PlatformTextField(label: _label, hintText: hintText),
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

  Bdd(feature)
      .scenario("lines up with the section's header inside a section")
      .runWidgets((tester) async {
        await pumpInPlatformScaffold(
          tester,
          const PlatformFormSection(header: Text('Account'), children: [PlatformTextField()]),
        );

        check(tester.getTopLeft(find.byType(TextField)).dx)
            .equals(tester.getTopLeft(find.text('Account')).dx);
      }, variant: androidOnly);

  Bdd(feature).scenario('keeps its own height outside a section').runWidgets((tester) async {
    await pumpPlatformWidget(
      tester,
      const PlatformScaffold(
        body: Center(
          child: SizedBox(width: 300, child: PlatformTextField(validity: .valid())),
        ),
      ),
    );

    check(tester.getSize(find.byType(PlatformTextField)).height)
        .equals(tester.getSize(find.byType(CupertinoTextField)).height);
  }, variant: iosOnly);

  Bdd(feature)
      .scenario('sends an iOS-only keyboard setting from its record, or the flat one it replaces')
      .runOutlineWidgets<_KeyboardSetting>(
        examples: {
          'smart dashes': (
            field: const PlatformTextField(
              cupertinoTextFieldData: CupertinoTextFieldData(smartDashesType: .disabled),
            ),
            key: 'smartDashesType',
            value: '0',
          ),
          'smart dashes, flat': (
            field: const PlatformTextField(smartDashesType: .disabled),
            key: 'smartDashesType',
            value: '0',
          ),
          'smart quotes': (
            field: const PlatformTextField(
              cupertinoTextFieldData: CupertinoTextFieldData(smartQuotesType: .disabled),
            ),
            key: 'smartQuotesType',
            value: '0',
          ),
          'smart quotes, flat': (
            field: const PlatformTextField(smartQuotesType: .disabled),
            key: 'smartQuotesType',
            value: '0',
          ),
          'keyboard appearance': (
            field: const PlatformTextField(
              cupertinoTextFieldData: CupertinoTextFieldData(keyboardAppearance: .dark),
            ),
            key: 'keyboardAppearance',
            value: 'Brightness.dark',
          ),
          'keyboard appearance, flat': (
            field: const PlatformTextField(keyboardAppearance: .dark),
            key: 'keyboardAppearance',
            value: 'Brightness.dark',
          ),
          'inline prediction': (
            field: const PlatformTextField(
              cupertinoTextFieldData: CupertinoTextFieldData(enableInlinePrediction: true),
            ),
            key: 'enableInlinePrediction',
            value: true,
          ),
          'inline prediction, flat': (
            field: const PlatformTextField(enableInlinePrediction: true),
            key: 'enableInlinePrediction',
            value: true,
          ),
        },
        outline: _checkKeyboardGets,
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario(
        'sends an Android-only keyboard setting from its record, or the flat one it replaces',
      )
      .runOutlineWidgets<_KeyboardSetting>(
        examples: {
          'suggestions': (
            field: const PlatformTextField(
              materialTextFieldData: MaterialTextFieldData(enableSuggestions: false),
            ),
            key: 'enableSuggestions',
            value: false,
          ),
          'suggestions, flat': (
            field: const PlatformTextField(enableSuggestions: false),
            key: 'enableSuggestions',
            value: false,
          ),
          'personalised learning': (
            field: const PlatformTextField(
              materialTextFieldData: MaterialTextFieldData(enableIMEPersonalizedLearning: false),
            ),
            key: 'enableIMEPersonalizedLearning',
            value: false,
          ),
          'personalised learning, flat': (
            field: const PlatformTextField(enableIMEPersonalizedLearning: false),
            key: 'enableIMEPersonalizedLearning',
            value: false,
          ),
        },
        outline: _checkKeyboardGets,
        variant: androidOnly,
      );
}
