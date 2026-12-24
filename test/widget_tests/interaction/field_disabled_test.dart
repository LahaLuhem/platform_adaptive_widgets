// Named after what it tests, across both fields.
// ignore_for_file: prefer-match-file-name

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoButton, CupertinoIcons, CupertinoTextField, CupertinoTheme, CupertinoThemeData;
import 'package:flutter/foundation.dart' show listEquals;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../support/support.dart';

const _buttonLabel = 'Show';
const _prefixIconData = CupertinoIcons.lock;
const _buttonIconData = CupertinoIcons.eye;
const _appIconColour = Color(0xFFFF8800);
const _platformButton = PlatformButton(emphasis: .low, onPressed: noop, child: Text(_buttonLabel));

/// What sits in a field and can be disabled by itself too.
final _suffixBuildersByName = <String, Widget Function({required bool isEnabled})>{
  'button': ({required isEnabled}) => PlatformButton(
    emphasis: .low,
    onPressed: noop,
    // Left live, it would keep the button enabled.
    onLongPress: noop,
    isEnabled: isEnabled,
    child: const Text(_buttonLabel),
  ),
  'menu': ({required isEnabled}) => PlatformMenuPicker(
    items: const {'kg', 'lb'},
    leadingIcon: const Icon(Icons.scale),
    isEnabled: isEnabled,
    materialMenuPickerData: const MaterialMenuPickerData.iconButton(),
    cupertinoMenuPickerData: const CupertinoMenuPickerData.iconButton(),
  ),
};

Future<void> _pumpFieldWith(WidgetTester tester, Widget suffixWidget, {required bool isEnabled}) =>
    pumpInPlatformScaffold(
      tester,
      PlatformFormSection(
        children: [
          PlatformTextField(label: 'Password', isEnabled: isEnabled, suffix: suffixWidget),
        ],
      ),
    );

Future<void> _pumpFieldWithIcons(
  WidgetTester tester, {
  required bool isEnabled,
  Brightness brightness = .light,
}) => pumpPlatformWidget(
  tester,
  CupertinoTheme(
    data: CupertinoThemeData(brightness: brightness),
    child: PlatformScaffold(
      body: IconTheme(
        data: const IconThemeData(color: _appIconColour),
        child: PlatformTextField(
          label: 'Password',
          isEnabled: isEnabled,
          prefix: const Icon(_prefixIconData),
          suffix: const PlatformButton.iconOnly(
            emphasis: .low,
            label: _buttonLabel,
            onPressed: noop,
            icon: Icon(_buttonIconData),
          ),
        ),
      ),
    ),
  ),
);

/// Tabs once past [fieldWidget], then presses whatever has the focus.
Future<void> _checkTabSkips(WidgetTester tester, Widget fieldWidget) async {
  var nextButtonPressCount = 0;
  await pumpInPlatformScaffold(
    tester,
    Column(
      children: [
        fieldWidget,
        PlatformButton(
          emphasis: .low,
          onPressed: () => nextButtonPressCount++,
          child: const Text('Next'),
        ),
      ],
    ),
  );

  await tester.sendKeyEvent(.tab);
  await tester.pump();
  await tester.sendKeyEvent(.enter);

  check(nextButtonPressCount).equals(1);
}

void main() {
  final feature = BddFeature('A disabled field');

  Bdd(feature)
      .scenario("shows what's behind it when it has no box of its own")
      .runOutlineWidgets(
        examples: const {
          'text field in a section': PlatformFormSection(
            children: [PlatformTextField(label: 'Email', isEnabled: false)],
          ),
          'text form field in a section': PlatformFormSection(
            children: [PlatformTextFormField(label: 'Email', isEnabled: false)],
          ),
          'plain text field on its own': PlatformTextField(
            label: 'Email',
            isEnabled: false,
            cupertinoTextFieldData: CupertinoTextFieldData(style: .plain),
          ),
        },
        outline: (tester, placement) async {
          await pumpInPlatformScaffold(tester, placement);

          final screenPixels = await pixelsOf(tester, find.byType(PlatformApp));
          final devicePixelRatio = tester.view.devicePixelRatio;
          // Clear of the placeholder.
          final fieldBottomOffset = tester.getRect(find.byType(CupertinoTextField)).bottomCenter;
          final insideFieldColour = colourAt(
            screenPixels,
            fieldBottomOffset.translate(0, -2) * devicePixelRatio,
          );
          final belowFieldColour = colourAt(
            screenPixels,
            fieldBottomOffset.translate(0, 2) * devicePixelRatio,
          );

          check(insideFieldColour).equals(belowFieldColour);
        },
        variant: iosOnly,
      );

  Bdd(feature).scenario("keeps its suffix's state").runWidgets((tester) async {
    await _pumpFieldWith(tester, _platformButton, isEnabled: true);
    final buttonState = tester.state(find.byType(CupertinoButton));
    await _pumpFieldWith(tester, _platformButton, isEnabled: false);

    check(tester.state(find.byType(CupertinoButton))).identicalTo(buttonState);
  }, variant: iosOnly);

  Bdd(feature)
      .scenario('is skipped by Tab, its buttons included')
      .runWidgets(
        (tester) => _checkTabSkips(
          tester,
          const PlatformTextField(label: 'Password', isEnabled: false, suffix: _platformButton),
        ),
      );

  // Its Cupertino look has nowhere to put a button.
  Bdd(feature)
      .scenario('is skipped by Tab as a form field too, its buttons included')
      .runWidgets(
        (tester) => _checkTabSkips(
          tester,
          const PlatformTextFormField(
            label: 'Password',
            isEnabled: false,
            materialTextFormFieldData: MaterialTextFormFieldData(suffixIcon: _platformButton),
          ),
        ),
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario('draws what sits in it as disabled')
      .runOutlineWidgets(
        examples: _suffixBuildersByName,
        outline: (tester, suffixBuilder) async {
          final suffixWidget = suffixBuilder(isEnabled: true);
          await _pumpFieldWith(tester, suffixWidget, isEnabled: true);
          await _pumpFieldWith(tester, suffixWidget, isEnabled: false);
          await pumpTransition(tester);
          final disabledByFieldPixels = await pixelsOf(tester, find.byType(PlatformApp));

          await _pumpFieldWith(tester, suffixBuilder(isEnabled: false), isEnabled: false);
          await pumpTransition(tester);
          final disabledByItselfPixels = await pixelsOf(tester, find.byType(PlatformApp));

          check(listEquals(disabledByFieldPixels.rgba, disabledByItselfPixels.rgba)).isTrue;
        },
      );

  // material_ui's decoration does it on Android.
  Bdd(feature)
      .scenario('greys its icons like its buttons')
      .runOutlineWidgets(
        examples: {for (final brightness in Brightness.values) brightness.name: brightness},
        outline: (tester, brightness) async {
          await _pumpFieldWithIcons(tester, isEnabled: false, brightness: brightness);

          check(iconArgb(tester, _prefixIconData)).equals(iconArgb(tester, _buttonIconData));
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario("gives its icons the app's colour back once enabled")
      .runWidgets((tester) async {
        await _pumpFieldWithIcons(tester, isEnabled: false);
        await _pumpFieldWithIcons(tester, isEnabled: true);

        check(iconArgb(tester, _prefixIconData)).equals(_appIconColour.toARGB32());
      }, variant: iosOnly);

  // Material's say it by themselves.
  Bdd(feature).scenario('tells screen readers its buttons are disabled').runWidgets((tester) async {
    final semanticsHandle = tester.ensureSemantics();
    await _pumpFieldWith(tester, _platformButton, isEnabled: false);
    final [buttonSemanticsData] = buttonsNamed(_buttonLabel)
        .evaluate()
        .map((node) => node.getSemanticsData())
        .toList(growable: false);
    semanticsHandle.dispose();

    check(buttonSemanticsData.flagsCollection.isEnabled).equals(.isFalse);
  }, variant: iosOnly);
}
