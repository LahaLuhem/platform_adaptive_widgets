import 'dart:async' show Completer;

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/gestures.dart' show kPressTimeout;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

const _share = 'Share Contact';
const _delete = 'Delete Contact';
const _confirmMessage = 'Their messages stay.';
const _deleteIcon = Icons.delete;

// Back from a row's end, clear of its label.
const _pastLabel = Offset(8, 0);

/// In an app with its own colours, which the red has to beat.
Future<void> _pump(WidgetTester tester, List<Widget> tiles) => tester.pumpWidget(
  PlatformApp(
    materialAppData: MaterialAppData(theme: pinnedColoursTheme()),
    cupertinoAppData: const CupertinoAppData(theme: pinnedCupertinoTheme),
    home: PlatformScaffold(body: ListView(children: tiles)),
  ),
);

BuildContext _context(WidgetTester tester) => tester.element(find.byType(ListView));

Future<void> _tap(WidgetTester tester, String label) async {
  await tester.tap(find.text(label).last);
  await pumpTransition(tester);
}

/// Compares the 1st row's background with the idle row's.
Future<bool> _isFirstRowGrey(WidgetTester tester) async {
  final pixels = await pixelsOf(tester, find.byType(PlatformApp));
  final rows = find.byType(PlatformActionTile);
  int backgroundOf(Finder row) =>
      rgbaAt(pixels, (tester.getRect(row).centerRight - _pastLabel) * tester.view.devicePixelRatio);

  return backgroundOf(rows.first) != backgroundOf(rows.last);
}

void main() {
  final feature = BddFeature('PlatformActionTile');

  Bdd(feature).scenario('runs from a tap anywhere on its row').runWidgets((tester) async {
    var runs = 0;
    await _pump(tester, [PlatformActionTile.normal(label: _share, onPressed: () => runs++)]);

    await tester.tapAt(tester.getRect(find.byType(PlatformActionTile)).centerRight - _pastLabel);

    check(runs).equals(1);
  });

  // A discard takes the delete's branch.
  Bdd(feature)
      .scenario("draws a delete in its platform's red, over the app's own colours")
      .runWidgets((tester) async {
        await _pump(tester, const [
          PlatformActionTile.delete(label: _delete, confirmMessage: null, onPressed: noop),
        ]);

        check(argbOf(labelStyle(tester, _delete))).equals(destructiveArgbOf(_context(tester)));
      });

  Bdd(feature)
      .scenario("draws something harmless like any row on Android and in the app's accent on iOS")
      .runWidgets((tester) async {
        const plain = 'Phone';
        await _pump(tester, const [
          PlatformActionTile.normal(label: _share, onPressed: noop),
          PlatformListTile(title: Text(plain)),
        ]);

        check(argbOf(labelStyle(tester, _share))).equals(switch (designLanguage) {
          .material => argbOf(labelStyle(tester, plain)),
          .cupertino => PlatformTheme.of(_context(tester)).primaryColor.toARGB32(),
        });
      });

  // SwiftUI mixes them too.
  Bdd(feature)
      .scenario("draws a delete's icon red on Android and in the app's accent on iOS")
      .runWidgets((tester) async {
        await _pump(tester, const [
          PlatformActionTile.delete(
            label: _delete,
            confirmMessage: null,
            icon: Icon(_deleteIcon),
            onPressed: noop,
          ),
        ]);
        final context = _context(tester);

        check(iconArgb(tester, _deleteIcon)).equals(switch (designLanguage) {
          .material => destructiveArgbOf(context),
          .cupertino => PlatformTheme.of(context).primaryColor.toARGB32(),
        });
      });

  Bdd(feature)
      .scenario('draws a disabled delete like any disabled one, icon and all')
      .runWidgets((tester) async {
        await _pump(tester, const [
          PlatformActionTile.normal(label: _share, isEnabled: false, onPressed: noop),
          PlatformActionTile.delete(
            label: _delete,
            confirmMessage: null,
            icon: Icon(_deleteIcon),
            isEnabled: false,
            onPressed: noop,
          ),
        ]);
        final disabledArgb = argbOf(labelStyle(tester, _share));

        check(argbOf(labelStyle(tester, _delete))).equals(disabledArgb);
        check(iconArgb(tester, _deleteIcon)).equals(disabledArgb);
      });

  Bdd(feature).scenario('asks before a delete with a message runs').runWidgets((tester) async {
    var runs = 0;
    await _pump(tester, [
      PlatformActionTile.delete(
        label: _delete,
        confirmMessage: _confirmMessage,
        onPressed: () => runs++,
      ),
    ]);

    await _tap(tester, _delete);
    check(find.text(_confirmMessage).evaluate()).isNotEmpty;
    check(runs).equals(0);

    await _tap(tester, _delete);
    check(runs).equals(1);
  });

  // Neither look decides these 2.
  Bdd(feature)
      .scenario('leaves a delete undone when the person backs out')
      .runWidgets((tester) async {
        var runs = 0;
        await _pump(tester, [
          PlatformActionTile.delete(
            label: _delete,
            confirmMessage: _confirmMessage,
            onPressed: () => runs++,
          ),
        ]);

        await _tap(tester, _delete);
        await _tap(tester, cancelLabel(_context(tester)));

        check(find.text(_confirmMessage).evaluate()).isEmpty;
        check(runs).equals(0);
      }, variant: androidOnly);

  Bdd(feature).scenario('runs a delete with no message at once').runWidgets((tester) async {
    var runs = 0;
    await _pump(tester, [
      PlatformActionTile.delete(label: _delete, confirmMessage: null, onPressed: () => runs++),
    ]);

    await _tap(tester, _delete);

    check(runs).equals(1);
  }, variant: androidOnly);

  Bdd(feature)
      .scenario('reads as a button to screen readers, disabled or not')
      .runWidgets((tester) async {
        final semantics = tester.ensureSemantics();
        await _pump(tester, const [
          PlatformActionTile.normal(label: _share, onPressed: noop),
          PlatformActionTile.delete(
            label: _delete,
            confirmMessage: null,
            isEnabled: false,
            onPressed: noop,
          ),
        ]);

        for (final label in const [_share, _delete]) {
          check(because: label, buttonsNamed(label).evaluate()).isNotEmpty;
        }
        semantics.dispose();
      });

  Bdd(feature)
      .scenario('lets go of its row on iOS')
      .runOutlineWidgets<PlatformActionTile>(
        examples: {
          'while its slow work still runs': PlatformActionTile.normal(
            label: _share,
            onPressed: () => Completer<void>().future,
          ),
          'while it asks first': const PlatformActionTile.delete(
            label: _share,
            confirmMessage: _confirmMessage,
            onPressed: noop,
          ),
        },
        outline: (tester, tile) async {
          await _pump(tester, [
            tile,
            const PlatformActionTile.normal(label: 'Idle', onPressed: noop),
          ]);

          final gesture = await tester.startGesture(tester.getCenter(find.text(_share)));
          await pumpThrough(tester, kPressTimeout);
          check(because: 'held', await _isFirstRowGrey(tester)).isTrue;

          await gesture.up();
          await pumpTransition(tester);
          check(because: 'let go', await _isFirstRowGrey(tester)).isFalse;
        },
        variant: iosOnly,
      );
}
