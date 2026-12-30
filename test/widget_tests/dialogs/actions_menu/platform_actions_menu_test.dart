import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Icons, ThemeData;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

const _more = 'More';
const _under = 'Under';
const _share = 'Share';
const _print = 'Print';
const _delete = 'Delete List';
const _confirmMessage = 'Its reminders go too.';
const _shareIcon = Icons.share;
const _printIcon = Icons.print;
const _deleteIcon = Icons.delete;

// The menu's button on top, and another button well clear of the open menu.
class const _Page({
  required final Set<PlatformMenuAction> actions,
  final VoidCallback? onUnderPressed,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final onUnderPressed = this.onUnderPressed;

    // Not a Column, so a refused menu's error box has room to lay out.
    return Stack(
      children: [
        Align(
          alignment: .topCenter,
          child: PlatformActionsMenu(
            builder: (_, onPressed) =>
                PlatformButton(onPressed: onPressed, emphasis: .medium, child: const Text(_more)),
            actions: actions,
          ),
        ),
        if (onUnderPressed != null)
          Align(
            alignment: .bottomCenter,
            child: PlatformButton(
              onPressed: onUnderPressed,
              emphasis: .medium,
              child: const Text(_under),
            ),
          ),
      ],
    );
  }
}

// Each notes its label when it runs.
Set<PlatformMenuAction> _actions(List<String> pressedLabels, {bool withIcons = false}) => {
  PlatformMenuAction.normal(
    label: _share,
    icon: withIcons ? const Icon(_shareIcon) : null,
    onPressed: () => pressedLabels.add(_share),
  ),
  PlatformMenuAction.normal(
    label: _print,
    icon: withIcons ? const Icon(_printIcon) : null,
    onPressed: () => pressedLabels.add(_print),
  ),
  PlatformMenuAction.delete(
    label: _delete,
    confirmMessage: _confirmMessage,
    icon: withIcons ? const Icon(_deleteIcon) : null,
    onPressed: () => pressedLabels.add(_delete),
  ),
};

Future<void> _pump(WidgetTester tester, _Page page, {ThemeData? materialTheme}) =>
    pumpInPlatformScaffold(tester, page, materialTheme: materialTheme);

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await pumpTransition(tester);
}

// The actions only exist while the menu is open.
bool _isOpen() => find.text(_share).evaluate().isNotEmpty;

void main() {
  final feature = BddFeature('PlatformActionsMenu');

  Bdd(feature)
      .scenario('opens from its button and closes on a second press')
      .runWidgets((tester) async {
        await _pump(tester, _Page(actions: _actions([])));

        await _tap(tester, _more);
        check(_isOpen()).isTrue;

        await _tap(tester, _more);
        check(_isOpen()).isFalse;
      });

  // As M3 asks.
  Bdd(feature)
      .scenario("starts the keyboard's focus on its first action")
      .runWidgets((tester) async {
        final pressedLabels = <String>[];
        await _pump(tester, _Page(actions: _actions(pressedLabels)));
        await _tap(tester, _more);

        await pressKey(tester, .enter);

        check(pressedLabels).deepEquals([_share]);
      }, variant: androidOnly);

  Bdd(feature).scenario('runs a picked action').runWidgets((tester) async {
    final pressedLabels = <String>[];
    await _pump(tester, _Page(actions: _actions(pressedLabels)));
    await _tap(tester, _more);

    await _tap(tester, _share);

    check(pressedLabels).deepEquals([_share]);
  });

  Bdd(feature).scenario('only closes when tapped outside').runWidgets((tester) async {
    var underPressCount = 0;
    await _pump(tester, _Page(actions: _actions([]), onUnderPressed: () => underPressCount++));
    await _tap(tester, _more);

    await _tap(tester, _under);

    check(_isOpen()).isFalse;
    check(underPressCount).equals(0);
    // With the menu closed, the same tap reaches the button.
    await _tap(tester, _under);
    check(underPressCount).equals(1);
  });

  // A delete and a discard ask the same way.
  Bdd(feature).scenario('asks before a destructive action runs').runWidgets((tester) async {
    final pressedLabels = <String>[];
    await _pump(tester, _Page(actions: _actions(pressedLabels)));
    await _tap(tester, _more);

    await _tap(tester, _delete);
    check(find.text(_confirmMessage).evaluate()).isNotEmpty;
    check(pressedLabels).isEmpty;

    await _tap(tester, _delete);
    check(pressedLabels).deepEquals([_delete]);
  });

  // Neither look decides this one.
  Bdd(feature)
      .scenario('leaves a destructive action undone when the person backs out')
      .runWidgets((tester) async {
        final pressedLabels = <String>[];
        await _pump(tester, _Page(actions: _actions(pressedLabels)));
        await _tap(tester, _more);

        await _tap(tester, _delete);
        await _tap(tester, 'Cancel');

        check(find.text(_confirmMessage).evaluate()).isEmpty;
        check(pressedLabels).isEmpty;
      }, variant: androidOnly);

  Bdd(feature)
      .scenario("draws a destructive action in its platform's red, over the app's own colours")
      .runWidgets((tester) async {
        await _pump(
          tester,
          _Page(actions: _actions([], withIcons: true)),
          materialTheme: pinnedColoursTheme(),
        );
        await _tap(tester, _more);
        final redArgb = destructiveArgbOf(tester.element(find.byType(PlatformActionsMenu)));

        check(argbOf(labelStyle(tester, _delete))).equals(redArgb);
        check(iconArgb(tester, _deleteIcon)).equals(redArgb);
        check(argbOf(labelStyle(tester, _share))).not(.it()..equals(redArgb));
      });

  Bdd(feature)
      .scenario('draws a disabled destructive action like any disabled one on Android')
      .runWidgets((tester) async {
        await _pump(
          tester,
          const _Page(
            actions: {
              PlatformMenuAction.normal(label: _share, isEnabled: false, onPressed: noop),
              PlatformMenuAction.delete(
                label: _delete,
                confirmMessage: _confirmMessage,
                isEnabled: false,
                onPressed: noop,
              ),
            },
          ),
        );
        await _tap(tester, _more);

        check(argbOf(labelStyle(tester, _delete))).equals(argbOf(labelStyle(tester, _share)));
      }, variant: androidOnly);

  Bdd(feature)
      .scenario("puts an action's icon on its platform's side of the label")
      .runWidgets((tester) async {
        await _pump(tester, _Page(actions: _actions([], withIcons: true)));
        await _tap(tester, _more);

        final iconX = tester.getCenter(find.byIcon(_shareIcon)).dx;
        final labelX = tester.getCenter(find.text(_share)).dx;
        // Before it on Material, after it on iOS.
        check(iconX < labelX).equals(designLanguage == .material);
      });

  Bdd(feature).scenario('still shows an iconData icon').runWidgets((tester) async {
    await _pump(
      tester,
      const _Page(
        actions: {PlatformMenuAction.normal(label: _share, iconData: _shareIcon, onPressed: noop)},
      ),
    );
    await _tap(tester, _more);

    check(find.byIcon(_shareIcon).evaluate()).isNotEmpty;
  }, variant: androidOnly);

  Bdd(feature)
      .scenario('refuses a menu the guidelines rule out')
      .runOutlineWidgets<Set<PlatformMenuAction>>(
        // The icon rule refuses an empty menu too.
        examples: {
          'with icons on only some actions': {
            _actions([], withIcons: true).first,
            ..._actions([]).skip(1),
          },
          'with an icon passed both ways': {
            const PlatformMenuAction.normal(
              label: _share,
              icon: Icon(_shareIcon),
              iconData: _shareIcon,
              onPressed: noop,
            ),
          },
          'with 2 actions sharing a label': {_actions([]).first, _actions([]).first},
        },
        outline: (tester, actions) async {
          await _pump(tester, _Page(actions: actions));

          check(tester.takeException()).isA<AssertionError>();
        },
      );
}
