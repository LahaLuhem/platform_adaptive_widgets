import 'dart:math' as math;

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:collection/collection.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoButton, CupertinoColors, CupertinoThemeData;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show ButtonStyle, ColorScheme, FilledButtonThemeData, Icons, Material, ThemeData;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';
import 'package:platform_adaptive_widgets/src/painting/internal/short_wait_spinner.dart'
    show kShortWaitDelay;

import '../../../support/support.dart';

const _label = 'Save';

const _icon = Icons.save;

// Below this, a fill or an outline reads as gray. M3's grays keep a trace of the theme's hue.
const _grayChromaLimit = 0.07;

// A delete and a discard take the same branch.
const _destructive = PlatformActionKind.delete;

final _emphases = {for (final emphasis in PlatformButtonEmphasis.values) emphasis.name: emphasis};

// Pins every button colour, which the red has to beat. The default onError is onPrimary's white, which
// would hide a label left on onPrimary.
final _pinnedTheme = pinnedColoursTheme(
  colorScheme: ColorScheme.fromSeed(
    seedColor: const Color(0xFF6750A4),
    onError: const Color(0xFFFFE082),
  ),
);

// What sits behind the label, which is how M3 and the HIG both rank buttons.
enum _Backdrop() {
  accent,
  tint,
  gray,
  none,
}

// The 3 ways to build one. Material builds each from its own class or factory.
enum _Shape() {
  child,
  iconAndLabel,
  iconOnly,
}

// What can show on one.
enum _Part() {
  spinner,
  icon,
  label,
}

// Colours the icons apart from the text, as an app theme might.
final _twoColourTheme = ThemeData(
  filledButtonTheme: const FilledButtonThemeData(
    style: ButtonStyle(iconColor: WidgetStatePropertyAll(Color(0xFFFFC107))),
  ),
);

typedef _Drawn = ({Color? fill, Color? outline, Color content});

class const _Button(
  final PlatformButtonEmphasis emphasis, {
  final _Shape shape = .child,
  final PlatformActionKind actionKind = .normal,
  final bool isEnabled = true,
  final bool isBusy = false,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => switch (shape) {
    .child => PlatformButton(
      onPressed: noop,
      emphasis: emphasis,
      actionKind: actionKind,
      isEnabled: isEnabled,
      isBusy: isBusy,
      child: const Text(_label),
    ),
    .iconAndLabel => PlatformButton.icon(
      onPressed: noop,
      emphasis: emphasis,
      actionKind: actionKind,
      isEnabled: isEnabled,
      isBusy: isBusy,
      icon: const Icon(_icon),
      label: const Text(_label),
    ),
    .iconOnly => PlatformButton.iconOnly(
      onPressed: noop,
      emphasis: emphasis,
      actionKind: actionKind,
      isEnabled: isEnabled,
      isBusy: isBusy,
      icon: const Icon(_icon, semanticLabel: 'Disk'),
      label: _label,
    ),
  };
}

Future<void> _pump(
  WidgetTester tester,
  _Button button, {
  ThemeData? materialTheme,
  CupertinoThemeData? cupertinoTheme,
}) async {
  await pumpInPlatformScaffold(
    tester,
    Center(child: button),
    materialTheme: materialTheme,
    cupertinoTheme: cupertinoTheme,
  );
  // Material eases a label into its new color.
  await pumpTransition(tester);
}

// A plain copy: a Cupertino color never equals a plain one, and can't print once its button is gone.
Color _plain(Color color) => Color(color.toARGB32());

({Color? color, ShapeBorder? shape}) _surface(WidgetTester tester) {
  switch (designLanguage) {
    case .material:
      final material = tester.widget<Material>(
        find.descendant(of: find.byType(PlatformButton), matching: find.byType(Material)).first,
      );

      return (color: material.color, shape: material.shape);
    case .cupertino:
      final box = tester.widget<DecoratedBox>(
        find
            .descendant(of: find.byType(CupertinoButton), matching: find.byType(DecoratedBox))
            .first,
      );
      final decoration = box.decoration as ShapeDecoration;

      return (color: decoration.color, shape: decoration.shape);
  }
}

// A clear color draws nothing.
Color? _shown(Color? color) => color == null || color.a == 0 ? null : _plain(color);

_Drawn _drawn(WidgetTester tester) {
  final surface = _surface(tester);
  final shape = surface.shape;
  final outline = shape is OutlinedBorder && shape.side.style != .none ? shape.side.color : null;

  return (
    fill: _shown(surface.color),
    outline: _shown(outline),
    // The first glyph on it: the icon where there is one, or else the label.
    content: _plain(
      paintedStyle(
        tester,
        find.descendant(of: find.byType(PlatformButton), matching: find.byType(RichText)).first,
      ).color!,
    ),
  );
}

// How much color it adds over a white page.
double _chroma(Color color) {
  final channels = [color.r, color.g, color.b];

  return (channels.reduce(math.max) - channels.reduce(math.min)) * color.a;
}

_Backdrop _backdrop(WidgetTester tester) {
  final drawn = _drawn(tester);
  final accent = _plain(PlatformTheme.of(tester.element(find.byType(PlatformButton))).primaryColor);

  return switch (drawn.fill ?? drawn.outline) {
    null => .none,
    final color when color == accent => .accent,
    final color when _chroma(color) < _grayChromaLimit => .gray,
    _ => .tint,
  };
}

// What shows on the button, from left to right. A hidden part stays in the tree, so its painting tells.
List<_Part> _shownParts(WidgetTester tester) {
  final buttonFinder = find.byType(PlatformButton);
  final recordingCanvas = TestRecordingCanvas();
  tester.renderObject(buttonFinder).paint(TestRecordingPaintingContext(recordingCanvas), .zero);
  final paintedOffsets = recordingCanvas.invocations
      .where((recorded) => recorded.invocation.memberName == #drawParagraph)
      .map((recorded) => recorded.invocation.positionalArguments.last as Offset);
  bool isPainted(Finder finder) {
    if (finder.evaluate().isEmpty) return false;

    final partOffset = tester.getTopLeft(finder) - tester.getTopLeft(buttonFinder);

    return paintedOffsets.any((paintedOffset) => (paintedOffset - partOffset).distance < 0.5);
  }

  final iconFinder = find.byIcon(_icon);
  final labelFinder = find.text(_label);
  final shownFinders = {
    if (actionSpinner.evaluate().isNotEmpty) _Part.spinner: actionSpinner,
    if (isPainted(iconFinder)) _Part.icon: iconFinder,
    if (isPainted(labelFinder)) _Part.label: labelFinder,
  };

  return shownFinders.keys.sortedBy((part) => tester.getCenter(shownFinders[part]!).dx);
}

void main() {
  final feature = BddFeature('PlatformButton');

  Bdd(feature)
      .scenario('draws each emphasis the same way on both platforms')
      .runOutlineWidgets<({PlatformButtonEmphasis emphasis, _Backdrop backdrop})>(
        examples: {
          'high: the accent': (emphasis: .high, backdrop: .accent),
          'medium: a light colored fill': (emphasis: .medium, backdrop: .tint),
          'mediumNeutral: a gray fill or outline': (emphasis: .mediumNeutral, backdrop: .gray),
          'low: nothing': (emphasis: .low, backdrop: .none),
        },
        outline: (tester, row) async {
          for (final shape in _Shape.values) {
            await _pump(tester, _Button(row.emphasis, shape: shape));

            check(because: shape.name, _backdrop(tester)).equals(row.backdrop);
          }
        },
      );

  // cupertino_ui's own default is large (https://github.com/flutter/flutter/issues/196373).
  Bdd(feature)
      .scenario("is medium by default on iOS, like UIKit's and SwiftUI's")
      .runWidgets((tester) async {
        await _pump(tester, const _Button(.high));
        final platformButtonSize = tester.getSize(find.byType(PlatformButton));

        await pumpInPlatformScaffold(
          tester,
          const Center(
            child: CupertinoButton.filled(sizeStyle: .medium, onPressed: noop, child: Text(_label)),
          ),
        );

        check(platformButtonSize).equals(tester.getSize(find.byType(CupertinoButton)));
      }, variant: iosOnly);

  Bdd(feature)
      .scenario("draws a destructive action as if the accent were red on iOS, whatever the app's")
      .runOutlineWidgets<PlatformButtonEmphasis>(
        examples: _emphases,
        outline: (tester, emphasis) async {
          for (final shape in _Shape.values) {
            await _pump(
              tester,
              _Button(emphasis, shape: shape),
              cupertinoTheme: const CupertinoThemeData(primaryColor: CupertinoColors.systemRed),
            );
            final harmlessInRed = _drawn(tester);
            await _pump(
              tester,
              _Button(emphasis, shape: shape, actionKind: _destructive),
              cupertinoTheme: pinnedCupertinoTheme,
            );

            check(because: shape.name, _drawn(tester)).equals(harmlessInRed);
          }
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario("draws a destructive action in the error colours over the app's own on Android")
      .runOutlineWidgets<
        ({
          PlatformButtonEmphasis emphasis,
          Color? Function(ColorScheme) fill,
          Color Function(ColorScheme) content,
        })
      >(
        examples: {
          'high: on an error fill': (
            emphasis: .high,
            fill: (scheme) => scheme.error,
            content: (scheme) => scheme.onError,
          ),
          'medium: on an error container': (
            emphasis: .medium,
            fill: (scheme) => scheme.errorContainer,
            content: (scheme) => scheme.onErrorContainer,
          ),
          'mediumNeutral: in error': (
            emphasis: .mediumNeutral,
            fill: (_) => null,
            content: (scheme) => scheme.error,
          ),
          'low: in error': (emphasis: .low, fill: (_) => null, content: (scheme) => scheme.error),
        },
        outline: (tester, row) async {
          final scheme = _pinnedTheme.colorScheme;
          for (final shape in _Shape.values) {
            await _pump(tester, _Button(row.emphasis, shape: shape), materialTheme: _pinnedTheme);
            final harmless = _drawn(tester);
            await _pump(
              tester,
              _Button(row.emphasis, shape: shape, actionKind: _destructive),
              materialTheme: _pinnedTheme,
            );

            check(because: shape.name, _drawn(tester)).equals((
              fill: _shown(row.fill(scheme)),
              outline: harmless.outline,
              content: _plain(row.content(scheme)),
            ));
          }
        },
        variant: androidOnly,
      );

  // Every rank greys out from the same role, so one button covers all.
  Bdd(feature)
      .scenario('draws a disabled destructive action like any disabled one on Android')
      .runWidgets((tester) async {
        await _pump(tester, const _Button(.high, isEnabled: false));
        final harmless = _drawn(tester);
        await _pump(tester, const _Button(.high, actionKind: _destructive, isEnabled: false));

        check(_drawn(tester)).equals(harmless);
      }, variant: androidOnly);

  // Each emphasis is its own Material button. iOS builds the parts once, for all.
  Bdd(feature)
      .scenario('shows the parts it was given once each on Android')
      .runOutlineWidgets<PlatformButtonEmphasis>(
        examples: _emphases,
        outline: (tester, emphasis) async {
          for (final shape in _Shape.values) {
            await _pump(tester, _Button(emphasis, shape: shape));

            check(because: shape.name, (
              icons: find.byIcon(_icon).evaluate().length,
              labels: find.text(_label).evaluate().length,
            )).equals(switch (shape) {
              .child => (icons: 0, labels: 1),
              .iconAndLabel => (icons: 1, labels: 1),
              .iconOnly => (icons: 1, labels: 0),
            });
          }
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario('names an icon-only button for screen readers on both platforms')
      .runOutlineWidgets<PlatformButtonEmphasis>(
        examples: _emphases,
        outline: (tester, emphasis) async {
          await _pump(tester, _Button(emphasis, shape: .iconOnly));

          check(buttonsNamed(_label).evaluate()).isNotEmpty;
        },
      );

  // Material reads the 2 apart.
  Bdd(feature)
      .scenario("reads an app's own hint along with the button it's on")
      .runWidgets((tester) async {
        const hint = 'Saves the draft';
        await pumpInPlatformScaffold(tester, Semantics(hint: hint, child: const _Button(.high)));

        final buttonSemanticsData = buttonsNamed(_label).evaluate().single.getSemanticsData();
        check(
          because:
              'If upstream says "enabled" itself now (https://github.com/flutter/flutter/issues/195514), '
              'drop DisabledSemantics around the button.',
          buttonSemanticsData.hint,
        ).equals(hint);
      }, variant: iosOnly);

  final busyButton = BddFeature('Busy PlatformButton');

  // By the HIG and M3. M3 is silent on an icon with a label, where Google's own apps keep the label.
  Bdd(busyButton)
      .scenario('shows the spinner where each platform puts it')
      .runOutlineWidgets<
        ({_Shape shape, List<_Part> idle, List<_Part> busyOnIos, List<_Part> busyOnAndroid})
      >(
        examples: {
          'text': (
            shape: .child,
            idle: [.label],
            busyOnIos: [.spinner, .label],
            busyOnAndroid: [.spinner],
          ),
          'an icon and a label': (
            shape: .iconAndLabel,
            idle: [.icon, .label],
            busyOnIos: [.spinner, .label],
            busyOnAndroid: [.spinner, .label],
          ),
          'an icon': (
            shape: .iconOnly,
            idle: [.icon],
            busyOnIos: [.spinner],
            busyOnAndroid: [.spinner],
          ),
        },
        outline: (tester, row) async {
          await _pump(tester, _Button(.high, shape: row.shape));
          check(because: 'before', _shownParts(tester)).deepEquals(row.idle);

          await _pump(tester, _Button(.high, shape: row.shape, isBusy: true));

          check(because: 'while busy', _shownParts(tester)).deepEquals(switch (designLanguage) {
            .material => row.busyOnAndroid,
            .cupertino => row.busyOnIos,
          });
        },
      );

  // iOS has 1 colour for both.
  Bdd(busyButton)
      .scenario('draws the spinner in the colour of what it replaces on Android')
      .runOutlineWidgets<_Shape>(
        examples: {'text': .child, 'an icon and a label': .iconAndLabel},
        outline: (tester, shape) async {
          await _pump(tester, _Button(.high, shape: shape), materialTheme: _twoColourTheme);
          final contentColour = _drawn(tester).content;

          await _pump(
            tester,
            _Button(.high, shape: shape, isBusy: true),
            materialTheme: _twoColourTheme,
          );

          check(actionSpinnerColour(tester)?.toARGB32()).equals(contentColour.toARGB32());
        },
        variant: androidOnly,
      );

  // Red, so that it can't fall back on the theme's colours.
  Bdd(busyButton)
      .scenario('keeps its own colours while busy')
      .runOutlineWidgets<PlatformButtonEmphasis>(
        examples: _emphases,
        outline: (tester, emphasis) async {
          for (final shape in _Shape.values) {
            await _pump(tester, _Button(emphasis, shape: shape, actionKind: _destructive));
            final idle = _drawn(tester);

            await _pump(
              tester,
              _Button(emphasis, shape: shape, actionKind: _destructive, isBusy: true),
            );

            check(because: '${shape.name} is busy', actionSpinner.evaluate()).isNotEmpty;
            check(because: shape.name, _drawn(tester)).equals(idle);
          }
        },
      );

  Bdd(busyButton)
      .scenario('greys out like any other once it is off as well')
      .runWidgets((tester) async {
        await _pump(tester, const _Button(.high, isEnabled: false));
        final off = _drawn(tester);
        await _pump(tester, const _Button(.high, isBusy: true));

        await _pump(tester, const _Button(.high, isBusy: true, isEnabled: false));

        check(because: 'it is still busy', actionSpinner.evaluate()).isNotEmpty;
        check(_drawn(tester)).equals(off);
      });

  Bdd(busyButton)
      .scenario('ignores a press from its first busy frame on')
      .runOutlineWidgets<
        ({String gesture, Future<void> Function(WidgetTester tester, Finder finder) press})
      >(
        examples: {
          'a tap': (gesture: 'tap', press: (tester, finder) => tester.tap(finder)),
          'a long press': (
            gesture: 'long press',
            press: (tester, finder) => tester.longPress(finder),
          ),
        },
        outline: (tester, row) async {
          final gestures = <String>[];
          Future<void> pump({required bool isBusy}) => pumpInPlatformScaffold(
            tester,
            Center(
              child: PlatformButton(
                onPressed: () => gestures.add('tap'),
                onLongPress: () => gestures.add('long press'),
                emphasis: .high,
                isBusy: isBusy,
                child: const Text(_label),
              ),
            ),
          );
          await pump(isBusy: false);
          await row.press(tester, find.byType(PlatformButton));
          check(because: 'before', gestures).deepEquals([row.gesture]);

          await pump(isBusy: true);
          await row.press(tester, find.byType(PlatformButton));

          check(because: 'while busy', gestures).deepEquals([row.gesture]);
        },
      );

  // Both looks draw it on the outline of this one.
  Bdd(busyButton)
      .scenario("keeps showing the keyboard's focus while busy, and after")
      .runWidgets((tester) async {
        await _pump(tester, const _Button(.mediumNeutral));
        final idleOutline = _drawn(tester).outline;
        await pressKey(tester, .tab);
        final focusedOutline = _drawn(tester).outline;
        check(because: 'it shows at all', focusedOutline).not(.it()..equals(idleOutline));

        await _pump(tester, const _Button(.mediumNeutral, isBusy: true));
        check(because: 'it is busy', actionSpinner.evaluate()).isNotEmpty;
        check(because: 'while busy', _drawn(tester).outline).equals(focusedOutline);
        await _pump(tester, const _Button(.mediumNeutral));

        check(because: 'after', _drawn(tester).outline).equals(focusedOutline);
      });

  Bdd(busyButton)
      .scenario('stays the same button to screen readers while busy, only disabled')
      .runWidgets((tester) async {
        await _pump(tester, const _Button(.high));
        final idleSemanticsNode = buttonsNamed(_label).evaluate().single;

        await _pump(tester, const _Button(.high, isBusy: true));
        final busySemanticsNode = buttonsNamed(_label).evaluate().single;
        final busySemanticsData = busySemanticsNode.getSemanticsData();
        check(busySemanticsNode).identicalTo(idleSemanticsNode);
        check(busySemanticsData)
          ..has('enabled', (data) => data.flagsCollection.isEnabled).equals(.isFalse)
          ..has('tap', (data) => data.hasAction(.tap)).isFalse;
      });

  Bdd(busyButton)
      .scenario('keeps a tap from the row around it, unless it is off as well')
      .runOutlineWidgets<({bool isEnabled, Duration delay, int rowTapCount})>(
        examples: {
          'under the spinner': (isEnabled: true, delay: kShortWaitDelay, rowTapCount: 0),
          'as the spinner comes': (isEnabled: true, delay: .zero, rowTapCount: 0),
          'off as well': (isEnabled: false, delay: kShortWaitDelay, rowTapCount: 1),
        },
        outline: (tester, example) async {
          var rowTapCount = 0;
          await pumpInPlatformScaffold(
            tester,
            GestureDetector(
              behavior: .opaque,
              onTap: () => rowTapCount++,
              child: Center(child: _Button(.high, isBusy: true, isEnabled: example.isEnabled)),
            ),
          );

          await pumpThrough(tester, example.delay);
          final tapGesture = await tester.startGesture(
            tester.getCenter(find.byType(PlatformButton)),
          );
          await pumpThrough(tester, kShortWaitDelay);
          check(because: 'it is busy', actionSpinner.evaluate()).isNotEmpty;
          await tapGesture.up();

          check(rowTapCount).equals(example.rowTapCount);
        },
      );

  Bdd(busyButton)
      .scenario('runs nothing for a press still down as its work ends, then takes the next one')
      .runOutlineWidgets<Future<void> Function(TestGesture gesture)>(
        examples: {
          'one that lifts': (gesture) => gesture.up(),
          'one the system takes over': (gesture) => gesture.cancel(),
        },
        outline: (tester, end) async {
          var tapCount = 0;
          final buttonFinder = find.byType(PlatformButton);
          Future<void> pump({required bool isBusy}) async {
            await pumpInPlatformScaffold(
              tester,
              // The row around it mustn't open either.
              GestureDetector(
                onTap: () => tapCount++,
                child: Center(
                  child: PlatformButton(
                    onPressed: () => tapCount++,
                    emphasis: .high,
                    isBusy: isBusy,
                    child: const Text(_label),
                  ),
                ),
              ),
            );
            await pumpTransition(tester);
          }

          await pump(isBusy: true);
          check(because: 'it is busy', actionSpinner.evaluate()).isNotEmpty;
          final pressGesture = await tester.startGesture(tester.getCenter(buttonFinder));

          await pump(isBusy: false);
          await end(pressGesture);
          check(because: 'the press', tapCount).equals(0);
          await tester.pump();
          await tester.tap(buttonFinder);

          check(because: 'the next one', tapCount).equals(1);
        },
      );
}
