import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show DrawerButton, Scaffold, ScaffoldState;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

const _drawer = 'Drawer';
const _scrim = 'Scrim';

const _tab = TabDestination(inactiveIcon: SizedBox(), view: SizedBox());

/// Not the route's own barrier.
final Finder _upstreamScrim = find.descendant(
  of: find.byType(Scaffold),
  matching: find.byType(ModalBarrier),
);

void main() {
  final feature = BddFeature('PlatformScaffold');

  Bdd(feature)
      .scenario("opens its drawer through Material's own drawer button")
      .runWidgets((tester) async {
        await pumpPlatformWidget(
          tester,
          const PlatformScaffold(
            appBarData: PlatformAppBar(),
            materialScaffoldData: MaterialScaffoldData(drawer: Text(_drawer)),
            body: SizedBox(),
          ),
        );

        await tester.tap(find.byType(DrawerButton));
        await pumpTransition(tester);

        check(find.text(_drawer).evaluate()).isNotEmpty;
      }, variant: androidOnly);

  // The tabs take the same setting.
  Bdd(feature)
      .scenario("dims the page behind a tall bottom sheet, with the app's own scrim if it has one")
      .runOutlineWidgets<({Widget scaffold, Finder scrim})>(
        examples: {
          'left out': (scaffold: const PlatformScaffold(body: SizedBox()), scrim: _upstreamScrim),
          "the app's own": (
            scaffold: PlatformScaffold(
              materialScaffoldData: MaterialScaffoldData(
                bottomSheetScrimBuilder: (_, _) => const Text(_scrim),
              ),
              body: const SizedBox(),
            ),
            scrim: find.text(_scrim),
          ),
          'left out, over tabs': (
            scaffold: PlatformTabScaffold(tabDestinations: List.filled(2, _tab)),
            scrim: _upstreamScrim,
          ),
          "the app's own, over tabs": (
            scaffold: PlatformTabScaffold(
              tabDestinations: List.filled(2, _tab),
              materialTabScaffoldData: MaterialTabScaffoldData(
                bottomSheetScrimBuilder: (_, _) => const Text(_scrim),
              ),
            ),
            scrim: find.text(_scrim),
          ),
        },
        outline: (tester, example) async {
          await pumpPlatformWidget(tester, example.scaffold);
          // As a tall sheet does.
          tester.state<ScaffoldState>(find.byType(Scaffold)).showBodyScrim(true, 1);
          await tester.pump();

          check(example.scrim.evaluate()).isNotEmpty;
        },
        variant: androidOnly,
      );
}
