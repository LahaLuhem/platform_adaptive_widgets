// Named after what it tests, not after its helper widgets.
// ignore_for_file: prefer-match-file-name

import 'dart:ui' show Tristate;

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoListTile;
import 'package:flutter/gestures.dart' show kPressTimeout;
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../support/support.dart';

const _header = 'Speed';

enum _Speed() {
  standard,
  express,
  overnight,
}

class const _Single({final bool isEnabled = true, final String? header = _header})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PlatformSingleSelectList<_Speed>(
    options: _Speed.values.toSet(),
    selected: .standard,
    label: (speed) => speed.name,
    onChanged: noopValue,
    isEnabled: isEnabled,
    header: header,
  );
}

class const _Multi({final bool isEnabled = true, final String? header = _header})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PlatformMultiSelectList<_Speed>(
    options: _Speed.values.toSet(),
    selected: const {},
    label: (speed) => speed.name,
    onChanged: noopValue,
    isEnabled: isEnabled,
    header: header,
  );
}

const Map<String, Widget Function({bool isEnabled, String? header})> _lists = {
  'single select list': _Single.new,
  'multi select list': _Multi.new,
};

/// [list] last in a headed section under a field.
class const _InSection(final Widget list) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PlatformFormSection(
    header: const Text('Delivery'),
    children: [
      const PlatformTextFormField(label: 'Address'),
      list,
    ],
  );
}

/// [list] in a section, in a list item, where forms usually sit.
Future<void> _pumpInSection(WidgetTester tester, Widget list) =>
    pumpInPlatformScaffold(tester, ListView(children: [_InSection(list)]));

Finder _cards() => find.byType(ClipRSuperellipse);

/// The hairlines between a card's rows.
List<Rect> _dividers(WidgetTester tester) => find
    .byType(ColoredBox)
    .evaluate()
    .map((element) => tester.getRect(find.byWidget(element.widget)))
    .where((rect) => rect.height < 1)
    .toList();

Finder _rowOf(String text) =>
    find.ancestor(of: find.text(text), matching: find.byType(CupertinoListTile));

TextStyle _styleOf(WidgetTester tester, String text) =>
    (tester.renderObject<RenderParagraph>(find.text(text)).text as TextSpan).style!;

void main() {
  final feature = BddFeature('Select list in a section');

  Bdd(feature)
      .scenario("joins the section's card on iOS, a divider between every 2 rows")
      .runOutlineWidgets(
        examples: _lists,
        outline: (tester, list) async {
          await _pumpInSection(tester, list());

          final card = tester.getRect(_cards());
          final rows = [
            _header,
            ..._Speed.values.map((speed) => speed.name),
          ].map((text) => tester.getRect(_rowOf(text)));

          check(rows.every((row) => row.left == card.left && row.right == card.right)).isTrue;
          // Between the field's row, the header's and the options'.
          check(_dividers(tester)).length.equals(_Speed.values.length + 1);
        },
        variant: iosOnly,
      );

  // Both lists share the section that draws it.
  Bdd(feature)
      .scenario("shows the section's card behind its rows on iOS")
      .runWidgets((tester) async {
        await _pumpInSection(tester, const _Single());
        final pixels = await pixelsOf(tester, find.byType(PlatformApp));
        final card = tester.getRect(_cards());
        // Clear of the text and the checkmark.
        Color colourBehind(Finder row) => colourAt(
          pixels,
          Offset(card.center.dx, tester.getRect(row).bottom - 2) * tester.view.devicePixelRatio,
        );

        final listColour = colourBehind(_rowOf(_Speed.express.name));
        final fieldColour = colourBehind(find.byType(PlatformTextFormField));
        check(listColour).equals(fieldColour);
      }, variant: iosOnly);

  Bdd(feature)
      .scenario('makes the header a row drawn like its options on iOS')
      .runOutlineWidgets(
        examples: _lists,
        outline: (tester, list) async {
          await _pumpInSection(tester, list());
          final option = _Speed.standard.name;

          check(tester.getSize(_rowOf(_header)).height)
              .equals(tester.getSize(_rowOf(option)).height);
          check(tester.getTopLeft(find.text(_header)).dx)
              .equals(tester.getTopLeft(find.text(option)).dx);
          check(_styleOf(tester, _header).fontSize).equals(_styleOf(tester, option).fontSize);
          check(_styleOf(tester, _header).fontWeight).equals(_styleOf(tester, option).fontWeight);
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario('adds no row without a header on iOS')
      .runOutlineWidgets(
        examples: _lists,
        outline: (tester, list) async {
          await _pumpInSection(tester, list(header: null));

          check(find.byType(CupertinoListTile).evaluate()).length.equals(_Speed.values.length);
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario("lines the header up with the section's on Android")
      .runOutlineWidgets(
        examples: _lists,
        outline: (tester, list) async {
          await _pumpInSection(tester, list());

          check(tester.getTopLeft(find.text(_header)).dx)
              .equals(tester.getTopLeft(find.text('Delivery')).dx);
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario('lines the header up with its options off a section on Android')
      .runOutlineWidgets(
        examples: _lists,
        outline: (tester, list) async {
          await pumpInPlatformScaffold(tester, list());

          check(tester.getTopLeft(find.text(_header)).dx)
              .equals(tester.getTopLeft(find.text(_Speed.standard.name)).dx);
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario("names the list by its header, a heading one level under the section's")
      .runOutlineWidgets(
        examples: _lists,
        outline: (tester, list) async {
          await _pumpInSection(tester, list());

          final section = tester.getSemantics(find.text('Delivery')).getSemanticsData();
          final title = tester.getSemantics(find.text(_header));
          final titleData = title.getSemanticsData();
          check(titleData.label).equals(_header);
          check(titleData.headingLevel).equals(section.headingLevel + 1);
          // The node it names holds the options.
          check(title.childrenCount).equals(_Speed.values.length);
        },
      );

  Bdd(feature)
      .scenario('reads the header row as dimmed while the list is disabled, on iOS')
      .runOutlineWidgets(
        examples: _lists,
        outline: (tester, list) async {
          await _pumpInSection(tester, list(isEnabled: false));

          final title = tester.getSemantics(find.text(_header)).getSemanticsData();
          check(title.flagsCollection.isEnabled).equals(Tristate.isFalse);
        },
        variant: iosOnly,
      );

  // Both lists share the section that draws it. Material never dims a header.
  Bdd(feature)
      .scenario('keeps a screen reader on the header as the list turns off and back on, on iOS')
      .runWidgets((tester) async {
        Future<SemanticsNode> headerNodeOnceTurned({required bool isEnabled}) async {
          await _pumpInSection(tester, _Single(isEnabled: isEnabled));

          return tester.getSemantics(find.text(_header));
        }

        final enabledSemanticsNode = await headerNodeOnceTurned(isEnabled: true);
        final disabledSemanticsNode = await headerNodeOnceTurned(isEnabled: false);
        final reenabledSemanticsNode = await headerNodeOnceTurned(isEnabled: true);
        check(because: 'turned off', disabledSemanticsNode).identicalTo(enabledSemanticsNode);
        check(because: 'back on', reenabledSemanticsNode).identicalTo(enabledSemanticsNode);
      }, variant: iosOnly);

  Bdd(feature)
      .scenario('gives screen readers nothing nameless without a header on iOS')
      .runWidgets((tester) async {
        await _pumpInSection(tester, const _Single(header: null));

        final labels = tester.semantics
            .simulatedAccessibilityTraversal()
            .map((node) => node.label)
            .toList(growable: false);
        check(because: 'it reads the options', labels).contains(_Speed.express.name);
        check(labels).not(.it()..contains(''));
      }, variant: iosOnly);

  Bdd(feature)
      .scenario("keeps a pressed row at the card's edge inside its round corner on iOS")
      .runOutlineWidgets(
        examples: {
          'list tile in a section': const _InSection(
            PlatformListTile(title: Text('Tile'), onTap: noop),
          ),
          'select list on its own': const _Single(),
        },
        outline: (tester, tree) async {
          await pumpInPlatformScaffold(tester, ListView(children: [tree]));
          final card = tester.getRect(_cards());
          // The last row, pressed.
          final gesture = await tester.startGesture(card.bottomCenter - const Offset(0, 4));
          await tester.pump(kPressTimeout);
          await tester.pump();

          final pixels = await pixelsOf(tester, find.byType(PlatformApp));
          final ratio = tester.view.devicePixelRatio;
          await gesture.up();

          // The card's very corner is outside its rounding, like the margin beside it.
          check(rgbaAt(pixels, card.bottomLeft.translate(0.5, -0.5) * ratio))
              .equals(rgbaAt(pixels, card.bottomLeft.translate(-4, -0.5) * ratio));
        },
        variant: iosOnly,
      );
}
