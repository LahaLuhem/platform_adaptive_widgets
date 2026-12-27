import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../support/support.dart';

// WCAG's floor for icons and large text.
const _minContrast = 3.0;
const _handleKey = Key('handle');

void main() {
  final feature = BddFeature('PlatformTheme');

  Bdd(feature)
      .scenario('its primary colour shows on a dark page, and under its contrasting colour')
      .runWidgets((tester) async {
        final platformTheme = PlatformTheme.of(
          await pumpForContext(tester, materialTheme: ThemeData(brightness: .dark)),
        );

        check(contrastBetween(platformTheme.primaryColor, platformTheme.scaffoldBackgroundColor))
            .isGreaterOrEqual(_minContrast);
        check(contrastBetween(platformTheme.primaryColor, platformTheme.primaryContrastingColor))
            .isGreaterOrEqual(_minContrast);
      }, variant: androidOnly);

  Bdd(feature)
      .scenario('gives the colour the bar is drawn in')
      .runOutlineWidgets<Color?>(
        examples: {'left to the theme': null, 'set on part of the page': const Color(0xFFCC3366)},
        outline: (tester, barColour) async {
          late Color givenColour;
          await pumpPlatformWidget(
            tester,
            AppBarTheme(
              data: AppBarThemeData(backgroundColor: barColour),
              child: Builder(
                builder: (context) {
                  givenColour = PlatformTheme.of(context).barBackgroundColor;

                  return const PlatformScaffold(appBarData: PlatformAppBar(), body: SizedBox());
                },
              ),
            ),
          );

          final paintedColour = colourAt(
            await pixelsOf(tester, find.byType(AppBar)),
            tester.getSize(find.byType(AppBar)).center(.zero),
          );
          check(paintedColour).equals(Color(givenColour.toARGB32()));
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario('gives the colour the text handles are drawn in')
      .runOutlineWidgets<Color?>(
        examples: {'left to the theme': null, 'set on part of the page': const Color(0xFFCC3366)},
        outline: (tester, handleColour) async {
          late Color givenColour;
          await pumpInPlatformScaffold(
            tester,
            TextSelectionTheme(
              data: TextSelectionThemeData(selectionHandleColor: handleColour),
              child: Center(
                child: Builder(
                  builder: (context) {
                    givenColour = PlatformTheme.of(context).selectionHandleColor;

                    return RepaintBoundary(
                      key: _handleKey,
                      child: materialTextSelectionControls.buildHandle(context, .collapsed, 20),
                    );
                  },
                ),
              ),
            ),
          );

          final handleFinder = find.byKey(_handleKey);
          final paintedColour = colourAt(
            await pixelsOf(tester, handleFinder),
            tester.getSize(handleFinder).center(.zero),
          );
          check(paintedColour).equals(Color(givenColour.toARGB32()));
        },
        variant: androidOnly,
      );
}
