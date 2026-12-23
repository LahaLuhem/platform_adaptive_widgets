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

final Finder _button = find.byType(GestureDetector).last;
final Finder _swap = find.byType(ActionSwapContent);
final Finder _content = find.text(_label);
final Finder _spinner = find.byKey(_spinnerKey);

// A fade the test can find, to read the animation each side of the swap gets.
class const _Fade(final Widget child, final Animation<double> animation) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => FadeTransition(opacity: animation, child: child);
}

Future<void> _pump(
  WidgetTester tester,
  SlowWork work, {
  double? iconSize,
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
        // Real buttons size their icon like this.
        child: IconTheme.merge(
          data: IconThemeData(size: iconSize),
          child: ActionSwapContent(
            const Text(_label),
            // Way too big on purpose, so only the slot can bring it down.
            spinner: !swap.hasSpinner
                ? null
                : const SizedBox.square(key: _spinnerKey, dimension: 120),
            swap: swap,
            semanticLabel: null,
          ),
        ),
      ),
    ),
  ),
);

Future<void> _startSlowWork(WidgetTester tester) async {
  await tapUntilBusy(tester, _button);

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

// Hidden content stays in the tree, so only its painting tells.
bool _paintsText(WidgetTester tester) {
  final recordingCanvas = TestRecordingCanvas();
  tester.renderObject(_swap).paint(TestRecordingPaintingContext(recordingCanvas), .zero);

  return recordingCanvas.invocations.any(
    (recorded) => recorded.invocation.memberName == #drawParagraph,
  );
}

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
        final work = SlowWork();
        await _pump(tester, work, transition: _Fade.new);

        await tester.tap(_button);
        await tester.pump();
        await tester.tap(_button);
        await pumpThrough(tester, kActionBusyDelay);
        await tester.tap(_button);
        check(because: 'while it runs', work.starts).equals(1);

        // Lets the fade in finish, so there's one to come back from.
        await _settle(tester);
        await _finish(tester, work.end);
        await tester.tap(_button);

        check(because: 'once it is done', work.starts).equals(2);
      }, variant: androidOnly);

  Bdd(feature)
      .scenario('shows nothing for work that ends before the delay')
      .runWidgets((tester) async {
        final work = SlowWork();
        await _pump(tester, work);

        await tester.tap(_button);
        await tester.pump(kActionBusyDelay - const Duration(milliseconds: 1));
        check(because: 'just before the delay', _spinner.evaluate()).isEmpty;

        work.end();
        await pumpThrough(tester, kActionBusyDelay);

        check(because: 'after it', _spinner.evaluate()).isEmpty;
      }, variant: androidOnly);

  Bdd(feature).scenario("puts the spinner in its content's place").runWidgets((tester) async {
    await _pump(tester, SlowWork());
    check(because: 'before the tap', _paintsText(tester)).isTrue;

    await _startSlowWork(tester);

    check(because: 'its content is hidden', _paintsText(tester)).isFalse;
    check((tester.getCenter(_spinner) - tester.getCenter(_content)).distance).isLessThan(0.5);
  }, variant: androidOnly);

  Bdd(feature)
      .scenario('keeps its size while busy, so nothing around it moves')
      .runWidgets((tester) async {
        await _pump(tester, SlowWork());
        final idleSize = tester.getSize(_swap);

        await _startSlowWork(tester);

        check(tester.getSize(_swap)).equals(idleSize);
      }, variant: androidOnly);

  Bdd(feature)
      .scenario("draws the spinner as big as the button's icon, and never under M3's smallest")
      .runOutlineWidgets<({double icon, double spinner})>(
        examples: const {
          "a big button's icon": (icon: 40, spinner: 40),
          "a small button's icon": (icon: 18, spinner: 24),
        },
        outline: (tester, sizes) async {
          await _pump(tester, SlowWork(), iconSize: sizes.icon);

          await _startSlowWork(tester);

          check(tester.getSize(_spinner)).equals(.square(sizes.spinner));
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario('runs the transition it is given between its content and the spinner, both ways')
      .runWidgets((tester) async {
        final work = SlowWork();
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

  // An iOS button greys the moment it's off.
  Bdd(feature)
      .scenario("keeps its button on until its content has faded out, so it doesn't fade out grey")
      .runWidgets((tester) async {
        await _pump(tester, SlowWork(), transition: _Fade.new);

        await _startSlowWork(tester);

        check(tester.widget<GestureDetector>(_button).onTap).isNotNull();
      }, variant: androidOnly);

  Bdd(feature)
      .scenario('swaps at once when the device asks for less motion, even after it is built')
      .runWidgets((tester) async {
        await _pump(tester, SlowWork(), transition: _Fade.new);

        askForLessMotion(tester);
        await _startSlowWork(tester);

        check(_fadeOf(tester, _content).value).equals(0);
      }, variant: androidOnly);

  Bdd(feature).scenario('holds its work until its input is in').runWidgets((tester) async {
    final work = SlowWork();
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

    await tester.tap(_button);
    check((asks: asks, starts: work.starts)).equals((asks: 1, starts: 0));

    isInNotifier.value = true;
    await tester.tap(_button);
    check((asks: asks, starts: work.starts)).equals((asks: 1, starts: 1));
  }, variant: androidOnly);

  Bdd(feature).scenario('takes taps again once its work fails').runWidgets((tester) async {
    final work = SlowWork();
    await _pump(tester, work);
    // A zone of its own, where the error can land.
    await runZonedGuarded(() => tester.tap(_button), (_, _) => noop());

    await _finish(tester, () => work.fail(StateError('offline')));
    await tester.tap(_button);

    check(work.starts).equals(2);
  }, variant: androidOnly);

  Bdd(feature).scenario("lets its work's error through").runWidgets((tester) async {
    final work = SlowWork();
    final errors = <Object>[];
    final error = StateError('offline');
    await _pump(tester, work);
    // As an app's error handler would catch it.
    await runZonedGuarded(() => tester.tap(_button), (error, _) => errors.add(error));

    await _finish(tester, () => work.fail(error));

    check(errors).deepEquals([error]);
  }, variant: androidOnly);
}
