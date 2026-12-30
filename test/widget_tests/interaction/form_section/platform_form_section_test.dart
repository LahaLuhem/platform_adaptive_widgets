import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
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
const _keyedName = PlatformTextFormField(key: _nameKey, label: 'Name');
const _keyedEmail = PlatformTextFormField(key: _emailKey, label: 'Email');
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
const _fewRows = [_shown, _keyedName];
const _moreRows = [_shown, _keyedEmail, _keyedName, _added];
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

        final pixels = await screenPixels(tester);
        final row = tester.getRect(find.byKey(_rowKey));

        // In the margin beside the card.
        check(rgbaAt(pixels, row.centerLeft.translate(-4, 0)))
            .equals(rgbaAt(pixels, tester.getCenter(find.byKey(_swatchKey))));
      }, variant: iosOnly);

  Bdd(feature).scenario('flags a section with no rows').runWidgets(
    (tester) async {
      await pumpInPlatformScaffold(tester, const PlatformFormSection(children: []));

      check(tester.takeException()).isA<AssertionError>();
    },
    // cupertino_ui asserts it on iOS too, so a run there would test it instead of the package.
    variant: androidOnly,
  );

  // cupertino_ui's section takes its own footer.
  Bdd(feature).scenario('shows its footer under its rows').runWidgets((tester) async {
    await pumpInPlatformScaffold(
      tester,
      const PlatformFormSection(footer: Text('Footer'), children: [_shown]),
    );

    check(tester.getRect(find.text('Footer')).top)
        .isGreaterOrEqual(tester.getRect(find.byKey(_shownKey)).bottom);
  }, variant: androidOnly);

  Bdd(feature).scenario("shows a row's new content").runWidgets((tester) async {
    await _pumpRows(tester, const [Text('Old')]);
    await _pumpRows(tester, const [Text('New')]);

    check(find.text('New').evaluate()).isNotEmpty;
  }, variant: androidOnly);

  Bdd(feature).scenario('grows and fades in an added row').runWidgets((tester) async {
    await _pumpRows(tester, const [_shown]);
    final without = _bottomOfRows(tester);

    await _pumpRows(tester, const [_shown, _added]);
    await tester.pump(_partway);
    final partway = _bottomOfRows(tester);
    final inTheRow = Offset(tester.getCenter(find.byKey(_shownKey)).dx, (without + partway) / 2);
    final partwayPixels = await screenPixels(tester);
    final background = rgbaAt(partwayPixels, tester.getCenter(find.byKey(_belowKey)));
    await pumpTransition(tester);
    final settledPixels = await screenPixels(tester);

    check(because: 'it makes room gradually', partway)
      ..isGreaterThan(without)
      ..isLessThan(_bottomOfRows(tester));
    check(because: 'it shows through partly', rgbaAt(partwayPixels, inTheRow))
      ..not(.it()..equals(rgbaAt(settledPixels, inTheRow)))
      ..not(.it()..equals(background));
    final inTheRowAbove = Offset(inTheRow.dx, without - 2);
    check(
      because: 'it grows from under the row above',
      rgbaAt(partwayPixels, inTheRowAbove),
    ).equals(rgbaAt(settledPixels, inTheRowAbove));
  }, variant: androidOnly);

  Bdd(feature).scenario('shrinks away a removed row before dropping it').runWidgets((tester) async {
    await _pumpRows(tester, const [_shown, _added]);
    final withRow = _bottomOfRows(tester);
    final without = tester.getBottomLeft(find.byKey(_shownKey)).dy;

    await _pumpRows(tester, const [_shown]);
    await tester.pump(_partway);
    final partway = _bottomOfRows(tester);
    await pumpTransition(tester);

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
    final inTheRow = tester.getCenter(find.byKey(_addedKey));
    final firstFrame = rgbaAt(await screenPixels(tester), inTheRow);
    await tester.pump(_partway);
    final partway = _bottomOfRows(tester);
    final partwayPixel = rgbaAt(await screenPixels(tester), inTheRow);
    await pumpTransition(tester);
    final settledPixel = rgbaAt(await screenPixels(tester), inTheRow);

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
        await pumpTransition(tester);

        check(because: 'it keeps its room while it fades', partway).equals(withRow);
        check(because: 'gone once out', find.byKey(_addedKey).evaluate()).isEmpty;
      }, variant: iosOnly);

  Bdd(feature).scenario('shows the rows it starts with at once').runWidgets((tester) async {
    await _pumpRows(tester, const [_shown, _added]);
    final firstFrame = _bottomOfRows(tester);
    await pumpTransition(tester);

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
        final pixels = await screenPixels(tester);
        // The left end of the row above, clear of the label and the debug banner.
        final behind = rgbaAt(pixels, Offset(4, rowTop - 1));
        final aboveTheRow = [
          for (var y = label.top.ceilToDouble(); y < rowTop; y++)
            for (var x = label.left; x < label.right; x++) rgbaAt(pixels, Offset(x, y)),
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
      .scenario("keeps a row's state as others come and go beside it")
      .runOutlineWidgets<({List<Widget> before, List<Widget> after})>(
        examples: const {
          'keyed, one of its own type coming in before': (
            before: [_keyedName],
            after: [_keyedEmail, _keyedName],
          ),
          'keyed, others coming in around it below the 1st row': (
            before: _fewRows,
            after: _moreRows,
          ),
          'keyed, others leaving around it below the 1st row': (before: _moreRows, after: _fewRows),
          'unkeyed, one of another type coming in before': (
            before: [PlatformTextFormField(label: 'Name')],
            after: [
              ColoredBox(color: _color, child: SizedBox(height: 44)),
              PlatformTextFormField(label: 'Name'),
            ],
          ),
          'unkeyed, one of its own type coming in after': (
            before: [PlatformTextFormField(label: 'Name')],
            after: [
              PlatformTextFormField(label: 'Name'),
              PlatformTextFormField(label: 'Email'),
            ],
          ),
          'unkeyed, one of its own type leaving after': (
            before: [
              PlatformTextFormField(label: 'Name'),
              PlatformTextFormField(label: 'Email'),
            ],
            after: [PlatformTextFormField(label: 'Name')],
          ),
        },
        outline: (tester, rows) async {
          await _pumpRows(tester, rows.before);
          await tester.enterText(_fieldLabelled('Name'), 'Ada');

          await _pumpRows(tester, rows.after);
          await pumpTransition(tester);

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

  Bdd(feature).scenario('lets a row that came back leave again').runWidgets((tester) async {
    await _pumpRows(tester, const [_shown, _added]);
    await _pumpRows(tester, const [_shown]);
    await tester.pump(_partway);
    await _pumpRows(tester, const [_shown, _added]);
    await pumpTransition(tester);

    await _pumpRows(tester, const [_shown]);
    await pumpTransition(tester);

    check(find.byKey(_addedKey).evaluate()).isEmpty;
  }, variant: androidOnly);

  Bdd(feature)
      .scenario('adds and removes rows at once when the device asks for less motion')
      .runWidgets((tester) async {
        askForLessMotion(tester);
        await _pumpRows(tester, const [_shown]);

        await _pumpRows(tester, const [_shown, _added]);
        final firstFrame = _bottomOfRows(tester);
        await pumpTransition(tester);
        final added = _bottomOfRows(tester);
        await _pumpRows(tester, const [_shown]);

        check(because: 'all its room at once', firstFrame).equals(added);
        check(because: 'gone at once', find.byKey(_addedKey).evaluate()).isEmpty;
      }, variant: androidOnly);
}
