// Named after what it tests, not after its helper class.
// ignore_for_file: prefer-match-file-name

import 'dart:async';

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';
import 'package:platform_adaptive_widgets/src/layout/internal/debounced_action.dart';

import '../../../support/support.dart';

const _label = 'Publish';
const _spinnerKey = Key('spinner');

final Finder _content = find.text(_label);
final Finder _spinner = find.byKey(_spinnerKey);

// The work, which a scenario ends by hand.
final class _Work() {
  final _runs = <Completer<void>>[];

  int get starts => _runs.length;

  Future<void> run() {
    final runCompleter = Completer<void>();
    _runs.add(runCompleter);

    return runCompleter.future;
  }

  void end() => _runs.last.complete();

  void fail(Object error) => _runs.last.completeError(error);
}

// A fade the test can find, to read the animation each side of the swap gets.
class const _Fade(final Widget child, final Animation<double> animation) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => FadeTransition(opacity: animation, child: child);
}

/// Pumps the shared state around a button of no look.
Future<void> _pump(
  WidgetTester tester,
  _Work work, {
  AnimatedSwitcherTransitionBuilder? transition,
  PlatformRequiredInput? requiredInput,
}) => pumpInPlatformScaffold(
  tester,
  Center(
    child: DebouncedAction(
      action: PlatformBarAction(label: _label, requiredInput: requiredInput, onPressed: noop),
      work: work.run,
      transitionBuilder: transition,
      buttonBuilder: (onPressed, swap) => GestureDetector(
        onTap: onPressed,
        child: ActionSwapContent(
          const Text(_label),
          spinner: !swap.hasSpinner ? null : const SizedBox.square(key: _spinnerKey, dimension: 24),
          swap: swap,
          semanticLabel: null,
        ),
      ),
    ),
  ),
);

Future<void> _tap(WidgetTester tester) => tester.tap(find.byType(GestureDetector).last);

Future<void> _startSlowWork(WidgetTester tester) async {
  await _tap(tester);
  await pumpThrough(tester, kActionBusyDelay);

  check(because: 'the work shows', _spinner.evaluate()).isNotEmpty;
}

// The button hears of the end before the frame that shows it.
Future<void> _finish(WidgetTester tester, VoidCallback finish) async {
  finish();
  await tester.idle();
  await tester.pump();
}

Animation<double> _fadeOf(WidgetTester tester, Finder side) =>
    tester.widget<_Fade>(find.ancestor(of: side, matching: find.byType(_Fade)).first).animation;

// Waits on the swap's own animation, so a scenario holds however long it takes.
Future<void> _settle(WidgetTester tester) async {
  while (_fadeOf(tester, _content).isAnimating) {
    await tester.pump(const Duration(milliseconds: 16));
  }
}

// Neither look decides any of it, so each scenario runs once.
void main() {
  final feature = BddFeature('Debounced action');

  Bdd(feature)
      .scenario('ignores taps while its work runs, then takes the next one')
      .runWidgets((tester) async {
        final work = _Work();
        await _pump(tester, work, transition: _Fade.new);

        await _tap(tester);
        await tester.pump();
        await _tap(tester);
        await pumpThrough(tester, kActionBusyDelay);
        await _tap(tester);
        check(because: 'while it runs', work.starts).equals(1);

        // Lets the fade in finish, so there's one to come back from.
        await _settle(tester);
        await _finish(tester, work.end);
        await _tap(tester);

        check(because: 'once it is done', work.starts).equals(2);
      }, variant: androidOnly);

  Bdd(feature)
      .scenario('shows nothing for work that ends before the delay')
      .runWidgets((tester) async {
        final work = _Work();
        await _pump(tester, work);

        await _tap(tester);
        await tester.pump(kActionBusyDelay - const Duration(milliseconds: 1));
        check(because: 'just before the delay', _spinner.evaluate()).isEmpty;

        work.end();
        await pumpThrough(tester, kActionBusyDelay);

        check(because: 'after it', _spinner.evaluate()).isEmpty;
      }, variant: androidOnly);

  Bdd(feature)
      .scenario('runs the transition it is given between its content and the spinner, both ways')
      .runWidgets((tester) async {
        final work = _Work();
        await _pump(tester, work, transition: _Fade.new);
        ({AnimationStatus content, AnimationStatus spinner}) directions() =>
            (content: _fadeOf(tester, _content).status, spinner: _fadeOf(tester, _spinner).status);

        await _startSlowWork(tester);
        check(
          because: 'on the way in',
          directions(),
        ).equals((content: .reverse, spinner: .forward));

        await _settle(tester);
        await _finish(tester, work.end);

        check(
          because: 'on the way out',
          directions(),
        ).equals((content: .forward, spinner: .reverse));
      }, variant: androidOnly);

  Bdd(feature)
      .scenario('swaps at once when the device asks for less motion, even after it is built')
      .runOutlineWidgets<FakeAccessibilityFeatures>(
        examples: const {
          "Android's Remove animations": FakeAccessibilityFeatures(disableAnimations: true),
          "iOS's Reduce Motion": FakeAccessibilityFeatures(reduceMotion: true),
        },
        outline: (tester, lessMotion) async {
          await _pump(tester, _Work(), transition: _Fade.new);

          tester.platformDispatcher.accessibilityFeaturesTestValue = lessMotion;
          addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
          await _startSlowWork(tester);

          check(_fadeOf(tester, _content).value).equals(0);
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario('keeps its width while busy, so its neighbours stay put')
      .runWidgets((tester) async {
        await _pump(tester, _Work());
        final idleWidth = tester.getSize(find.byType(ActionSwapContent)).width;

        await _startSlowWork(tester);

        check(tester.getSize(find.byType(ActionSwapContent)).width).equals(idleWidth);
      }, variant: androidOnly);

  Bdd(feature).scenario('holds its work until its input is in').runWidgets((tester) async {
    final work = _Work();
    final isInNotifier = ValueNotifier(false);
    addTearDown(isInNotifier.dispose);
    var asks = 0;
    await _pump(
      tester,
      work,
      requiredInput: PlatformRequiredInput(
        listenable: isInNotifier,
        isComplete: () => isInNotifier.value,
        onIncomplete: () => asks++,
      ),
    );

    await _tap(tester);
    check((asks: asks, starts: work.starts)).equals((asks: 1, starts: 0));

    isInNotifier.value = true;
    await _tap(tester);
    check((asks: asks, starts: work.starts)).equals((asks: 1, starts: 1));
  }, variant: androidOnly);

  Bdd(feature).scenario('takes taps again once its work fails').runWidgets((tester) async {
    final work = _Work();
    await _pump(tester, work);
    // A zone of its own, where the error can land.
    await runZonedGuarded(() => _tap(tester), (_, _) => noop());

    await _finish(tester, () => work.fail(StateError('offline')));
    await _tap(tester);

    check(work.starts).equals(2);
  }, variant: androidOnly);

  Bdd(feature).scenario("lets its work's error through").runWidgets((tester) async {
    final work = _Work();
    final errors = <Object>[];
    final error = StateError('offline');
    await _pump(tester, work);
    // As an app's error handler would catch it.
    await runZonedGuarded(() => _tap(tester), (error, _) => errors.add(error));

    await _finish(tester, () => work.fail(error));

    check(errors).deepEquals([error]);
  }, variant: androidOnly);
}
