// Named after the library it tests, reached through the widgets that show its header.
// ignore_for_file: prefer-match-file-name

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

enum _Fruit() {
  apple,
  pear,
}

final _lists = {
  'single select list': PlatformSingleSelectList<_Fruit>(
    options: _Fruit.values.toSet(),
    selected: .apple,
    label: (fruit) => fruit.name,
    onChanged: (_) => noop(),
    header: 'Fruit',
  ),
  'multi select list': PlatformMultiSelectList<_Fruit>(
    options: _Fruit.values.toSet(),
    selected: const {},
    label: (fruit) => fruit.name,
    onChanged: (_) => noop(),
    header: 'Fruit',
  ),
};

/// How [text] heads the card under [owner]: its look, and where it sits against the card.
({double? size, FontWeight? weight, Color? color, double inset, double gap}) _headerOf(
  WidgetTester tester,
  String text, {
  required Finder owner,
}) {
  final style = (tester.renderObject<RenderParagraph>(find.text(text)).text as TextSpan).style!;
  final header = tester.getRect(find.text(text));
  final card = tester.getRect(
    find.descendant(
      of: owner,
      matching: find.byWidgetPredicate(
        (widget) => widget is DecoratedBox && widget.decoration is ShapeDecoration,
      ),
    ),
  );

  return (
    size: style.fontSize,
    weight: style.fontWeight,
    color: style.color,
    inset: header.left - card.left,
    gap: card.top - header.bottom,
  );
}

void main() {
  final feature = BddFeature('Section header');

  Bdd(feature)
      .scenario('reads the header on its own, as a heading')
      .runOutlineWidgets(
        examples: {
          ..._lists,
          'form section with a footer': const PlatformFormSection(
            header: Text('Fruit'),
            footer: Text('Pick a few'),
            children: [Text('Apple')],
          ),
          'form section with one field': const PlatformFormSection(
            header: Text('Fruit'),
            children: [PlatformTextFormField(label: 'Favourite')],
          ),
        },
        outline: (tester, section) async {
          final semantics = tester.ensureSemantics();
          // A list item is one node unless split, so a loose header gets read with the text beside it.
          await pumpInPlatformScaffold(
            tester,
            ListView(
              children: [
                Column(children: [const Text('Fruit stand'), section]),
              ],
            ),
          );

          final header = tester.getSemantics(find.text('Fruit')).getSemanticsData();
          semantics.dispose();

          // Nothing else in its node: no row, footer or text beside it.
          check(header.label).equals('Fruit');
          check(header.headingLevel).isGreaterThan(0);
        },
      );

  Bdd(feature)
      .scenario("draws a select list's header like a form section's on iOS")
      .runOutlineWidgets(
        examples: _lists,
        outline: (tester, list) async {
          await pumpInPlatformScaffold(
            tester,
            ListView(
              children: [
                const PlatformFormSection(
                  header: Text('Delivery'),
                  children: [PlatformTextFormField(label: 'Address')],
                ),
                list,
              ],
            ),
          );

          check(_headerOf(tester, 'Fruit', owner: find.byWidget(list)))
              .equals(_headerOf(tester, 'Delivery', owner: find.byType(PlatformFormSection)));
        },
        variant: iosOnly,
      );
}
