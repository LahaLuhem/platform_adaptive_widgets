// Named after what it tests, not its guarded page.
// ignore_for_file: prefer-match-file-name

import 'dart:async';

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show showCupertinoSheet;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';
import 'package:platform_adaptive_widgets/src/dialogs/internal/asking_cupertino_sheet.dart';

import '../../../support/support.dart';

const _bodyKey = Key('body');
// Painted, so it takes touches.
const _page = PlatformScaffold(
  body: ColoredBox(key: _bodyKey, color: Color(0xFFFFFFFF), child: SizedBox.expand()),
);
const _saved = 'saved';

final Finder _body = find.byKey(_bodyKey);

typedef _Opener = Future<String?> Function(BuildContext context, Widget contentWidget);

Future<String?> _openAsking(BuildContext context, Widget contentWidget) => showAskingCupertinoSheet(
  context: context,
  settings: null,
  scrollableBuilder: (_, _) => contentWidget,
);

Future<String?> _openPlain(BuildContext context, Widget contentWidget) =>
    showCupertinoSheet(context: context, scrollableBuilder: (_, _) => contentWidget);

/// Pulls the sheet past half, where letting go closes it.
Future<TestGesture> _pullDown(WidgetTester tester) async {
  final swipeGesture = await tester.startGesture(tester.getCenter(_body));
  // Over a tap target, the first move only starts the swipe.
  await swipeGesture.moveBy(const Offset(0, kDragSlopDefault));
  await swipeGesture.moveBy(Offset(0, tester.getSize(_body).height * 0.7));

  return swipeGesture;
}

/// Where the sheet is each frame after a swipe, null once it's gone.
Future<List<double?>> _fallOf(WidgetTester tester, _Opener open, Widget contentWidget) async {
  unawaited(open(await pumpForContext(tester), contentWidget));
  await pumpTransition(tester);
  await (await _pullDown(tester)).up();

  final tops = <double?>[];
  for (var frame = 0; frame < 40; frame++) {
    await tester.pump(const Duration(milliseconds: 16));
    tops.add(_body.evaluate().isEmpty ? null : tester.getTopLeft(_body).dy);
  }

  return tops;
}

void main() {
  final feature = BddFeature('showAskingCupertinoSheet');

  Bdd(feature)
      .scenario('goes back into place and asks once after a swipe')
      .runOutlineWidgets<Future<void> Function(TestGesture swipeGesture)>(
        examples: {
          'let go': (swipeGesture) => swipeGesture.up(),
          'cut short by the system': (swipeGesture) => swipeGesture.cancel(),
        },
        outline: (tester, endSwipe) async {
          var askCount = 0;
          unawaited(_openAsking(await pumpForContext(tester), _Guarded(onAsk: (_) => askCount++)));
          await pumpTransition(tester);
          final restingRect = tester.getRect(_body);

          await endSwipe(await _pullDown(tester));
          await pumpTransition(tester);

          check(askCount).equals(1);
          check(tester.getRect(_body)).equals(restingRect);
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario('asks when touched while still moving')
      .runOutlineWidgets<Future<void> Function(WidgetTester tester)>(
        examples: {
          // Its content takes no touches meanwhile, but its swipe does.
          'caught again on its way back': (tester) async {
            await pumpTransition(tester);
            final shortGesture = await tester.startGesture(tester.getCenter(_body));
            await shortGesture.moveBy(const Offset(0, 100));
            await shortGesture.up();
            await tester.pump(const Duration(milliseconds: 100));
            await (await _pullDown(tester)).up();
          },
          // That early, a mere touch closes the plain sheet.
          'touched on its way up': (tester) async {
            await tester.pump();
            await tester.pump(const Duration(milliseconds: 100));
            await tester.tapAt(tester.getRect(_body).topCenter + const Offset(0, 20));
          },
        },
        outline: (tester, touch) async {
          var askCount = 0;
          unawaited(_openAsking(await pumpForContext(tester), _Guarded(onAsk: (_) => askCount++)));

          await touch(tester);
          await pumpTransition(tester);

          check(askCount).equals(1);
          check(_body.evaluate()).isNotEmpty;
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario('closes on a swipe like the plain sheet')
      .runOutlineWidgets<Widget>(
        examples: {
          'with nothing to ask': _page,
          'once its PopScope lets go': const _Guarded(onAsk: Navigator.pop),
        },
        outline: (tester, contentWidget) async {
          final plainTops = await _fallOf(tester, _openPlain, _page);
          // It slid away, rather than staying or vanishing.
          check(plainTops.last).isNull;
          check(plainTops.nonNulls.toSet().length).isGreaterThan(2);

          check(await _fallOf(tester, _openAsking, contentWidget)).deepEquals(plainTops);
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario("closes with a mid-swipe Save's value, without asking")
      .runWidgets((tester) async {
        var askCount = 0;
        final resultFuture = _openAsking(
          await pumpForContext(tester),
          _Guarded(onAsk: (_) => askCount++),
        );
        await pumpTransition(tester);
        // The tap on Save lifts a finger too.
        await tester.tap(_body);
        final swipeGesture = await _pullDown(tester);

        Navigator.pop(tester.element(_body), _saved);
        await swipeGesture.up();
        await pumpTransition(tester);

        check(askCount).equals(0);
        check(await resultFuture).equals(_saved);
      }, variant: iosOnly);

  // A swipe left on blocks touches in the whole app.
  Bdd(feature).scenario('still takes touches after an ask that throws').runWidgets((tester) async {
    var tapCount = 0;
    final errors = <Object>[];
    unawaited(
      _openAsking(
        await pumpForContext(tester),
        _Guarded(
          onAsk: (_) => throw StateError('ask'),
          child: GestureDetector(onTap: () => tapCount++, child: _page),
        ),
      ),
    );
    await pumpTransition(tester);

    await runZonedGuarded(
      () async => await (await _pullDown(tester)).up(),
      (error, _) => errors.add(error),
    );
    await pumpTransition(tester);
    check(errors).length.equals(1);

    await tester.tap(_body);
    check(tapCount).equals(1);
  }, variant: iosOnly);
}

/// A page that won't close, and runs [onAsk] at each try.
class const _Guarded({
  required final void Function(BuildContext context) onAsk,
  final Widget child = _page,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PopScope<Object?>(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) onAsk(context);
    },
    child: child,
  );
}
