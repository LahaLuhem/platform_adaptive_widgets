import 'dart:async';

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ProgressIndicator;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';
import 'package:platform_adaptive_widgets/src/layout/app_bar/platform_bar_action.dart'
    show kBarActionBusyDelay;

import '../support/support.dart';

const _save = 'Save';

typedef _Open = void Function(
  BuildContext context,
  Listenable appBarListenable,
  PlatformAppBarData Function(BuildContext context) appBarBuilder,
  WidgetBuilder builder,
);

// Each wraps its own page in what follows the listenable, so each gets a row.
final _openFunctions = <String, _Open>{
  'openPlatformSheet': (context, appBarListenable, appBarBuilder, builder) => unawaited(
    openPlatformSheet<void>(
      context: context,
      appBarListenable: appBarListenable,
      appBarBuilder: appBarBuilder,
      builder: builder,
    ),
  ),
  'openPlatformFullscreenDialog': (context, appBarListenable, appBarBuilder, builder) => unawaited(
    openPlatformFullscreenDialog<void>(
      context: context,
      appBarListenable: appBarListenable,
      appBarBuilder: appBarBuilder,
      builder: builder,
    ),
  ),
};

// Only ever handed over as a builder, never placed in a tree.
// ignore: avoid-returning-widgets
Widget _body(BuildContext _) => const SizedBox(height: 200);

Future<void> _open(
  WidgetTester tester,
  _Open open,
  Listenable appBarListenable,
  PlatformAppBarData Function(BuildContext context) appBarBuilder, {
  WidgetBuilder builder = _body,
}) async {
  open(await pumpForContext(tester), appBarListenable, appBarBuilder, builder);
  await pumpTransition(tester);
}

ValueNotifier<int> _notifier() {
  final notifier = ValueNotifier(0);
  addTearDown(notifier.dispose);

  return notifier;
}

Finder get _spinner => switch (designLanguage) {
  .material => find.bySubtype<ProgressIndicator>(),
  .cupertino => find.byType(CupertinoActivityIndicator),
};

void main() {
  final feature = BddFeature('appBarListenable');

  Bdd(feature)
      .scenario('turns on a Save held until the state it reads is ready')
      .runOutlineWidgets<_Open>(
        examples: _openFunctions,
        outline: (tester, open) async {
          final readyNotifier = _notifier();
          var saves = 0;
          await _open(
            tester,
            open,
            readyNotifier,
            (_) => PlatformAppBar(
              primaryAction: PlatformBarAction(
                label: _save,
                isEnabled: readyNotifier.value > 0,
                onPressed: () => saves++,
              ),
            ),
          );

          readyNotifier.value++;
          await tester.pump();
          await tester.tap(find.text(_save));

          check(saves).equals(1);
        },
      );

  Bdd(feature)
      .scenario('leaves the body alone when it notifies')
      .runOutlineWidgets<_Open>(
        examples: _openFunctions,
        outline: (tester, open) async {
          final notifier = _notifier();
          var barBuilds = 0;
          var bodyBuilds = 0;
          await _open(
            tester,
            open,
            notifier,
            (_) {
              barBuilds++;

              return const PlatformAppBar();
            },
            builder: (_) {
              bodyBuilds++;

              return const SizedBox(height: 200);
            },
          );
          final before = (bar: barBuilds, body: bodyBuilds);

          notifier.value++;
          await tester.pump();

          check(because: 'the bar followed it', barBuilds).isGreaterThan(before.bar);
          check(bodyBuilds).equals(before.body);
        },
      );

  // A rebuilt bar that started over would drop the spinner and take a second tap.
  Bdd(feature)
      .scenario("keeps a debounced action's spinner when it notifies mid-run")
      .runOutlineWidgets<_Open>(
        examples: _openFunctions,
        outline: (tester, open) async {
          final notifier = _notifier();
          final saveCompleter = Completer<void>();
          await _open(
            tester,
            open,
            notifier,
            (_) => PlatformAppBar(
              primaryAction: PlatformBarAction.debounced(
                label: _save,
                onPressed: () => saveCompleter.future,
              ),
            ),
          );
          await tester.tap(find.text(_save));
          await pumpThrough(tester, kBarActionBusyDelay);

          notifier.value++;
          await tester.pump();

          check(_spinner.evaluate()).isNotEmpty;
        },
      );
}
