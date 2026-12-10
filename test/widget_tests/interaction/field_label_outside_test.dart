// Named after what it tests, across both fields.
// ignore_for_file: prefer-match-file-name

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTextField;
import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/semantics.dart' show SemanticsData;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show IconButton, Icons, InputDecorator;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../support/support.dart';

const _label = 'Email';
const _hint = 'name@example.com';
const _message = 'Already taken';
const _toggleTooltip = 'Show password';

/// What a scenario changes about a field.
typedef _Setup = ({String? hintText, bool isEnabled, bool hasError, Widget? suffix});

const _Setup _resting = (hintText: _hint, isEnabled: true, hasError: false, suffix: null);

String? _failing(String? _) => _message;

final _fields = <String, Widget Function(_Setup setup)>{
  'text field': (setup) => PlatformTextField(
    label: _label,
    hintText: setup.hintText,
    labelPosition: .outside,
    isEnabled: setup.isEnabled,
    validity: setup.hasError ? const .invalid(_message) : null,
    suffix: setup.suffix,
  ),
  'text form field': (setup) => PlatformTextFormField(
    label: _label,
    hintText: setup.hintText,
    labelPosition: .outside,
    isEnabled: setup.isEnabled,
    validator: setup.hasError ? _failing : null,
    autovalidateMode: .always,
    materialTextFormFieldData: MaterialTextFormFieldData(suffixIcon: setup.suffix),
  ),
};

/// Each field on its own and inside a section.
final _placements = {
  for (final MapEntry(key: name, value: field) in _fields.entries) ...{
    '$name on its own': field(_resting),
    '$name in a section': PlatformFormSection(children: [field(_resting)]),
  },
};

/// The field's own box, where the label sits when it's inside.
Finder get _fieldBox => switch (designLanguage) {
  .material => find.byType(InputDecorator),
  .cupertino => find.byType(CupertinoTextField),
};

/// What reaches the platform: a node merged into its parent is read as part of it.
Iterable<SemanticsData> _readNodes() => find.semantics
    .byPredicate((node) => !node.isMergedIntoParent)
    .evaluate()
    .map((node) => node.getSemanticsData());

Color? _labelColor(WidgetTester tester) =>
    tester.renderObject<RenderParagraph>(find.text(_label)).text.style?.color;

void main() {
  final feature = BddFeature('A label outside the field');

  Bdd(feature)
      .scenario('keeps the label out of the field, even without a hint')
      .runOutlineWidgets(
        examples: {
          for (final MapEntry(key: name, value: field) in _fields.entries)
            name: field((hintText: null, isEnabled: true, hasError: false, suffix: null)),
        },
        outline: (tester, field) async {
          await pumpInPlatformScaffold(tester, field);

          check(because: 'the label is drawn somewhere', find.text(_label).evaluate()).isNotEmpty;
          check(find.descendant(of: _fieldBox, matching: find.text(_label)).evaluate()).isEmpty;
        },
      );

  Bdd(feature)
      .scenario('puts the label above the field, lined up with its box')
      .runOutlineWidgets(
        examples: _placements,
        outline: (tester, placement) async {
          await pumpInPlatformScaffold(tester, placement);

          final box = tester.getRect(find.byType(InputDecorator));
          final label = tester.getRect(find.text(_label));
          check(label.bottom).isLessOrEqual(box.top);
          check(label.left).isGreaterOrEqual(box.left);
          check(
            because: 'it lines up with the box, not the text',
            label.left,
          ).isLessThan(tester.getRect(find.text(_hint)).left);
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario('puts the label before the field, centred on it')
      .runOutlineWidgets(
        examples: _placements,
        outline: (tester, placement) async {
          await pumpInPlatformScaffold(tester, placement);

          final cupertinoTextField = tester.getRect(find.byType(CupertinoTextField));
          final label = tester.getRect(find.text(_label));
          check(label.right).isLessOrEqual(cupertinoTextField.left);
          check((label.center.dy - cupertinoTextField.center.dy).abs()).isLessThan(0.5);
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario("keeps the label clear of the field's border off a section")
      .runOutlineWidgets(
        examples: {for (final MapEntry(key: name, value: field) in _fields.entries) name: field},
        outline: (tester, field) async {
          await pumpInPlatformScaffold(tester, field(_resting));

          check(
            tester.getRect(find.byType(CupertinoTextField)).left -
                tester.getRect(find.text(_label)).right,
          ).isGreaterThan(0);
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario("reads the label to screen readers once, as the field's name, empty or filled")
      .runOutlineWidgets(
        examples: _placements,
        outline: (tester, placement) async {
          final semantics = tester.ensureSemantics();
          await pumpInPlatformScaffold(tester, placement);
          final empty = _readNodes().toList(growable: false);

          await tester.enterText(find.byType(EditableText), 'ada@example.com');
          await tester.pump();
          final filled = _readNodes().toList(growable: false);
          semantics.dispose();

          for (final nodes in [empty, filled]) {
            check(nodes.singleWhere((data) => data.flagsCollection.isTextField).label)
                .contains(_label);
            check(
              because: 'the label is heard once',
              nodes.fold(0, (count, data) => count + _label.allMatches(data.label).length),
            ).equals(1);
          }
        },
      );

  Bdd(feature)
      .scenario('keeps a trailing button as a stop of its own')
      .runOutlineWidgets(
        examples: {for (final MapEntry(key: name, value: field) in _fields.entries) name: field},
        outline: (tester, field) async {
          final semantics = tester.ensureSemantics();
          await pumpInPlatformScaffold(
            tester,
            field((
              hintText: _hint,
              isEnabled: true,
              hasError: false,
              suffix: const IconButton(
                icon: Icon(Icons.visibility),
                tooltip: _toggleTooltip,
                onPressed: noop,
              ),
            )),
          );
          final toggles = _readNodes()
              .where((data) => data.tooltip == _toggleTooltip && data.flagsCollection.isButton)
              .toList(growable: false);
          semantics.dispose();

          check(toggles).length.equals(1);
          check(
            because: "it isn't folded into the field",
            toggles.single.flagsCollection.isTextField,
          ).isFalse;
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario('keeps the label one colour through focus and error')
      .runOutlineWidgets(
        examples: {for (final MapEntry(key: name, value: field) in _fields.entries) name: field},
        outline: (tester, field) async {
          await pumpInPlatformScaffold(tester, field(_resting));
          final resting = _labelColor(tester);

          await tester.tap(find.byType(EditableText));
          await pumpTransition(tester);
          final focused = _labelColor(tester);

          await pumpInPlatformScaffold(
            tester,
            field((hintText: _hint, isEnabled: true, hasError: true, suffix: null)),
          );
          await pumpTransition(tester);
          final inError = _labelColor(tester);

          check(because: 'an error shows', find.text(_message).evaluate()).isNotEmpty;
          check(focused).equals(resting);
          check(inError).equals(resting);
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario('fades the label with a disabled field')
      .runOutlineWidgets(
        examples: {for (final MapEntry(key: name, value: field) in _fields.entries) name: field},
        outline: (tester, field) async {
          await pumpInPlatformScaffold(tester, field(_resting));
          final enabled = _labelColor(tester)!;

          await pumpInPlatformScaffold(
            tester,
            field((hintText: _hint, isEnabled: false, hasError: false, suffix: null)),
          );
          await pumpTransition(tester);

          check(_labelColor(tester)!.a).isLessThan(enabled.a);
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario("asserts a label outside a PlatformTextField that's given none")
      .runWidgets((tester) async {
        check(() => PlatformTextField(labelPosition: .outside)).throws<AssertionError>();
      }, variant: androidOnly);

  Bdd(feature)
      .scenario('asserts a label outside an expanding PlatformTextField, which sits in no row')
      .runWidgets((tester) async {
        await pumpInPlatformScaffold(
          tester,
          const SizedBox(
            height: 200,
            child: PlatformTextField(
              label: _label,
              labelPosition: .outside,
              expands: true,
              maxLines: null,
            ),
          ),
        );

        check(tester.takeException()).isA<AssertionError>();
      }, variant: iosOnly);
}
