import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:collection/collection.dart' show IterableExtension;
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoTheme, CupertinoThemeData;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show LoadingIndicatorThemeData, ThemeData;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';
import 'package:platform_adaptive_widgets/src/painting/internal/short_wait_spinner.dart'
    show kShortWaitDelay;

import '../../../support/support.dart';

const _shotKey = Key('shot');
const _label = 'Loading inbox';
const _spinner = PlatformLoadingIndicator(semanticsLabel: _label);
const _overContentSpinner = PlatformLoadingIndicator(semanticsLabel: _label, isOverContent: true);

Future<void> _pump(WidgetTester tester, Widget child, {ThemeData? materialTheme}) =>
    pumpPlatformWidget(
      tester,
      Center(
        child: RepaintBoundary(key: _shotKey, child: child),
      ),
      materialTheme: materialTheme,
    );

/// How big what's painted is. Empty while nothing is, even with the widget in the tree.
Future<Size> _paintedSize(WidgetTester tester) async {
  final (:rgba, :width) = await pixelsOf(tester, find.byKey(_shotKey));
  final paintedPixels = Iterable<int>.generate(rgba.length ~/ 4)
      .where((pixel) => rgba[pixel * 4 + 3] > 0)
      .toList(growable: false);
  if (paintedPixels.isEmpty) return .zero;

  return paintedPixels
      .map((pixel) => Offset((pixel % width).toDouble(), (pixel ~/ width).toDouble()) & Size.zero)
      .reduce((painted, pixel) => painted.expandToInclude(pixel))
      .size;
}

Future<bool> _isPainted(WidgetTester tester) async => await _paintedSize(tester) != .zero;

/// The most any 2 colours differ in the middle of what's painted, clear of its rounded edges.
Future<double> _contrastInMiddle(WidgetTester tester) async {
  final pixels = await pixelsOf(tester, find.byKey(_shotKey));
  final size = tester.getSize(find.byKey(_shotKey));
  final middle = Alignment.center.inscribe(size * 0.65, Offset.zero & size);
  final colours = [
    for (var y = middle.top; y < middle.bottom; y++)
      for (var x = middle.left; x < middle.right; x++) colourAt(pixels, Offset(x, y)),
  ].sortedBy((colour) => colour.computeLuminance());

  return contrastBetween(colours.first, colours.last);
}

void main() {
  final feature = BddFeature('PlatformLoadingIndicator');

  Bdd(feature).scenario('paints nothing until the wait is long enough').runWidgets((tester) async {
    await _pump(tester, _spinner);
    await tester.pump(kShortWaitDelay - const Duration(milliseconds: 1));
    check(because: 'just before', await _isPainted(tester)).isFalse;

    await tester.pump(const Duration(milliseconds: 1));

    check(because: 'from then on', await _isPainted(tester)).isTrue;
  });

  Bdd(feature).scenario('keeps its place while it waits').runWidgets((tester) async {
    await _pump(tester, _spinner);
    final hiddenSize = tester.getSize(find.byKey(_shotKey));
    await tester.pump(kShortWaitDelay);

    check(hiddenSize).equals(tester.getSize(find.byKey(_shotKey)));
  }, variant: androidOnly);

  Bdd(feature)
      .scenario('tells screen readers what is loading, once it shows')
      .runWidgets((tester) async {
        final semantics = tester.ensureSemantics();
        bool isRead() => find.semantics.byLabel(_label).evaluate().isNotEmpty;
        await _pump(tester, _spinner);
        final isReadHidden = isRead();
        await tester.pump(kShortWaitDelay);
        final isReadShown = isRead();
        semantics.dispose();

        check(because: 'while it waits', isReadHidden).isFalse;
        check(because: 'once it shows', isReadShown).isTrue;
      });

  Bdd(feature)
      .scenario('shows at once only when it takes over from one on screen')
      .runOutlineWidgets<({Duration firstWait, bool hasGap, bool isShownAtOnce})>(
        examples: {
          'one on screen': (firstWait: kShortWaitDelay, hasGap: false, isShownAtOnce: true),
          'one still waiting': (
            firstWait: kShortWaitDelay ~/ 2,
            hasGap: false,
            isShownAtOnce: false,
          ),
          'one already gone': (firstWait: kShortWaitDelay, hasGap: true, isShownAtOnce: false),
        },
        outline: (tester, example) async {
          await _pump(tester, const Align(child: _spinner));
          await tester.pump(example.firstWait);
          if (example.hasGap) await _pump(tester, const SizedBox());

          // Elsewhere in the tree, so it's a new spinner and not the same one moved.
          await _pump(tester, const Padding(padding: .all(1), child: _spinner));

          check(await _isPainted(tester)).equals(example.isShownAtOnce);
        },
        variant: androidOnly,
      );

  Bdd(feature).scenario('gets bigger with its size').runWidgets((tester) async {
    Future<double> widthAt(PlatformIndicatorSize size) async {
      await _pump(tester, PlatformLoadingIndicator(semanticsLabel: _label, indicatorSize: size));

      return (await _paintedSize(tester)).width;
    }

    await _pump(tester, _spinner);
    await tester.pump(kShortWaitDelay);
    final mediumWidth = await widthAt(.medium);

    check(await widthAt(.small)).isLessThan(mediumWidth);
    check(await widthAt(.large)).isGreaterThan(mediumWidth);
  });

  Bdd(feature)
      .scenario('stands out from the content it sits over')
      .runOutlineWidgets<Brightness>(
        examples: {'light': .light, 'dark': .dark},
        outline: (tester, brightness) async {
          await _pump(
            tester,
            CupertinoTheme(
              data: CupertinoThemeData(brightness: brightness),
              // Neither look's bare spinner shows on it.
              child: const ColoredBox(color: Color(0xFF808080), child: _overContentSpinner),
            ),
            materialTheme: ThemeData(brightness: brightness),
          );
          await tester.pump(kShortWaitDelay);

          // M3's line for a loading indicator.
          check(await _contrastInMiddle(tester)).isGreaterOrEqual(3);
        },
      );

  Bdd(feature).scenario('keeps its size in a parent that forces one').runWidgets((tester) async {
    // Each after a wait of its own, so both are caught at the same point of the turn.
    Future<Size> paintedSizeOf(Widget child) async {
      await _pump(tester, const SizedBox());
      await _pump(tester, child);
      await tester.pump(kShortWaitDelay);

      return await _paintedSize(tester);
    }

    // Over content, since only then would iOS's stretch too.
    final ownSize = await paintedSizeOf(_overContentSpinner);

    check(await paintedSizeOf(const SizedBox.expand(child: _overContentSpinner))).equals(ownSize);
  });

  Bdd(feature).scenario("leaves its usual size to the app's theme").runWidgets((tester) async {
    const themeSize = Size.square(64);
    await _pump(
      tester,
      _spinner,
      materialTheme: ThemeData(
        loadingIndicatorTheme: LoadingIndicatorThemeData(constraints: .tight(themeSize)),
      ),
    );

    check(tester.getSize(find.byKey(_shotKey))).equals(themeSize);
  }, variant: androidOnly);
}
