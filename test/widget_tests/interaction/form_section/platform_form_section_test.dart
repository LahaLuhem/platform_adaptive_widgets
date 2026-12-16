import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/foundation.dart' show debugDefaultTargetPlatformOverride;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

const _color = Color(0xFF3366CC);
const _rowKey = Key('row');
const _swatchKey = Key('swatch');
const _shownKey = Key('shown');
const _addedKey = Key('added');
const _belowKey = Key('below');
const _nameKey = Key('name');
const _emailKey = Key('email');
const _shown = ColoredBox(
  key: _shownKey,
  color: Color(0xFFCC6633),
  child: SizedBox(width: double.infinity, height: 44),
);
const _added = ColoredBox(
  key: _addedKey,
  color: _color,
  child: SizedBox(width: double.infinity, height: 44),
);
// No motion here is done by then.
const _partway = Duration(milliseconds: 100);
const _frame = Duration(milliseconds: 16);

/// A section of [rows] over a strip, whose top shows how much room the rows take.
Future<void> _pumpRows(WidgetTester tester, List<Widget> rows) => pumpInPlatformScaffold(
  tester,
  Column(
    children: [
      PlatformFormSection(children: rows),
      const SizedBox(key: _belowKey, height: 8),
    ],
  ),
);

double _bottomOfRows(WidgetTester tester) => tester.getTopLeft(find.byKey(_belowKey)).dy;

double _opacityOf(WidgetTester tester, Key row) => tester
    .widget<FadeTransition>(
      find.ancestor(of: find.byKey(row), matching: find.byType(FadeTransition)).first,
    )
    .opacity
    .value;

Finder _fieldLabelled(String label) => find.descendant(
  of: find.widgetWithText(PlatformTextFormField, label),
  matching: find.byType(EditableText),
);

void main() {
  final feature = BddFeature('PlatformFormSection');

  Bdd(feature)
      .scenario('paints its Cupertino background around the card')
      .runWidgets((tester) async {
        await pumpInPlatformScaffold(
          tester,
          ListView(
            children: const [
              ColoredBox(key: _swatchKey, color: _color, child: SizedBox(height: 20)),
              PlatformFormSection(
                cupertinoFormSectionData: CupertinoFormSectionData(backgroundColor: _color),
                children: [SizedBox(key: _rowKey, height: 44)],
              ),
            ],
          ),
        );

        final pixels = await pixelsOf(tester, find.byType(PlatformApp));
        final ratio = tester.view.devicePixelRatio;
        final row = tester.getRect(find.byKey(_rowKey));

        // In the margin beside the card.
        check(rgbaAt(pixels, row.centerLeft.translate(-4, 0) * ratio))
            .equals(rgbaAt(pixels, tester.getCenter(find.byKey(_swatchKey)) * ratio));
      }, variant: iosOnly);

  Bdd(feature).scenario('grows and fades in an added row').runWidgets((tester) async {
    await _pumpRows(tester, const [_shown]);
    final without = _bottomOfRows(tester);

    await _pumpRows(tester, const [_shown, _added]);
    await tester.pump(_partway);
    final partway = _bottomOfRows(tester);
    final ratio = tester.view.devicePixelRatio;
    final inTheRow = Offset(tester.getCenter(find.byKey(_shownKey)).dx, (without + partway) / 2);
    final partwayPixels = await pixelsOf(tester, find.byType(PlatformApp));
    final background = rgbaAt(partwayPixels, tester.getCenter(find.byKey(_belowKey)) * ratio);
    await tester.pumpAndSettle();
    final settledPixels = await pixelsOf(tester, find.byType(PlatformApp));

    check(because: 'it makes room gradually', partway)
      ..isGreaterThan(without)
      ..isLessThan(_bottomOfRows(tester));
    check(because: 'it shows through partly', rgbaAt(partwayPixels, inTheRow * ratio))
      ..not(.it()..equals(rgbaAt(settledPixels, inTheRow * ratio)))
      ..not(.it()..equals(background));
    final inTheRowAbove = Offset(inTheRow.dx, without - 2);
    check(
      because: 'it grows from under the row above',
      rgbaAt(partwayPixels, inTheRowAbove * ratio),
    ).equals(rgbaAt(settledPixels, inTheRowAbove * ratio));
  }, variant: androidOnly);

  Bdd(feature).scenario('shrinks away a removed row before dropping it').runWidgets((tester) async {
    await _pumpRows(tester, const [_shown, _added]);
    final withRow = _bottomOfRows(tester);
    final without = tester.getBottomLeft(find.byKey(_shownKey)).dy;

    await _pumpRows(tester, const [_shown]);
    await tester.pump(_partway);
    final partway = _bottomOfRows(tester);
    await tester.pumpAndSettle();

    check(because: 'it gives its room back gradually', partway)
      ..isGreaterThan(without)
      ..isLessThan(withRow);
    check(because: 'gone once out', find.byKey(_addedKey).evaluate()).isEmpty;
  }, variant: androidOnly);

  Bdd(feature).scenario('fades a leaving row out before it has given back its room').runWidgets((
    tester,
  ) async {
    await _pumpRows(tester, const [_shown, _added]);
    final without = tester.getBottomLeft(find.byKey(_shownKey)).dy;

    await _pumpRows(tester, const [_shown]);
    bool isFading() =>
        find.byKey(_addedKey).evaluate().isNotEmpty && _opacityOf(tester, _addedKey) > 0;
    for (var frame = 0; isFading() && frame < 60; frame++) {
      await tester.pump(_frame);
    }

    check(because: 'it stays once faded', find.byKey(_addedKey).evaluate()).isNotEmpty;
    check(because: 'it fades out', _opacityOf(tester, _addedKey)).equals(0);
    check(because: 'with room still to give back', _bottomOfRows(tester)).isGreaterThan(without);
  }, variant: androidOnly);

  Bdd(feature).scenario('fades in an added row at full height').runWidgets((tester) async {
    await _pumpRows(tester, const [_shown]);

    await _pumpRows(tester, const [_shown, _added]);
    final ratio = tester.view.devicePixelRatio;
    final inTheRow = tester.getCenter(find.byKey(_addedKey)) * ratio;
    final firstFrame = rgbaAt(await pixelsOf(tester, find.byType(PlatformApp)), inTheRow);
    await tester.pump(_partway);
    final partway = _bottomOfRows(tester);
    final partwayPixel = rgbaAt(await pixelsOf(tester, find.byType(PlatformApp)), inTheRow);
    await tester.pumpAndSettle();
    final settledPixel = rgbaAt(await pixelsOf(tester, find.byType(PlatformApp)), inTheRow);

    check(because: 'at full height from the start', partway).equals(_bottomOfRows(tester));
    check(because: 'it shows through partly', partwayPixel)
      ..not(.it()..equals(firstFrame))
      ..not(.it()..equals(settledPixel));
  }, variant: iosOnly);

  Bdd(feature)
      .scenario('fades out a removed row in place before dropping it')
      .runWidgets((tester) async {
        await _pumpRows(tester, const [_shown, _added]);
        final withRow = _bottomOfRows(tester);

        await _pumpRows(tester, const [_shown]);
        await tester.pump(_partway);
        final partway = _bottomOfRows(tester);
        await tester.pumpAndSettle();

        check(because: 'it keeps its room while it fades', partway).equals(withRow);
        check(because: 'gone once out', find.byKey(_addedKey).evaluate()).isEmpty;
      }, variant: iosOnly);

  Bdd(feature).scenario('shows the rows it starts with at once').runWidgets((tester) async {
    await _pumpRows(tester, const [_shown, _added]);
    final firstFrame = _bottomOfRows(tester);
    await tester.pumpAndSettle();

    check(_bottomOfRows(tester)).equals(firstFrame);
  }, variant: androidOnly);

  Bdd(feature)
      .scenario("shows a grown-in row's whole label as soon as the row stops moving")
      .runWidgets((tester) async {
        const name = PlatformTextFormField(label: 'Name', initialValue: 'Ada');
        await _pumpRows(tester, const [_shown]);

        await _pumpRows(tester, const [_shown, name]);
        final rowTop = tester.getBottomLeft(find.byKey(_shownKey)).dy;
        final fieldHeight = tester.getSize(find.byType(PlatformTextFormField)).height;
        double gap() => fieldHeight - (_bottomOfRows(tester) - rowTop);
        // Half a pixel short is too little to see it move.
        for (var frame = 0; gap() >= 0.5 && frame < 60; frame++) {
          await tester.pump(_frame);
        }
        final label = tester.getRect(find.text('Name'));
        final ratio = tester.view.devicePixelRatio;
        final pixels = await pixelsOf(tester, find.byType(PlatformApp));
        // The left end of the row above, clear of the label and the debug banner.
        final behind = rgbaAt(pixels, Offset(4, rowTop - 1) * ratio);
        final aboveTheRow = [
          for (var y = label.top.ceilToDouble(); y < rowTop; y++)
            for (var x = label.left; x < label.right; x++) rgbaAt(pixels, Offset(x, y) * ratio),
        ];

        check(because: 'it stops moving', gap()).isLessThan(0.5);
        check(
          because: 'an outlined field floats it half above its outline',
          label.top,
        ).isLessThan(rowTop);
        check(
          because: 'the part above the row shows',
          aboveTheRow.where((it) => it != behind),
        ).isNotEmpty;
      }, variant: androidOnly);

  Bdd(feature)
      .scenario("keeps a row's state as another one comes in beside it")
      .runOutlineWidgets<({Widget name, Widget newcomer, bool isBefore})>(
        examples: const {
          'keyed, one of its own type coming in before': (
            name: PlatformTextFormField(key: _nameKey, label: 'Name'),
            newcomer: PlatformTextFormField(key: _emailKey, label: 'Email'),
            isBefore: true,
          ),
          'unkeyed, one of another type coming in before': (
            name: PlatformTextFormField(label: 'Name'),
            newcomer: ColoredBox(color: _color, child: SizedBox(height: 44)),
            isBefore: true,
          ),
          'unkeyed, one of its own type coming in after': (
            name: PlatformTextFormField(label: 'Name'),
            newcomer: PlatformTextFormField(label: 'Email'),
            isBefore: false,
          ),
        },
        outline: (tester, rows) async {
          await _pumpRows(tester, [rows.name]);
          await tester.enterText(_fieldLabelled('Name'), 'Ada');

          await _pumpRows(
            tester,
            rows.isBefore ? [rows.newcomer, rows.name] : [rows.name, rows.newcomer],
          );
          await tester.pumpAndSettle();

          check(tester.widget<EditableText>(_fieldLabelled('Name')).controller.text).equals('Ada');
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario('brings back a leaving row that returns, not a copy')
      .runWidgets((tester) async {
        await _pumpRows(tester, const [_shown, _added]);
        await _pumpRows(tester, const [_shown]);
        await tester.pump(_partway);

        await _pumpRows(tester, const [_shown, _added]);
        await tester.pump();

        check(find.byKey(_addedKey).evaluate()).length.equals(1);
      }, variant: androidOnly);

  Bdd(feature)
      .scenario('adds and removes rows at once when the device asks for less motion')
      .runOutlineWidgets<FakeAccessibilityFeatures>(
        examples: const {
          "Android's Remove animations": FakeAccessibilityFeatures(disableAnimations: true),
          "iOS's Reduce Motion": FakeAccessibilityFeatures(reduceMotion: true),
        },
        outline: (tester, lessMotion) async {
          tester.platformDispatcher.accessibilityFeaturesTestValue = lessMotion;
          addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
          await _pumpRows(tester, const [_shown]);

          await _pumpRows(tester, const [_shown, _added]);
          final firstFrame = _bottomOfRows(tester);
          await tester.pumpAndSettle();
          final added = _bottomOfRows(tester);
          await _pumpRows(tester, const [_shown]);

          check(because: 'all its room at once', firstFrame).equals(added);
          check(because: 'gone at once', find.byKey(_addedKey).evaluate()).isEmpty;
        },
        variant: androidOnly,
      );

  Bdd(feature).scenario('carries on when its look switches under it').runWidgets((tester) async {
    // No PlatformApp, which remounts everything on a switch, so the section lives through it, as
    // under `flutter run`'s platform toggle.
    Future<void> pumpRows(List<Widget> rows) => tester.pumpWidget(
      MediaQuery.fromView(
        view: tester.view,
        child: Directionality(
          textDirection: .ltr,
          child: Column(children: [PlatformFormSection(children: rows)]),
        ),
      ),
    );
    await pumpRows(const [_shown]);
    await pumpRows(const [_shown, _added]);
    await tester.pumpAndSettle();

    debugDefaultTargetPlatformOverride = .iOS;
    await pumpRows(const [_shown, _added]);
    await pumpRows(const [_shown]);
    await tester.pumpAndSettle();

    check(tester.takeException()).isNull;
    check(because: 'gone once out', find.byKey(_addedKey).evaluate()).isEmpty;
  }, variant: androidOnly);
}
