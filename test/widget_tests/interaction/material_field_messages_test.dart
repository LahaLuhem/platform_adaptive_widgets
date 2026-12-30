import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show Icons, InputDecorationThemeData, TextField, ThemeData;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../support/support.dart';

const _label = 'Email';
const _message = 'Already taken';
const _long = 'Use 3 to 20 letters, numbers or underscores, starting with a letter';
const _ownIcon = Icon(Icons.visibility);

final _formKey = GlobalKey<FormState>();

/// One moment of a field's life, from pumping it to checking or resetting it.
typedef _Step = Future<void> Function(WidgetTester tester);

String? _failing(String? _) => _message;

Finder get _errorIcon => find.byIcon(Icons.error);

Future<void> _pump(
  WidgetTester tester,
  Widget field, {
  InputDecorationThemeData inputDecorationThemeData = const InputDecorationThemeData(),
  Locale? locale,
}) => pumpInPlatformScaffold(
  tester,
  Form(
    key: _formKey,
    child: Align(
      alignment: .topCenter,
      child: SizedBox(width: 200, child: field),
    ),
  ),
  materialTheme: ThemeData(inputDecorationTheme: inputDecorationThemeData),
  locale: locale,
);

Future<void> _validate(WidgetTester tester) async {
  _formKey.currentState!.validate();
  await pumpTransition(tester);
}

Future<void> _reset(WidgetTester tester) async {
  _formKey.currentState!.reset();
  await pumpTransition(tester);
}

double _height(WidgetTester tester) => tester.getSize(find.byType(TextField)).height;

({int count, bool isCut}) _lines(WidgetTester tester, String text) {
  final paragraph = tester.renderObject<RenderParagraph>(find.text(text));
  final lineHeight = paragraph.getFullHeightForCaret(const TextPosition(offset: 0));

  return (count: (paragraph.size.height / lineHeight).round(), isCut: paragraph.didExceedMaxLines);
}

void main() {
  final feature = BddFeature('Material field messages');

  Bdd(feature)
      .scenario("shows an error icon while a text field's validity is invalid")
      .runWidgets((tester) async {
        await _pump(tester, const PlatformTextField(label: _label, validity: .invalid(_message)));
        final whileInvalid = _errorIcon.evaluate().length;

        await _pump(tester, const PlatformTextField(label: _label, validity: .valid()));

        check(because: 'invalid', whileInvalid).equals(1);
        check(because: 'valid', _errorIcon.evaluate()).isEmpty;
      }, variant: androidOnly);

  Bdd(feature)
      .scenario("shows an error icon while a form field's validator fails")
      .runWidgets((tester) async {
        await _pump(tester, const PlatformTextFormField(label: _label, validator: _failing));
        await _validate(tester);
        final whileFailing = _errorIcon.evaluate().length;

        await _reset(tester);

        check(because: 'failing', whileFailing).equals(1);
        check(because: 'reset', _errorIcon.evaluate()).isEmpty;
      }, variant: androidOnly);

  Bdd(feature)
      .scenario("names the error icon in the app's language, as M3 asks")
      .runOutlineWidgets<({Locale locale, String word})>(
        examples: {
          'a language': (locale: const Locale('nl'), word: 'Fout'),
          'a script that writes it differently': (
            locale: const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
            word: '錯誤',
          ),
          'a region that writes it differently': (locale: const Locale('zh', 'TW'), word: '錯誤'),
          'a language with no word here': (locale: const Locale('cy'), word: 'Error'),
        },
        outline: (tester, row) async {
          await _pump(
            tester,
            const PlatformTextField(label: _label, validity: .invalid(_message)),
            locale: row.locale,
          );

          check(readNodes().map((data) => data.label)).contains(row.word);
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario("still tells the caller's own statesController a form field's states")
      .runWidgets((tester) async {
        final statesController = WidgetStatesController();
        addTearDown(statesController.dispose);
        await _pump(
          tester,
          PlatformTextFormField(
            label: _label,
            validator: _failing,
            materialTextFormFieldData: MaterialTextFormFieldData(
              statesController: statesController,
            ),
          ),
        );
        await _validate(tester);

        check(statesController.value).contains(WidgetState.error);
        check(_errorIcon.evaluate()).isNotEmpty;
      }, variant: androidOnly);

  Bdd(feature)
      .scenario("tells the statesController the app swaps in a form field's states")
      .runWidgets((tester) async {
        late WidgetStatesController statesController;
        for (var i = 0; i < 2; i++) {
          statesController = WidgetStatesController();
          addTearDown(statesController.dispose);
          await _pump(
            tester,
            PlatformTextFormField(
              label: _label,
              validator: _failing,
              materialTextFormFieldData: MaterialTextFormFieldData(
                statesController: statesController,
              ),
            ),
          );
        }
        await _validate(tester);

        check(statesController.value).contains(WidgetState.error);
        check(_errorIcon.evaluate()).isNotEmpty;
      }, variant: androidOnly);

  Bdd(feature)
      .scenario('keeps its own trailing icon over the error icon')
      .runOutlineWidgets(
        examples: {
          'text field': const PlatformTextField(
            label: _label,
            suffix: _ownIcon,
            validity: .invalid(_message),
          ),
          'text form field': const PlatformTextFormField(
            label: _label,
            validator: _failing,
            autovalidateMode: .always,
            materialTextFormFieldData: MaterialTextFormFieldData(suffixIcon: _ownIcon),
          ),
        },
        outline: (tester, field) async {
          await _pump(tester, field);
          await pumpTransition(tester);

          check(because: 'an error shows', find.text(_message).evaluate()).isNotEmpty;
          check(find.byWidget(_ownIcon).evaluate()).isNotEmpty;
          check(_errorIcon.evaluate()).isEmpty;
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario('keeps its height as an error comes and goes')
      .runOutlineWidgets<List<_Step>>(
        examples: {
          'text field': [
            (tester) => _pump(tester, const PlatformTextField(label: _label, validity: .valid())),
            (tester) =>
                _pump(tester, const PlatformTextField(label: _label, validity: .invalid(_message))),
            (tester) => _pump(tester, const PlatformTextField(label: _label, validity: .valid())),
          ],
          'text form field': [
            (tester) =>
                _pump(tester, const PlatformTextFormField(label: _label, validator: _failing)),
            _validate,
            _reset,
          ],
        },
        outline: (tester, steps) async {
          final heights = <double>[];
          final showsError = <bool>[];
          for (final step in steps) {
            await step(tester);
            heights.add(_height(tester));
            showsError.add(find.text(_message).evaluate().isNotEmpty);
          }

          check(because: 'the error came and went', showsError).deepEquals([false, true, false]);
          check(heights.toSet()).length.equals(1);
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario('keeps its supporting line while disabled')
      .runOutlineWidgets(
        examples: {
          'text field': (
            enabled: const PlatformTextField(label: _label, validity: .valid()),
            disabled: const PlatformTextField(label: _label, validity: .valid(), isEnabled: false),
          ),
          'text form field': (
            enabled: const PlatformTextFormField(label: _label, validator: _failing),
            disabled: const PlatformTextFormField(
              label: _label,
              validator: _failing,
              isEnabled: false,
            ),
          ),
        },
        outline: (tester, example) async {
          await _pump(tester, example.enabled);
          final enabledHeight = _height(tester);

          await _pump(tester, example.disabled);

          check(_height(tester)).equals(enabledHeight);
        },
        variant: androidOnly,
      );

  // The line caps live in the decoration both fields share, so one field covers them.
  Bdd(feature)
      .scenario('wraps long errors and supporting text uncut')
      .runOutlineWidgets(
        examples: {
          'errors': const PlatformTextField(label: _label, validity: .invalid(_long)),
          'supporting text': const PlatformTextField(
            label: _label,
            materialTextFieldData: MaterialTextFieldData(helperText: _long),
          ),
        },
        outline: (tester, field) async {
          await _pump(tester, field);
          await pumpTransition(tester);
          final lines = _lines(tester, _long);

          check(lines.isCut).isFalse;
          check(lines.count).isGreaterThan(1);
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario("keeps the app theme's own line cap")
      .runOutlineWidgets(
        examples: {
          'errors': (
            field: const PlatformTextField(label: _label, validity: .invalid(_long)),
            inputDecorationThemeData: const InputDecorationThemeData(errorMaxLines: 2),
          ),
          'supporting text': (
            field: const PlatformTextField(
              label: _label,
              materialTextFieldData: MaterialTextFieldData(helperText: _long),
            ),
            inputDecorationThemeData: const InputDecorationThemeData(helperMaxLines: 2),
          ),
        },
        outline: (tester, example) async {
          await _pump(
            tester,
            example.field,
            inputDecorationThemeData: example.inputDecorationThemeData,
          );

          check(_lines(tester, _long).count).equals(2);
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario('keeps no line under a field that never shows a message')
      .runOutlineWidgets(
        examples: {
          'text field': (
            without: const PlatformTextField(label: _label),
            withMessages: const PlatformTextField(label: _label, validity: .valid()),
          ),
          'text form field': (
            without: const PlatformTextFormField(label: _label),
            withMessages: const PlatformTextFormField(label: _label, validator: _failing),
          ),
        },
        outline: (tester, example) async {
          await _pump(tester, example.withMessages);
          final heightWithMessages = _height(tester);

          await _pump(tester, example.without);

          check(_height(tester)).isLessThan(heightWithMessages);
        },
        variant: androidOnly,
      );
}
