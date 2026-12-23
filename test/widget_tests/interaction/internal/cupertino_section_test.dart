// Named after the library it tests, reached through the widgets that draw it.
// ignore_for_file: prefer-match-file-name

import 'dart:math' show max, min;

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoColors,
        CupertinoDynamicColor,
        CupertinoFormSection,
        CupertinoTheme,
        CupertinoThemeData;
import 'package:flutter/foundation.dart' show Uint8List, listEquals;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

const _barePageKey = Key('bare page');
const _rows = [SizedBox(height: 44), SizedBox(height: 44)];
const _formSection = PlatformFormSection(children: _rows);

enum _Fruit() {
  apple,
  pear,
}

final _sections = {
  'form section': _formSection,
  'single select list': PlatformSingleSelectList<_Fruit>(
    options: _Fruit.values.toSet(),
    selected: .apple,
    label: (fruit) => fruit.name,
    onChanged: (_) => noop(),
  ),
  'multi select list': PlatformMultiSelectList<_Fruit>(
    options: _Fruit.values.toSet(),
    selected: const {},
    label: (fruit) => fruit.name,
    onChanged: (_) => noop(),
  ),
};

/// Each settles the card's colour its own way.
final _pumpsByPlace = <String, WidgetTesterCallback>{
  "a dark page near iOS's card": (tester) =>
      _pumpOnDarkPage(tester, _formSection, scaffoldBackgroundColor: const Color(0xFF1E1E1E)),
  'a dark page a shade up from it': (tester) =>
      _pumpOnDarkPage(tester, _formSection, scaffoldBackgroundColor: const Color(0xFF2C2C2E)),
  'a white raw sheet, which has no scaffold': (tester) async {
    openPlatformRawModalBottomSheet<void>(
      context: await pumpForContext(tester),
      builder: (_) =>
          const ColoredBox(color: Color(0xFFFFFFFF), child: _SectionOnPage(_formSection)),
    ).ignore();
    await pumpTransition(tester);
  },
  "the section's own colour": (tester) => pumpInPlatformScaffold(
    tester,
    const _SectionOnPage(
      PlatformFormSection(
        cupertinoFormSectionData: CupertinoFormSectionData(
          backgroundColor: CupertinoColors.systemGroupedBackground,
        ),
        children: _rows,
      ),
    ),
  ),
};

/// [section] under a stretch of bare page.
class const _SectionOnPage(final Widget section) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
    children: [
      const SizedBox(key: _barePageKey, height: 20),
      section,
    ],
  );
}

Future<void> _pumpOnDarkPage(
  WidgetTester tester,
  Widget section, {
  Color? scaffoldBackgroundColor,
}) => pumpPlatformWidget(
  tester,
  CupertinoTheme(
    data: const CupertinoThemeData(brightness: .dark),
    child: PlatformScaffold(
      backgroundColor: scaffoldBackgroundColor,
      body: _SectionOnPage(section),
    ),
  ),
);

Future<({Color page, Color besideCard, Color card})> _drawnColours(WidgetTester tester) async {
  final pixels = await pixelsOf(tester, find.byType(PlatformApp));
  // The card's rounding.
  final cardRect = tester.getRect(find.byType(ClipRSuperellipse));
  final devicePixelRatio = tester.view.devicePixelRatio;

  return (
    page: _colourAt(pixels, tester.getCenter(find.byKey(_barePageKey)) * devicePixelRatio),
    besideCard: _colourAt(pixels, cardRect.centerLeft.translate(-4, 0) * devicePixelRatio),
    // Above the first row's text.
    card: _colourAt(pixels, cardRect.topCenter.translate(0, 6) * devicePixelRatio),
  );
}

/// [point] is in physical pixels.
Color _colourAt(({Uint8List rgba, int width}) pixels, Offset point) =>
    Color(rgbaAt(pixels, point) >>> 8 | 0xFF000000);

Future<Uint8List> _rgbaOnDarkPage(WidgetTester tester, Widget section) async {
  await _pumpOnDarkPage(tester, section);

  return (await pixelsOf(tester, find.byType(PlatformApp))).rgba;
}

/// WCAG's contrast ratio, 1 at its lowest.
double _contrastBetween(Color colour, Color otherColour) {
  final (luminance, otherLuminance) = (colour.computeLuminance(), otherColour.computeLuminance());

  return (max(luminance, otherLuminance) + 0.05) / (min(luminance, otherLuminance) + 0.05);
}

void main() {
  final feature = BddFeature('Section on Cupertino');

  Bdd(feature)
      .scenario('shows the page around its card, even what no theme or scaffold knows of')
      .runOutlineWidgets(
        examples: _sections,
        outline: (tester, section) async {
          await pumpInPlatformScaffold(
            tester,
            ColoredBox(color: const Color(0xFF80C080), child: _SectionOnPage(section)),
          );

          final drawnColours = await _drawnColours(tester);

          check(drawnColours.besideCard).equals(drawnColours.page);
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario("draws a card at least half as clear as iOS's own")
      .runOutlineWidgets(
        examples: _pumpsByPlace,
        outline: (tester, pump) async {
          await pump(tester);

          final context = tester.element(find.byKey(_barePageKey));
          final iosContrast = _contrastBetween(
            CupertinoColors.systemGroupedBackground.resolveFrom(context),
            CupertinoColors.secondarySystemGroupedBackground.resolveFrom(context),
          );
          final drawnColours = await _drawnColours(tester);

          check(_contrastBetween(drawnColours.besideCard, drawnColours.card))
              .isGreaterThan((iosContrast - 1) / 2 + 1);
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario("draws cupertino_ui's own card on the default dark page, corners and all")
      .runWidgets((tester) async {
        // Its grey is black there, like the page, so only the card can differ.
        final upstreamRgba = await _rgbaOnDarkPage(
          tester,
          CupertinoFormSection.insetGrouped(clipBehavior: .hardEdge, children: _rows),
        );

        check(listEquals(await _rgbaOnDarkPage(tester, _formSection), upstreamRgba)).isTrue;
      }, variant: iosOnly);

  Bdd(feature)
      .scenario('draws its card in cardColor, dark shade included')
      .runWidgets((tester) async {
        const cardColor = CupertinoDynamicColor.withBrightness(
          color: Color(0xFFE8F0FF),
          darkColor: Color(0xFF102040),
        );

        await _pumpOnDarkPage(
          tester,
          const PlatformFormSection(
            cupertinoFormSectionData: CupertinoFormSectionData(cardColor: cardColor),
            children: _rows,
          ),
        );

        check((await _drawnColours(tester)).card).equals(cardColor.darkColor);
      }, variant: iosOnly);
}
