// Named after what it tests, across both fields and the section.
// ignore_for_file: prefer-match-file-name

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show
        InputBorder,
        InputDecoration,
        InputDecorationThemeData,
        InputDecorator,
        OutlineInputBorder,
        ThemeData,
        UnderlineInputBorder;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../support/support.dart';

const _fields = [PlatformTextField(label: 'Email'), PlatformTextFormField(label: 'Password')];

/// A field at rest, the way [InputDecorator] draws it: M3's 2 variants, Flutter's own underline, or
/// something else.
enum _Look() {
  outlined,
  filled,
  underline,
  other,
}

Iterable<InputDecoration> _decorations(WidgetTester tester) => tester
    .widgetList<InputDecorator>(find.byType(InputDecorator))
    .map((decorator) => decorator.decoration);

Iterable<_Look> _looks(WidgetTester tester) => _decorations(tester).map(
  (decoration) =>
      switch ((decoration.filled ?? false, decoration.enabledBorder ?? decoration.border)) {
        (false, OutlineInputBorder()) => _Look.outlined,
        (true, null || UnderlineInputBorder()) => _Look.filled,
        (false, null || UnderlineInputBorder()) => _Look.underline,
        _ => _Look.other,
      },
);

Future<void> _pump(WidgetTester tester, InputDecorationThemeData theme, Widget child) =>
    tester.pumpWidget(
      PlatformApp(
        materialAppData: MaterialAppData(theme: ThemeData(inputDecorationTheme: theme)),
        home: PlatformScaffold(body: child),
      ),
    );

void main() {
  final feature = BddFeature('Material field variant');

  Bdd(feature)
      .scenario("draws both fields outlined where the app's theme leaves the variant open")
      .runOutlineWidgets(
        examples: {
          'no theme': const InputDecorationThemeData(),
          'only an outlined error border': const InputDecorationThemeData(
            errorBorder: OutlineInputBorder(),
          ),
        },
        outline: (tester, theme) async {
          await _pump(tester, theme, const Column(children: _fields));

          check(_looks(tester)).deepEquals(const [_Look.outlined, _Look.outlined]);
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario("keeps the variant the app's theme picks")
      .runOutlineWidgets<({InputDecorationThemeData theme, _Look look})>(
        examples: {
          'filled': (theme: const InputDecorationThemeData(filled: true), look: .filled),
          'an underline': (
            theme: const InputDecorationThemeData(border: UnderlineInputBorder()),
            look: .underline,
          ),
          'underlined states': (
            theme: const InputDecorationThemeData(focusedBorder: UnderlineInputBorder()),
            look: .underline,
          ),
        },
        outline: (tester, example) async {
          await _pump(tester, example.theme, const Column(children: _fields));

          check(_looks(tester)).deepEquals([example.look, example.look]);
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario("draws every field in a section in the section's variant")
      .runOutlineWidgets<({MaterialTextFieldVariant variant, InputDecorationThemeData theme})>(
        examples: {
          'filled': (variant: .filled, theme: const InputDecorationThemeData()),
          'filled, in an outlined app': (
            variant: .filled,
            theme: const InputDecorationThemeData(border: OutlineInputBorder()),
          ),
          'outlined, in a filled app': (
            variant: .outlined,
            theme: const InputDecorationThemeData(filled: true),
          ),
          'outlined, in an underlined app': (
            variant: .outlined,
            theme: const InputDecorationThemeData(border: UnderlineInputBorder()),
          ),
        },
        outline: (tester, example) async {
          await _pump(
            tester,
            example.theme,
            PlatformFormSection(
              materialFormSectionData: MaterialFormSectionData(fieldVariant: example.variant),
              children: _fields,
            ),
          );

          final look = example.variant == .filled ? _Look.filled : _Look.outlined;
          check(_looks(tester)).deepEquals([look, look]);
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario('changes nothing when a section picks the variant the app already draws')
      .runOutlineWidgets<({MaterialTextFieldVariant variant, InputDecorationThemeData theme})>(
        examples: {
          'filled, borderless': (
            variant: .filled,
            theme: const InputDecorationThemeData(filled: true, border: InputBorder.none),
          ),
          'outlined, rounder': (
            variant: .outlined,
            theme: const InputDecorationThemeData(
              border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(12))),
            ),
          ),
        },
        outline: (tester, example) async {
          ({bool? filled, InputBorder? border}) shape(InputDecoration decoration) =>
              (filled: decoration.filled, border: decoration.border);

          await _pump(tester, example.theme, const Column(children: _fields));
          final outside = _decorations(tester).map(shape).toList(growable: false);
          await _pump(
            tester,
            example.theme,
            PlatformFormSection(
              materialFormSectionData: MaterialFormSectionData(fieldVariant: example.variant),
              children: _fields,
            ),
          );

          check(_decorations(tester).map(shape)).deepEquals(outside);
        },
        variant: androidOnly,
      );
}
