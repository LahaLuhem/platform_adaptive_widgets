import 'dart:async';

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoButton;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show ButtonStyleButton;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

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
      .scenario('stacks them full width on iOS, and sets them side by side at the end on Android')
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
            check(secondary.right).isLessThan(primary.left);
            check(_phone.width - primary.right).isLessThan(secondary.left);
          case .cupertino:
            check(primary.bottom).isLessThan(secondary.top);
            check(primary.left).equals(_phone.width - primary.right);
            check(secondary.width).equals(primary.width);
        }
      });

  Bdd(feature)
      .scenario("stacks them on Android when their labels don't fit side by side")
      .runWidgets((tester) async {
        const longContinue = 'Continue Anyway';
        const longLater = 'Not This Time';
        await _pumpPage(
          tester,
          const PlatformBottomActions(
            primaryAction: PlatformBottomAction(label: longContinue, onPressed: noop),
            secondaryAction: PlatformBottomAction(label: longLater, onPressed: noop),
            child: SizedBox(),
          ),
        );

        final primary = _button(tester, longContinue);
        final secondary = _button(tester, longLater);

        check(primary.bottom).isLessOrEqual(secondary.top);
        check(primary.right).equals(secondary.right);
      }, variant: androidOnly);

  // iOS lists the primary first, so it never moves there.
  Bdd(feature)
      .scenario('stays busy on Android when the other button goes away')
      .runWidgets((tester) async {
        final primaryAction = PlatformBottomAction.debounced(
          label: _continue,
          onPressed: SlowWork().run,
        );
        Future<void> pump({PlatformBottomAction? secondaryAction}) => _pumpPage(
          tester,
          PlatformBottomActions(
            primaryAction: primaryAction,
            secondaryAction: secondaryAction,
            child: const SizedBox(),
          ),
        );
        await pump(secondaryAction: _secondary);
        await tapUntilBusy(tester, _buttonOf(_continue));

        await pump();

        check(actionSpinner.evaluate()).isNotEmpty;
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

  Bdd(feature).scenario('holds an action until its input is in').runWidgets((tester) async {
    final input = AwaitedInput();
    await _pumpPage(
      tester,
      PlatformBottomActions(
        primaryAction: PlatformBottomAction(
          label: _continue,
          requiredInput: input.requiredInput,
          onPressed: input.press,
        ),
        child: const SizedBox(),
      ),
    );

    await tester.tap(_buttonOf(_continue), warnIfMissed: false);
    input.isIn = true;
    await tester.pump();
    await tester.tap(_buttonOf(_continue));

    check(input.taps).deepEquals([if (designLanguage == .material) incomplete, pressed]);
  });

  // Only iOS turns a button off for its input.
  Bdd(feature)
      .scenario('keeps its fill on iOS when its slow work clears its own input')
      .runWidgets((tester) async {
        final work = SlowWork();
        final input = AwaitedInput(isIn: true);
        await _pumpPage(
          tester,
          PlatformBottomActions(
            primaryAction: .debounced(
              label: _continue,
              requiredInput: input.requiredInput,
              onPressed: () {
                input.isIn = false;

                return work.run();
              },
            ),
            child: const SizedBox(),
          ),
        );
        final idleFill = await _fill(tester, _continue);

        await tapUntilBusy(tester, _buttonOf(_continue));
        // Past the tap's own fade.
        await pumpTransition(tester);

        check(because: 'its work runs', actionSpinner.evaluate()).isNotEmpty;
        check(await _fill(tester, _continue)).equals(idleFill);
      }, variant: iosOnly);

  // The rest of a busy one is PlatformButton's.
  Bdd(feature)
      .scenario('puts the spinner beside its label on iOS while slow work runs')
      .runWidgets((tester) async {
        await _pumpPage(
          tester,
          PlatformBottomActions(
            primaryAction: .debounced(label: _continue, onPressed: SlowWork().run),
            child: const SizedBox(),
          ),
        );

        await tapUntilBusy(tester, _buttonOf(_continue));

        check(tester.getRect(actionSpinner).right)
            .isLessThan(tester.getRect(find.text(_continue)).left);
      }, variant: iosOnly);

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
