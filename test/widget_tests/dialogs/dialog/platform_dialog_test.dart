import 'dart:async';

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

const _bar = PlatformAppBar(title: Text('New event'));
const _body = SizedBox.expand(key: Key('body'));
const _statusBarHeight = 24.0;
const _save = 'Save';
const _saved = 'saved';

Future<String?> _open(BuildContext context) => openPlatformFullscreenDialog<String>(
  context: context,
  appBarBuilder: (_) => _bar,
  builder: (_) => _body,
);

Future<int> _seeThroughPixels(WidgetTester tester) async {
  final rgba = (await pixelsOf(tester, find.byType(PlatformApp))).rgba;

  var seeThrough = 0;
  // Raw RGBA, so alpha is every 4th byte.
  for (var alpha = 3; alpha < rgba.length; alpha += 4) {
    if (rgba[alpha] < 0xFF) seeThrough++;
  }

  return seeThrough;
}

void main() {
  final feature = BddFeature('openPlatformFullscreenDialog');

  Bdd(feature).scenario('covers the whole screen, status bar included').runWidgets((tester) async {
    tester.view.padding = FakeViewPadding(top: _statusBarHeight * tester.view.devicePixelRatio);
    addTearDown(tester.view.reset);
    final context = await pumpForContext(tester);
    // The bare app paints nothing, so any spot the dialog misses stays see-through.
    check(await _seeThroughPixels(tester)).isGreaterThan(0);

    unawaited(_open(context));
    await pumpTransition(tester);

    check(await _seeThroughPixels(tester)).equals(0);
  });

  Bdd(feature)
      .scenario('opens as a full-screen dialog, so its bar shows close, not back')
      .runWidgets((tester) async {
        final context = await pumpForContext(tester);

        unawaited(_open(context));
        await pumpTransition(tester);

        // The flag both bars read, not the button, since what each bar draws is Flutter's call.
        check(ModalRoute.of(tester.element(find.byWidget(_body)))!.fullscreenDialog).isTrue;
      });

  Bdd(feature).scenario('closes with the value of a Save in its bar').runWidgets((tester) async {
    // go_router's tab branches are nested navigators, while the dialog goes on the root one.
    await pumpPlatformWidget(
      tester,
      Navigator(
        onGenerateRoute: (_) => PageRouteBuilder<void>(pageBuilder: (_, _, _) => const SizedBox()),
      ),
    );
    final result = openPlatformFullscreenDialog<String>(
      context: tester.element(find.byType(SizedBox).last),
      appBarBuilder: (context) => PlatformAppBar(
        primaryAction: PlatformBarAction(
          label: _save,
          onPressed: () => Navigator.maybeOf(context)?.pop(_saved),
        ),
      ),
      builder: (_) => _body,
    );
    await pumpTransition(tester);

    await tester.tap(find.text(_save));
    await pumpTransition(tester);

    // Closed first, or the result never comes.
    check(find.byWidget(_body).evaluate()).isEmpty;
    check(await result).equals(_saved);
  });

  // With the opposite of each platform's default.
  Bdd(BddFeature('openPlatformRawDialog'))
      .scenario('closes on a tap outside only when barrierDismissible allows it')
      .runWidgets((tester) async {
        final barrierDismissible = designLanguage == .cupertino;
        unawaited(
          openPlatformRawDialog<void>(
            context: await pumpForContext(tester),
            builder: (_) => const Center(child: Text(_save)),
            barrierDismissible: barrierDismissible,
          ),
        );
        await pumpTransition(tester);
        check(find.text(_save).evaluate()).isNotEmpty;

        await tester.tapAt(const Offset(4, 4));
        await pumpTransition(tester);

        check(find.text(_save).evaluate().isEmpty).equals(barrierDismissible);
      });
}
