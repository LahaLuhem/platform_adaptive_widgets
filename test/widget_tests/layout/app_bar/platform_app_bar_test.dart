import 'dart:async';

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoButton,
        CupertinoNavigationBar,
        CupertinoNavigationBarBackButton,
        CupertinoSheetRoute;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show BackButton, CloseButton, IconButton, Icons, TextButton, showModalBottomSheet;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';
import 'package:platform_adaptive_widgets/src/painting/internal/short_wait_spinner.dart'
    show kShortWaitDelay;

import '../../../support/support.dart';

const _share = 'Share';
const _edit = 'Edit';
const _save = 'Save';
const _scan = 'Scan';
const _publish = 'Publish';
const _custom = 'Custom';
const _first = 'First';

const _sheetBody = Key('sheet body');
const _sheetPage = PlatformScaffold(
  appBarData: PlatformAppBar(),
  body: SizedBox(key: _sheetBody),
);

const _shareAction = PlatformBarAction(label: _share, icon: Icon(Icons.share), onPressed: noop);
const _editAction = PlatformBarAction(label: _edit, onPressed: noop);
const _saveAction = PlatformBarAction(label: _save, onPressed: noop);

// What each platform's own bar uses. The Cupertino one is how cupertino_ui builds its Cancel.
class const _OwnBarButton(final PlatformBarAction action) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final content = action.icon ?? Text(action.label);

    return switch (designLanguage) {
      .material =>
        action.icon == null
            ? TextButton(onPressed: noop, child: content)
            : IconButton(onPressed: noop, icon: content),
      .cupertino => CupertinoButton(padding: EdgeInsets.zero, onPressed: noop, child: content),
    };
  }
}

Future<void> _pump(WidgetTester tester, PlatformAppBar bar) =>
    pumpPlatformWidget(tester, PlatformScaffold(appBarData: bar, body: const SizedBox()));

// Each platform's own sheet, so these tests don't lean on openPlatformSheet.
Future<void> _openInSheet(WidgetTester tester, Widget page) async {
  // German, so a hard-coded English Cancel can't pass.
  final context = await pumpForContext(tester, locale: const Locale('de'));
  unawaited(switch (designLanguage) {
    .material => showModalBottomSheet<void>(context: context, builder: (_) => page),
    .cupertino => Navigator.of(
      context,
    ).push(CupertinoSheetRoute<void>(scrollableBuilder: (_, _) => page)),
  });
  await pumpTransition(tester);
}

Finder _sheetWayOut(WidgetTester tester) => switch (designLanguage) {
  .material => find.byType(CloseButton),
  .cupertino => find.text(cancelLabel(tester.element(find.byKey(_sheetBody)))),
};

Finder _buttonOf(Finder content) => find
    .ancestor(
      of: content,
      matching: find.byWidgetPredicate(
        (widget) => widget is IconButton || widget is TextButton || widget is CupertinoButton,
      ),
    )
    .first;

({Rect content, Rect button}) _placed(WidgetTester tester, Finder content) =>
    (content: tester.getRect(content), button: tester.getRect(_buttonOf(content)));

typedef _Kind = ({String label, Widget? icon, Finder content});

// Each look draws an icon action and a text one through different buttons.
final _Kind _iconKind = (
  label: _scan,
  icon: const Icon(Icons.qr_code_scanner),
  content: find.byIcon(Icons.qr_code_scanner),
);
final _Kind _textKind = (label: _publish, icon: null, content: find.text(_publish));
final _kinds = {'an icon': _iconKind, 'text': _textKind};

PlatformBarAction _debounced(
  SlowWork work,
  _Kind kind, {
  AnimatedSwitcherTransitionBuilder? transition,
}) => .debounced(
  label: kind.label,
  icon: kind.icon,
  onPressed: work.run,
  transitionBuilder: transition,
);

Color _colourOf(WidgetTester tester, Finder content) => paintedStyle(tester, content).color!;

void main() {
  final appBar = BddFeature('PlatformAppBar');

  Bdd(appBar)
      .scenario("draws each action as the platform's own bar button")
      .runOutlineWidgets<({PlatformBarAction action, Finder content})>(
        examples: {
          'an icon': (action: _shareAction, content: find.byIcon(Icons.share)),
          'text': (action: _editAction, content: find.text(_edit)),
        },
        outline: (tester, row) async {
          await _pump(
            tester,
            PlatformAppBar(
              title: const Text('Title'),
              materialAppBarData: MaterialAppBarData(actions: [_OwnBarButton(row.action)]),
              cupertinoNavigationBarData: CupertinoNavigationBarData(
                trailing: _OwnBarButton(row.action),
              ),
            ),
          );
          final own = _placed(tester, row.content);

          await _pump(tester, PlatformAppBar(title: const Text('Title'), actions: [row.action]));

          check(_placed(tester, row.content)).equals(own);
        },
      );

  Bdd(appBar).scenario('names an icon action for screen readers').runWidgets((tester) async {
    await _pump(tester, const PlatformAppBar(actions: [_shareAction]));

    check(buttonsNamed(_share).evaluate()).isNotEmpty;
  });

  Bdd(appBar)
      .scenario('puts the primary action last, at the trailing edge')
      .runWidgets((tester) async {
        await _pump(
          tester,
          const PlatformAppBar(actions: [_shareAction, _editAction], primaryAction: _saveAction),
        );

        check(tester.getRect(find.text(_save)).left)
            .isGreaterThan(tester.getRect(find.text(_edit)).right);
      });

  Bdd(appBar).scenario("sets the primary action's text semibold on iOS").runWidgets((tester) async {
    await _pump(tester, const PlatformAppBar(actions: [_editAction], primaryAction: _saveAction));

    check(weightOf(labelStyle(tester, _save))).isGreaterThan(weightOf(labelStyle(tester, _edit)));
  }, variant: iosOnly);

  Bdd(appBar).scenario('draws the primary action like any other on Android').runWidgets((
    tester,
  ) async {
    await _pump(tester, const PlatformAppBar(actions: [_editAction], primaryAction: _saveAction));

    check(labelStyle(tester, _save)).equals(labelStyle(tester, _edit));
  }, variant: androidOnly);

  // Only `.debounced` waits, since a push's or a share sheet's future runs until it closes.
  Bdd(appBar)
      .scenario('takes every tap on a plain action, even while its work runs')
      .runWidgets((tester) async {
        final work = SlowWork();
        await _pump(
          tester,
          PlatformAppBar(
            primaryAction: PlatformBarAction(label: _save, onPressed: work.run),
          ),
        );
        final saveButton = _buttonOf(find.text(_save));

        await tester.tap(saveButton);
        await pumpThrough(tester, kShortWaitDelay);
        await tester.tap(saveButton);

        check(work.starts).equals(2);
      });

  Bdd(appBar)
      .scenario('holds an action until its input is in')
      .runOutlineWidgets<PlatformBarAction Function(AwaitedInput input)>(
        examples: {
          'a plain one': (input) => PlatformBarAction(
            label: _save,
            requiredInput: input.requiredInput,
            onPressed: input.press,
          ),
          'a debounced one': (input) => .debounced(
            label: _save,
            requiredInput: input.requiredInput,
            onPressed: () async => input.press(),
          ),
        },
        outline: (tester, actionHeldBy) async {
          final input = AwaitedInput();
          await _pump(tester, PlatformAppBar(primaryAction: actionHeldBy(input)));

          await tester.tap(find.text(_save), warnIfMissed: false);
          input.isIn = true;
          await tester.pump();
          await tester.tap(find.text(_save));

          check(input.taps).deepEquals([if (designLanguage == .material) incomplete, pressed]);
        },
      );

  Bdd(appBar)
      .scenario("lets one platform's own widgets replace its side's actions")
      .runOutlineWidgets<DesignLanguage>(
        examples: {'Material': .material, 'Cupertino': .cupertino},
        outline: (tester, overridden) async {
          const custom = Text(_custom);
          await _pump(
            tester,
            PlatformAppBar(
              actions: [_shareAction],
              primaryAction: _saveAction,
              materialAppBarData: overridden == .material
                  ? const MaterialAppBarData(actions: [custom])
                  : const MaterialAppBarData(),
              cupertinoNavigationBarData: overridden == .cupertino
                  ? const CupertinoNavigationBarData(trailing: custom)
                  : const CupertinoNavigationBarData(),
            ),
          );
          final shown = {
            if (find.text(_custom).evaluate().isNotEmpty) _custom,
            if (find.byIcon(Icons.share).evaluate().isNotEmpty) _share,
            if (find.text(_save).evaluate().isNotEmpty) _save,
          };

          check(
            because: designLanguage.name,
            shown,
          ).deepEquals(designLanguage == overridden ? {_custom} : {_share, _save});
        },
      );

  // The own side's leading shows where it swaps a sheet's way out, below.
  Bdd(appBar)
      .scenario('leaves out a leading widget given for the other platform')
      .runWidgets((tester) async {
        const custom = Text(_custom);
        await _pump(
          tester,
          PlatformAppBar(
            materialAppBarData: designLanguage == .cupertino
                ? const MaterialAppBarData(leading: custom)
                : const MaterialAppBarData(),
            cupertinoNavigationBarData: designLanguage == .material
                ? const CupertinoNavigationBarData(leading: custom)
                : const CupertinoNavigationBarData(),
          ),
        );

        check(find.text(_custom).evaluate()).isEmpty;
      });

  Bdd(appBar)
      .scenario("goes back through the platform's own back button")
      .runWidgets((tester) async {
        await pumpInPlatformScaffold(tester, const Text(_first));
        Navigator.of(tester.element(find.text(_first))).push(
          PageRouteBuilder<void>(
            pageBuilder: (_, _, _) =>
                const PlatformScaffold(appBarData: PlatformAppBar(), body: SizedBox()),
          ),
        );
        await pumpTransition(tester);

        await tester.tap(switch (designLanguage) {
          .material => find.byType(BackButton),
          .cupertino => find.byType(CupertinoNavigationBarBackButton),
        });
        await pumpTransition(tester);

        check(find.text(_first).evaluate()).isNotEmpty;
      });

  // Also shows _sheetWayOut finds it, since the next one only checks it's gone.
  Bdd(appBar)
      .scenario("closes a sheet through the platform's own way out")
      .runWidgets((tester) async {
        await _openInSheet(tester, _sheetPage);

        await tester.tap(_sheetWayOut(tester));
        await pumpTransition(tester);

        check(find.byKey(_sheetBody).evaluate()).isEmpty;
      });

  Bdd(appBar)
      .scenario("lets a sheet's bar swap or drop its way out")
      .runOutlineWidgets<PlatformAppBar>(
        examples: {
          'swapped for its own leading': const PlatformAppBar(
            materialAppBarData: MaterialAppBarData(leading: Text(_custom)),
            cupertinoNavigationBarData: CupertinoNavigationBarData(leading: Text(_custom)),
          ),
          'dropped': const PlatformAppBar(automaticallyImplyLeading: false),
        },
        outline: (tester, bar) async {
          await _openInSheet(
            tester,
            PlatformScaffold(
              appBarData: bar,
              body: const SizedBox(key: _sheetBody),
            ),
          );
          check(find.byKey(_sheetBody).evaluate()).isNotEmpty;

          check(_sheetWayOut(tester).evaluate()).isEmpty;
        },
      );

  final debouncedAction = BddFeature('PlatformBarAction.debounced');

  Bdd(debouncedAction)
      .scenario('swaps through the transition it is given')
      .runWidgets((tester) async {
        await _pump(
          tester,
          PlatformAppBar(
            primaryAction: _debounced(
              SlowWork(),
              _textKind,
              transition: (child, _) => ClipOval(child: child),
            ),
          ),
        );

        check(find.widgetWithText(ClipOval, _publish).evaluate()).isNotEmpty;
      });

  Bdd(debouncedAction)
      .scenario("draws the spinner in the action's own colour, not a disabled grey")
      .runOutlineWidgets<_Kind>(
        examples: _kinds,
        outline: (tester, kind) async {
          await _pump(tester, PlatformAppBar(actions: [_debounced(SlowWork(), kind)]));
          final contentColour = _colourOf(tester, kind.content);

          await tapUntilBusy(tester, _buttonOf(kind.content));
          await pumpTransition(tester);

          check(actionSpinnerColour(tester)?.toARGB32()).equals(contentColour.toARGB32());
        },
      );

  // Only iOS turns an action off for its input.
  Bdd(debouncedAction)
      .scenario('keeps its colour on iOS when its work clears its own input')
      .runWidgets((tester) async {
        final work = SlowWork();
        final input = AwaitedInput(isIn: true);
        await _pump(
          tester,
          PlatformAppBar(
            primaryAction: .debounced(
              label: _publish,
              requiredInput: input.requiredInput,
              onPressed: () {
                input.isIn = false;

                return work.run();
              },
            ),
          ),
        );
        final idleColour = _colourOf(tester, _textKind.content);

        await tester.tap(_buttonOf(_textKind.content));
        await tester.pump();

        check(because: 'its work runs', work.starts).equals(1);
        check(_colourOf(tester, _textKind.content).toARGB32()).equals(idleColour.toARGB32());
      }, variant: iosOnly);

  // Material turns it off in its own colours.
  Bdd(debouncedAction)
      .scenario('keeps its colour on iOS under a finger that is still down as its work ends')
      .runWidgets((tester) async {
        final work = SlowWork();
        final publishButton = _buttonOf(_textKind.content);
        await _pump(tester, PlatformAppBar(primaryAction: _debounced(work, _textKind)));
        final idleColour = _colourOf(tester, _textKind.content);
        await tester.tap(publishButton);
        await tester.pump();

        final pressGesture = await tester.startGesture(tester.getCenter(publishButton));
        await pumpThrough(tester, kShortWaitDelay);
        check(because: 'its work runs', actionSpinner.evaluate()).isNotEmpty;
        work.end();
        await tester.pump();

        check(_colourOf(tester, _textKind.content).toARGB32()).equals(idleColour.toARGB32());
        await pressGesture.up();
      }, variant: iosOnly);

  // Through a fade of the app's own, which takes the label from screen readers.
  Bdd(debouncedAction)
      .scenario('stays the same button to screen readers while its work runs, only disabled')
      .runWidgets((tester) async {
        await _pump(
          tester,
          PlatformAppBar(
            primaryAction: _debounced(
              SlowWork(),
              _textKind,
              transition: (child, animation) => FadeTransition(opacity: animation, child: child),
            ),
          ),
        );
        final idleSemanticsNode = buttonsNamed(_publish).evaluate().single;

        await tapUntilBusy(tester, _buttonOf(_textKind.content));
        await pumpTransition(tester);
        final busySemanticsNode = buttonsNamed(_publish).evaluate().single;
        final busySemanticsData = busySemanticsNode.getSemanticsData();
        check(busySemanticsNode).identicalTo(idleSemanticsNode);
        check(busySemanticsData)
          ..has('enabled', (data) => data.flagsCollection.isEnabled).equals(.isFalse)
          ..has('tap', (data) => data.hasAction(.tap)).isFalse;
      });

  Bdd(debouncedAction)
      .scenario("keeps showing the keyboard's focus while its work runs")
      .runWidgets((tester) async {
        final publishButton = _buttonOf(_textKind.content);
        await _pump(tester, PlatformAppBar(primaryAction: _debounced(SlowWork(), _textKind)));
        final idleColour = await focusColourOf(tester, publishButton);
        await pressKey(tester, .tab);
        await pumpTransition(tester);
        final focusedColour = await focusColourOf(tester, publishButton);
        check(because: 'it shows at all', focusedColour).not(.it()..equals(idleColour));

        await pressKey(tester, .enter);
        await pumpTransition(tester);

        check(because: 'its work runs', actionSpinner.evaluate()).isNotEmpty;
        check(await focusColourOf(tester, publishButton)).equals(focusedColour);
      });

  // Only Material has a ripple.
  Bdd(debouncedAction)
      .scenario('shows nothing for a 2nd Enter while its work runs')
      .runWidgets((tester) async {
        final publishButton = _buttonOf(_textKind.content);
        await _pump(tester, PlatformAppBar(primaryAction: _debounced(SlowWork(), _textKind)));
        await pressKey(tester, .tab);
        await pressKey(tester, .enter);
        await pumpTransition(tester);
        check(because: 'its work runs', actionSpinner.evaluate()).isNotEmpty;
        final busyColour = await focusColourOf(tester, publishButton);

        await pressKey(tester, .enter);
        // By then a ripple has spread to the edge.
        await pumpThrough(tester, const Duration(milliseconds: 240));

        check(await focusColourOf(tester, publishButton)).equals(busyColour);
      }, variant: androidOnly);

  // Neither look decides it.
  Bdd(debouncedAction)
      .scenario('lets its screen close while its work runs')
      .runWidgets((tester) async {
        final work = SlowWork();
        final errors = <Object>[];
        await _pump(tester, PlatformAppBar(primaryAction: _debounced(work, _textKind)));
        await runZonedGuarded(
          () => tester.tap(_buttonOf(_textKind.content)),
          (error, _) => errors.add(error),
        );
        await tester.pump();

        await tester.pumpWidget(const SizedBox());
        await pumpThrough(tester, kShortWaitDelay);
        work.end();
        await tester.idle();

        check(because: 'the work ran', work.starts).equals(1);
        check(errors).isEmpty;
      }, variant: androidOnly);

  Bdd(debouncedAction)
      .scenario('keeps the busy look on its own action when one lands before it')
      .runOutlineWidgets<bool>(
        examples: {'in the actions': false, 'as the primary action': true},
        outline: (tester, isPrimary) async {
          final scanAction = _debounced(SlowWork(), _iconKind);
          Future<void> pumpScanAfter(List<PlatformBarAction> actionsBefore) => _pump(
            tester,
            PlatformAppBar(
              actions: [...actionsBefore, if (!isPrimary) scanAction],
              primaryAction: !isPrimary ? null : scanAction,
            ),
          );
          await pumpScanAfter(const []);
          await tapUntilBusy(tester, _buttonOf(_iconKind.content));

          await pumpScanAfter(const [_shareAction]);

          check(
            find.descendant(of: _buttonOf(_iconKind.content), matching: actionSpinner).evaluate(),
          ).length.equals(1);
        },
      );

  Bdd(debouncedAction)
      .scenario('takes its spinner with it when the bar swaps its actions')
      .runWidgets((tester) async {
        await _pump(tester, PlatformAppBar(actions: [_debounced(SlowWork(), _iconKind)]));
        await tapUntilBusy(tester, _buttonOf(_iconKind.content));
        check(because: 'the work shows', actionSpinner.evaluate()).isNotEmpty;

        await _pump(tester, PlatformAppBar(actions: [_debounced(SlowWork(), _textKind)]));

        check(because: 'the other never ran', actionSpinner.evaluate()).isEmpty;
      });

  Bdd(debouncedAction)
      .scenario('stays busy as the primary action when its label changes while its work runs')
      .runWidgets((tester) async {
        const busyLabel = 'Saving…';
        final work = SlowWork();
        Future<void> pumpActionLabelled(String label) => _pump(
          tester,
          PlatformAppBar(
            primaryAction: .debounced(label: label, onPressed: work.run),
          ),
        );
        await pumpActionLabelled(_save);
        await tapUntilBusy(tester, _buttonOf(find.text(_save)));

        await pumpActionLabelled(busyLabel);
        check(because: 'the work still shows', actionSpinner.evaluate()).isNotEmpty;
        await tester.tap(_buttonOf(find.text(busyLabel)), warnIfMissed: false);

        check(because: 'a 2nd tap runs nothing', work.starts).equals(1);
      });

  Bdd(appBar).scenario('grows for a large title, and only then').runWidgets((tester) async {
    Future<double> barHeight({required bool isLarge}) async {
      await _pump(
        tester,
        PlatformAppBar(
          title: const Text('Title'),
          cupertinoNavigationBarData: CupertinoNavigationBarData(large: isLarge),
        ),
      );

      return tester.getSize(find.byType(CupertinoNavigationBar)).height;
    }

    final smallHeight = await barHeight(isLarge: false);
    check(await barHeight(isLarge: true)).isGreaterThan(smallHeight);
  }, variant: iosOnly);

  final untilUpstream = BddFeature('PlatformAppBar, until upstream');

  Bdd(untilUpstream)
      .scenario('cupertino_ui refuses a heroTag on a bar that animates between routes')
      .runOutlineWidgets(
        examples: {'a small bar': false, 'a large one': true},
        outline: (tester, isLarge) async {
          await _pump(
            tester,
            PlatformAppBar(
              cupertinoNavigationBarData: CupertinoNavigationBarData(
                large: isLarge,
                heroTag: 'own',
              ),
            ),
          );

          check(
            because:
                'Upstream takes it now (https://github.com/flutter/flutter/issues/199456). Drop the '
                'known gap from its doc, and check 2 tagged bars on 1 page instead.',
            tester.takeException(),
          ).isA<AssertionError>();
        },
        variant: iosOnly,
      );
}
