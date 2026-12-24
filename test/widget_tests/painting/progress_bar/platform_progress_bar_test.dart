import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

const _barKey = Key('bar');
const _label = 'Loading inbox';

Future<void> _pump(WidgetTester tester, PlatformProgressBar bar) => pumpPlatformWidget(
  tester,
  Center(
    // Room for the bar, which spans its parent.
    child: SizedBox(
      width: 200,
      child: Center(
        child: RepaintBoundary(key: _barKey, child: bar),
      ),
    ),
  ),
);

String _spokenValue() =>
    find.semantics.byPredicate((node) => node.value.isNotEmpty).evaluate().singleOrNull?.value ??
    '';

void main() {
  final feature = BddFeature('PlatformProgressBar');

  Bdd(feature).scenario('shows how far along known progress is').runWidgets((tester) async {
    await _pump(tester, const PlatformProgressBar(value: 0.3, semanticsLabel: _label));
    final atThird = (await pixelsOf(tester, find.byKey(_barKey))).rgba;
    await _pump(tester, const PlatformProgressBar(value: 0.6, semanticsLabel: _label));
    final atTwoThirds = (await pixelsOf(tester, find.byKey(_barKey))).rgba;

    check(listEquals(atThird, atTwoThirds)).isFalse;
  });

  Bdd(feature).scenario('draws the bar as thick as asked').runWidgets((tester) async {
    await _pump(tester, const PlatformProgressBar(value: 0.3, height: 9, semanticsLabel: _label));

    check(tester.getSize(find.byKey(_barKey)).height).equals(9);
  });

  // Material's bar says it by itself.
  Bdd(feature)
      .scenario('tells screen readers how far along known progress is')
      .runWidgets((tester) async {
        final semantics = tester.ensureSemantics();
        await _pump(tester, const PlatformProgressBar(value: 0.3, semanticsLabel: _label));
        final atThird = _spokenValue();
        await _pump(tester, const PlatformProgressBar(value: 0.6, semanticsLabel: _label));
        final atTwoThirds = _spokenValue();
        semantics.dispose();

        check(atThird).isNotEmpty;
        check(atTwoThirds).not(.it()..equals(atThird));
      }, variant: iosOnly);

  Bdd(feature).scenario('tells screen readers what is loading').runWidgets((tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, const PlatformProgressBar(value: 0.3, semanticsLabel: _label));
    final isNamed = find.semantics.byLabel(_label).evaluate().isNotEmpty;
    semantics.dispose();

    check(isNamed).isTrue;
  });

  Bdd(feature)
      .scenario('refuses progress outside 0 to 1')
      .runOutlineWidgets<double>(
        examples: {'above 1': 1.2, 'below 0': -0.1},
        outline: (tester, value) async {
          check(() => PlatformProgressBar(value: value, semanticsLabel: _label))
              .throws<AssertionError>();
        },
        variant: androidOnly,
      );
}
