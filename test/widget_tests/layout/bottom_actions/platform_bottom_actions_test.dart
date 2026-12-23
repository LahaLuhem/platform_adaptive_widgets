import 'dart:async';

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator, CupertinoButton;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ButtonStyleButton, ProgressIndicator;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';
import 'package:platform_adaptive_widgets/src/layout/internal/debounced_action.dart'
    show kActionBusyDelay;

import '../../../support/support.dart';

const _continue = 'Continue';
const _later = 'Not Now';
const _phone = Size(390, 844);
const _bottomBarHeight = 34.0;
const _keyboardHeight = 336.0;
const _rowHeight = 48.0;

const _primary = PlatformBottomAction(label: _continue, onPressed: noop);
const _secondary = PlatformBottomAction(label: _later, onPressed: noop);

String _row(int index) => 'Row $index';

/// A phone with a home indicator or gesture bar, and a context to open sheets from.
Future<BuildContext> _pumpPhone(WidgetTester tester, {Widget home = const SizedBox()}) async {
  final view = tester.view;
  view
    ..physicalSize = _phone * view.devicePixelRatio
    ..viewPadding = FakeViewPadding(bottom: _bottomBarHeight * view.devicePixelRatio)
    ..padding = FakeViewPadding(bottom: _bottomBarHeight * view.devicePixelRatio);
  addTearDown(view.reset);
  await pumpPlatformWidget(tester, home);

  return tester.element(find.byWidget(home));
}

Future<void> _pumpPage(WidgetTester tester, PlatformBottomActions body) =>
    _pumpPhone(tester, home: PlatformScaffold(body: body));

Future<void> _openSheet(WidgetTester tester, Widget body) async {
  unawaited(openPlatformSheet<void>(context: await _pumpPhone(tester), builder: (_) => body));
  await pumpTransition(tester);
}

Rect _button(WidgetTester tester, String label) => tester.getRect(_buttonOf(label));

Finder _buttonOf(String label) => find.ancestor(
  of: find.text(label),
  matching: switch (designLanguage) {
    .material => find.bySubtype<ButtonStyleButton>(),
    .cupertino => find.byType(CupertinoButton),
  },
);

/// The button's fill, just inside its start edge.
Future<int> _fill(WidgetTester tester, String label) async => rgbaAt(
  await pixelsOf(tester, find.byType(PlatformApp)),
  (_button(tester, label).centerLeft + const Offset(8, 0)) * tester.view.devicePixelRatio,
);

Finder get _spinner => switch (designLanguage) {
  .material => find.bySubtype<ProgressIndicator>(),
  .cupertino => find.byType(CupertinoActivityIndicator),
};

Color? _spinnerColour(WidgetTester tester) => switch (designLanguage) {
  .material => tester.widget<ProgressIndicator>(_spinner).color,
  .cupertino => tester.widget<CupertinoActivityIndicator>(_spinner).color,
};

/// A Continue that waits on input, with what each tap on it ran.
Future<({ValueNotifier<bool> isInNotifier, List<String> taps})> _pumpHeld(
  WidgetTester tester,
) async {
  final taps = <String>[];
  final isInNotifier = ValueNotifier(false);
  addTearDown(isInNotifier.dispose);
  await _pumpPage(
    tester,
    PlatformBottomActions(
      primaryAction: PlatformBottomAction(
        label: _continue,
        onPressed: () => taps.add('pressed'),
        requiredInput: PlatformRequiredInput(
          listenable: isInNotifier,
          isComplete: () => isInNotifier.value,
          onIncomplete: () => taps.add('incomplete'),
        ),
      ),
      child: const SizedBox(),
    ),
  );

  return (isInNotifier: isInNotifier, taps: taps);
}

Future<void> _tap(WidgetTester tester) async {
  await tester.tap(find.text(_continue), warnIfMissed: false);
  await tester.pump();
}

Future<void> _pumpDebounced(WidgetTester tester, {VoidCallback onRun = noop}) => _pumpPage(
  tester,
  PlatformBottomActions(
    primaryAction: .debounced(
      label: _continue,
      // Never ends.
      onPressed: () {
        onRun();

        return Completer<void>().future;
      },
    ),
    child: const SizedBox(),
  ),
);

void main() {
  final feature = BddFeature('PlatformBottomActions');

  Bdd(feature)
      .scenario("stays right above the bottom bar in a sheet, whatever the content's height")
      .runOutlineWidgets<int>(
        examples: {'short': 3, 'long': 40},
        outline: (tester, rows) async {
          await _openSheet(
            tester,
            PlatformBottomActions(
              primaryAction: _primary,
              child: ListView(
                shrinkWrap: true,
                children: [
                  for (var row = 0; row < rows; row++)
                    SizedBox(height: _rowHeight, child: Text(_row(row))),
                ],
              ),
            ),
          );

          check(_button(tester, _continue).bottom).equals(_phone.height - _bottomBarHeight);
        },
      );

  // iOS lays out a page as it does a sheet.
  Bdd(feature)
      .scenario('stays right above the bottom bar of an Android page')
      .runWidgets((tester) async {
        await _pumpPage(
          tester,
          const PlatformBottomActions(
            primaryAction: _primary,
            child: SizedBox(height: _rowHeight),
          ),
        );

        check(_button(tester, _continue).bottom).equals(_phone.height - _bottomBarHeight);
      }, variant: androidOnly);

  Bdd(feature)
      .scenario('keeps a sheet that hugs its content hugging it')
      .runWidgets((tester) async {
        Future<double> topOver(double contentHeight) async {
          await tester.pumpWidget(const SizedBox());
          unawaited(
            openPlatformRawModalBottomSheet<void>(
              context: await _pumpPhone(tester),
              builder: (_) => PlatformBottomActions(
                primaryAction: _primary,
                child: SizedBox(height: contentHeight),
              ),
            ),
          );
          await pumpTransition(tester);

          return tester.getRect(find.byType(PlatformBottomActions)).top;
        }

        final shortTop = await topOver(100);
        final tallTop = await topOver(200);

        check(shortTop - tallTop).equals(100);
      });

  Bdd(feature)
      .scenario("rises with the keyboard, without the bottom bar's gap")
      .runWidgets((tester) async {
        await _openSheet(
          tester,
          const PlatformBottomActions(
            primaryAction: _primary,
            child: SizedBox(height: _rowHeight),
          ),
        );

        tester.view
          ..padding = FakeViewPadding.zero
          ..viewInsets = FakeViewPadding(bottom: _keyboardHeight * tester.view.devicePixelRatio);
        await pumpTransition(tester);

        final gap = _phone.height - _keyboardHeight - _button(tester, _continue).bottom;
        check(gap).isGreaterOrEqual(0);
        check(gap).isLessThan(_bottomBarHeight);
      });

  // Neither look decides it.
  Bdd(feature)
      .scenario("ends the content where the buttons start, without the bottom bar's gap")
      .runWidgets((tester) async {
        final scrollController = ScrollController();
        addTearDown(scrollController.dispose);
        await _pumpPage(
          tester,
          PlatformBottomActions(
            primaryAction: _primary,
            child: ListView(
              controller: scrollController,
              children: [
                for (var row = 0; row < 40; row++) SizedBox(key: ValueKey(row), height: _rowHeight),
              ],
            ),
          ),
        );

        scrollController.jumpTo(scrollController.position.maxScrollExtent);
        await tester.pump();

        check(tester.getRect(find.byKey(const ValueKey(39))).bottom)
            .equals(tester.getRect(find.byType(ListView)).bottom);
      }, variant: androidOnly);

  Bdd(feature)
      .scenario('stacks them full width on iOS, and sets them side by side at the start on Android')
      .runWidgets((tester) async {
        await _pumpPage(
          tester,
          const PlatformBottomActions(
            primaryAction: _primary,
            secondaryAction: _secondary,
            child: SizedBox(),
          ),
        );
        final primary = _button(tester, _continue);
        final secondary = _button(tester, _later);

        switch (designLanguage) {
          case .material:
            check(primary.right).isLessThan(secondary.left);
            check(secondary.right).isLessThan(_phone.width - primary.left);
          case .cupertino:
            check(primary.bottom).isLessThan(secondary.top);
            check(primary.left).equals(_phone.width - primary.right);
            check(secondary.width).equals(primary.width);
        }
      });

  Bdd(feature)
      .scenario("stacks them on Android when their labels don't fit side by side")
      .runWidgets((tester) async {
        const longContinue = 'Continue Without an Account';
        const longLater = 'Remind Me in a Few Days';
        await _pumpPage(
          tester,
          const PlatformBottomActions(
            primaryAction: PlatformBottomAction(label: longContinue, onPressed: noop),
            secondaryAction: PlatformBottomAction(label: longLater, onPressed: noop),
            child: SizedBox(),
          ),
        );

        check(_button(tester, longContinue).bottom).isLessOrEqual(_button(tester, longLater).top);
      }, variant: androidOnly);

  Bdd(feature).scenario('fills only the primary with the accent').runWidgets((tester) async {
    await _pumpPage(
      tester,
      const PlatformBottomActions(
        primaryAction: _primary,
        secondaryAction: _secondary,
        child: SizedBox(),
      ),
    );
    final accent = PlatformTheme.of(tester.element(_buttonOf(_continue))).primaryColor;
    final accentRgba = (accent.toARGB32() << 8 | 0xFF) & 0xFFFFFFFF;

    check(await _fill(tester, _continue)).equals(accentRgba);
    check(await _fill(tester, _later)).not(.it()..equals(accentRgba));
  });

  // Android's stays on and asks for the input instead.
  Bdd(feature)
      .scenario('holds an action on Android by answering with onIncomplete')
      .runWidgets((tester) async {
        final held = await _pumpHeld(tester);

        await _tap(tester);
        held.isInNotifier.value = true;
        await _tap(tester);

        check(held.taps).deepEquals(['incomplete', 'pressed']);
      }, variant: androidOnly);

  Bdd(feature)
      .scenario('holds an action on iOS by turning it off, following its input')
      .runWidgets((tester) async {
        final held = await _pumpHeld(tester);

        await _tap(tester);
        check(because: 'before the input is in', held.taps).isEmpty;

        held.isInNotifier.value = true;
        await tester.pump();
        await _tap(tester);
        check(because: 'once it is in', held.taps).deepEquals(['pressed']);
      }, variant: iosOnly);

  Bdd(feature)
      .scenario("shows a spinner in the label's colour while slow work runs, once, without greying")
      .runWidgets((tester) async {
        var runs = 0;
        await _pumpDebounced(tester, onRun: () => runs++);
        final idleFill = await _fill(tester, _continue);
        final labelColour = labelStyle(tester, _continue).color!;

        await _tap(tester);
        await pumpThrough(tester, kActionBusyDelay);
        // Past the time Material's button takes to change colour.
        await pumpTransition(tester);
        await _tap(tester);

        check(_spinnerColour(tester)?.toARGB32()).equals(labelColour.toARGB32());
        check(await _fill(tester, _continue)).equals(idleFill);
        check(runs).equals(1);
      });

  Bdd(feature)
      .scenario('tells screen readers it is disabled while slow work runs, under its own name')
      .runWidgets((tester) async {
        final semantics = tester.ensureSemantics();
        await _pumpDebounced(tester);

        await _tap(tester);
        await pumpThrough(tester, kActionBusyDelay);

        final busy = buttonsNamed(_continue).evaluate().single.getSemanticsData();
        check(busy)
          ..has('enabled', (data) => data.flagsCollection.isEnabled).equals(.isFalse)
          ..has('tap', (data) => data.hasAction(.tap)).isFalse;
        semantics.dispose();
      });

  // The same layout for both looks.
  Bdd(feature)
      .scenario("refuses to sit in a scroll view, where it can't pin")
      .runWidgets((tester) async {
        await pumpInPlatformScaffold(
          tester,
          ListView(
            children: const [
              PlatformBottomActions(
                primaryAction: _primary,
                child: SizedBox(height: _rowHeight),
              ),
            ],
          ),
        );

        check(tester.takeException()).isA<AssertionError>();
      }, variant: androidOnly);
}
