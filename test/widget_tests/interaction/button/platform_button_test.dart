// Named after what it tests, not after its helper enum.
// ignore_for_file: prefer-match-file-name

import 'dart:math' as math;

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoButton, CupertinoColors, CupertinoThemeData;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ColorScheme, Icons, Material, ThemeData;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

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

typedef _Drawn = ({Color? fill, Color? outline, Color content});

class const _Button(
  final PlatformButtonEmphasis emphasis, {
  final _Shape shape = .child,
  final PlatformActionKind actionKind = .normal,
  final bool isEnabled = true,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => switch (shape) {
    .child => PlatformButton(
      onPressed: noop,
      emphasis: emphasis,
      actionKind: actionKind,
      isEnabled: isEnabled,
      child: const Text(_label),
    ),
    .iconAndLabel => PlatformButton.icon(
      onPressed: noop,
      emphasis: emphasis,
      actionKind: actionKind,
      isEnabled: isEnabled,
      icon: const Icon(_icon),
      label: const Text(_label),
    ),
    .iconOnly => PlatformButton.iconOnly(
      onPressed: noop,
      emphasis: emphasis,
      actionKind: actionKind,
      isEnabled: isEnabled,
      icon: const Icon(_icon),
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
  await tester.pumpWidget(
    PlatformApp(
      materialAppData: MaterialAppData(theme: materialTheme),
      cupertinoAppData: CupertinoAppData(theme: cupertinoTheme),
      home: PlatformScaffold(body: Center(child: button)),
    ),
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
      tester
          .widget<RichText>(
            find.descendant(of: find.byType(PlatformButton), matching: find.byType(RichText)).first,
          )
          .text
          .style!
          .color!,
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

  Bdd(feature)
      .scenario('names an icon-only button for screen readers on both platforms')
      .runOutlineWidgets<PlatformButtonEmphasis>(
        examples: _emphases,
        outline: (tester, emphasis) async {
          final semantics = tester.ensureSemantics();
          await _pump(tester, _Button(emphasis, shape: .iconOnly));

          check(buttonsNamed(_label).evaluate()).isNotEmpty;
          semantics.dispose();
        },
      );

  // Material reads the 2 apart.
  Bdd(feature)
      .scenario("reads an app's own hint along with the button it's on")
      .runWidgets((tester) async {
        const hint = 'Saves the draft';
        final semantics = tester.ensureSemantics();
        await pumpInPlatformScaffold(tester, Semantics(hint: hint, child: const _Button(.high)));

        final buttonSemanticsData = buttonsNamed(_label).evaluate().single.getSemanticsData();
        semantics.dispose();

        check(
          because:
              'If upstream says "enabled" itself now (https://github.com/flutter/flutter/issues/195514), '
              'drop DisabledSemantics around the button.',
          buttonSemanticsData.hint,
        ).equals(hint);
      }, variant: iosOnly);
}
