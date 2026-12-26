// Named after what it tests, not after its helper class.
// ignore_for_file: prefer-match-file-name

import 'dart:ui' show SemanticsRole;

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/src/interaction/internal/busy_state_builder.dart';
import 'package:platform_adaptive_widgets/src/painting/internal/short_wait_spinner.dart'
    show ShortWaitSpinner, kShortWaitDelay;

import '../../../support/support.dart';

const _label = 'Publish';
const _textColour = Color(0xFF00695C);
const _iconColour = Color(0xFFD81B60);

final Finder _button = find.byType(GestureDetector).last;
final Finder _content = find.text(_label);
final Finder _spinner = find.byType(ShortWaitSpinner);
final Finder _swap = find.ancestor(of: _content, matching: find.byType(Stack)).first;

// A fade the test can find, to read the animation each side of the swap gets.
class const _Fade(final Widget child, final Animation<double> animation) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => FadeTransition(opacity: animation, child: child);
}

Future<void> _pump(
  WidgetTester tester, {
  bool isBusy = false,
  bool isIcon = false,
  bool keepsContent = false,
  double? iconSize,
  double maxWidth = .infinity,
  AnimatedSwitcherTransitionBuilder? transition,
}) => pumpInPlatformScaffold(
  tester,
  Center(
    child: BusyStateBuilder(
      isBusy: isBusy,
      content: const Text(_label),
      isIcon: isIcon,
      keepsContent: keepsContent,
      transitionBuilder: transition,
      builder: (isBusy, child) => GestureDetector(
        onTap: isBusy ? null : noop,
        // Real buttons set their content's size and colours like this.
        child: IconTheme.merge(
          data: IconThemeData(size: iconSize, color: _iconColour),
          child: DefaultTextStyle.merge(
            style: const TextStyle(color: _textColour),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: child,
            ),
          ),
        ),
      ),
    ),
  ),
);

Future<void> _pumpUntilBusy(
  WidgetTester tester, {
  bool isIcon = false,
  bool keepsContent = false,
  double? iconSize,
  AnimatedSwitcherTransitionBuilder? transition,
}) async {
  await _pump(
    tester,
    isBusy: true,
    isIcon: isIcon,
    keepsContent: keepsContent,
    iconSize: iconSize,
    transition: transition,
  );
  await pumpThrough(tester, kShortWaitDelay);

  check(because: 'the spinner shows', _spinner.evaluate()).isNotEmpty;
}

bool _isButtonOn(WidgetTester tester) => tester.widget<GestureDetector>(_button).onTap != null;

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
  final feature = BddFeature('Busy state builder');

  Bdd(feature)
      .scenario('shows nothing for work that ends before the delay')
      .runWidgets((tester) async {
        await _pump(tester);

        await _pump(tester, isBusy: true);
        await tester.pump(kShortWaitDelay - const Duration(milliseconds: 1));
        check(because: 'just before the delay', _spinner.evaluate()).isEmpty;
        check(because: 'its button is still on', _isButtonOn(tester)).isTrue;

        await _pump(tester);
        await pumpThrough(tester, kShortWaitDelay);

        check(because: 'after it', _spinner.evaluate()).isEmpty;
      }, variant: androidOnly);

  // An app's own loading, like a sign-in on launch.
  Bdd(feature)
      .scenario('shows the spinner for work that already ran when it was built')
      .runWidgets((tester) async {
        await _pump(tester, isBusy: true);
        check(because: 'before the delay', _spinner.evaluate()).isEmpty;

        await pumpThrough(tester, kShortWaitDelay);

        check(_spinner.evaluate()).isNotEmpty;
      }, variant: androidOnly);

  Bdd(feature).scenario("puts the spinner in its content's place").runWidgets((tester) async {
    await _pump(tester);
    check(because: 'before it is busy', _paintsText(tester)).isTrue;

    await _pumpUntilBusy(tester);

    check(because: 'its content is hidden', _paintsText(tester)).isFalse;
    check((tester.getCenter(_spinner) - tester.getCenter(_content)).distance).isLessThan(0.5);
  }, variant: androidOnly);

  Bdd(feature)
      .scenario("keeps its content's state")
      .runOutlineWidgets<bool>(
        examples: {'hidden': false, 'beside the spinner': true},
        outline: (tester, keepsContent) async {
          await _pump(tester, keepsContent: keepsContent);
          final idleElement = tester.element(_content);

          await _pumpUntilBusy(tester, keepsContent: keepsContent);

          check(tester.element(_content)).identicalTo(idleElement);
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario('keeps its size while busy, so nothing around it moves')
      .runWidgets((tester) async {
        await _pump(tester);
        final idleSize = tester.getSize(_swap);

        await _pumpUntilBusy(tester);

        check(tester.getSize(_swap)).equals(idleSize);
      }, variant: androidOnly);

  // Beside content it keeps, a button only gets wider.
  Bdd(feature)
      .scenario("gets no taller for a spinner that's taller than its content")
      .runWidgets((tester) async {
        await _pump(tester, keepsContent: true);
        final idleHeight = tester.getSize(_button).height;

        await _pumpUntilBusy(tester, keepsContent: true);

        check(because: 'the spinner', tester.getSize(_spinner).height).isGreaterThan(idleHeight);
        check(tester.getSize(_button).height).equals(idleHeight);
      }, variant: androidOnly);

  Bdd(feature)
      .scenario("draws the spinner as big as the button's icon, and never under M3's smallest")
      .runOutlineWidgets<({double icon, double spinner})>(
        examples: const {
          "a big button's icon": (icon: 40, spinner: 40),
          "a small button's icon": (icon: 18, spinner: 24),
        },
        outline: (tester, sizes) async {
          await _pump(tester, iconSize: sizes.icon);

          await _pumpUntilBusy(tester, iconSize: sizes.icon);

          check(tester.getSize(_spinner)).equals(.square(sizes.spinner));
        },
        variant: androidOnly,
      );

  // iOS has no smallest one, and its spinner only scales as a whole.
  Bdd(feature)
      .scenario("draws the spinner no bigger than a small button's icon on iOS")
      .runWidgets((tester) async {
        const iconSize = 18.0;
        await _pump(tester, iconSize: iconSize);

        await _pumpUntilBusy(tester, iconSize: iconSize);

        final scale = tester.getRect(actionSpinner).width / tester.getSize(actionSpinner).width;
        final radius = tester.widget<CupertinoActivityIndicator>(actionSpinner).radius;
        check(radius * 2 * scale).isCloseTo(iconSize, 0.01);
      }, variant: iosOnly);

  Bdd(feature)
      .scenario('wraps content it keeps, if that is too long for its line')
      .runWidgets((tester) async {
        const maxWidth = 60.0;

        await _pump(tester, keepsContent: true, maxWidth: maxWidth);

        check(tester.getSize(_content).width).isLessOrEqual(maxWidth);
      }, variant: androidOnly);

  Bdd(feature)
      .scenario("draws the spinner in its content's own colour")
      .runOutlineWidgets<({bool isIcon, Color colour})>(
        examples: const {
          'text': (isIcon: false, colour: _textColour),
          'an icon': (isIcon: true, colour: _iconColour),
        },
        outline: (tester, content) async {
          await _pump(tester, isIcon: content.isIcon);

          await _pumpUntilBusy(tester, isIcon: content.isIcon);

          check(tester.widget<ShortWaitSpinner>(_spinner).color).equals(content.colour);
        },
        variant: androidOnly,
      );

  // On iOS its role would replace the button's.
  Bdd(feature)
      .scenario('keeps the spinner from screen readers, which read the button')
      .runWidgets((tester) async {
        final semantics = tester.ensureSemantics();

        await _pumpUntilBusy(tester);

        check(readNodes().map((data) => data.role))
            .not(.it()..contains(SemanticsRole.loadingSpinner));
        semantics.dispose();
      }, variant: androidOnly);

  Bdd(feature)
      .scenario('runs the transition it is given between its content and the spinner, both ways')
      .runWidgets((tester) async {
        ({AnimationStatus content, AnimationStatus spinner}) directions() =>
            (content: _fadeOf(tester, _content).status, spinner: _fadeOf(tester, _spinner).status);
        await _pump(tester, transition: _Fade.new);

        await _pumpUntilBusy(tester, transition: _Fade.new);
        check(
          because: 'on the way in',
          directions(),
        ).equals((content: .reverse, spinner: .forward));

        await _settle(tester);
        await _pump(tester, transition: _Fade.new);

        check(
          because: 'on the way out',
          directions(),
        ).equals((content: .forward, spinner: .reverse));
      }, variant: androidOnly);

  Bdd(feature)
      .scenario('keeps its button on until its content has faded out')
      .runWidgets((tester) async {
        await _pump(tester, transition: _Fade.new);

        await _pumpUntilBusy(tester, transition: _Fade.new);
        check(because: 'as it fades', _isButtonOn(tester)).isTrue;
        await _settle(tester);

        check(because: 'once it has', _isButtonOn(tester)).isFalse;
      }, variant: androidOnly);

  // As a Continue does, whose work opens the next screen.
  Bdd(feature).scenario('lets its work close the screen under a press').runWidgets((tester) async {
    await _pump(tester);
    await _pumpUntilBusy(tester);
    final pressGesture = await tester.startGesture(tester.getCenter(_button));

    await _pump(tester);
    await tester.pumpWidget(const SizedBox());
    await pressGesture.up();

    check(tester.takeException()).isNull;
  }, variant: androidOnly);

  Bdd(feature)
      .scenario('swaps at once when the device asks for less motion, even after it is built')
      .runWidgets((tester) async {
        await _pump(tester, transition: _Fade.new);

        askForLessMotion(tester);
        await _pumpUntilBusy(tester, transition: _Fade.new);

        check(_fadeOf(tester, _content).value).equals(0);
      }, variant: androidOnly);
}
