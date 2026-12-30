import 'dart:async';

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

class const _SaveIntent() extends Intent;

const _body = SizedBox.expand();

class _RouterDelegate() extends RouterDelegate<Object> with ChangeNotifier {
  @override
  Widget build(BuildContext context) => const PlatformScaffold(body: _body);

  @override
  Future<bool> popRoute() async => false;

  @override
  Future<void> setNewRoutePath(Object configuration) => Future.value();
}

void main() {
  final feature = BddFeature('PlatformApp');

  Bdd(feature).scenario("runs an app's own shortcut next to Flutter's").runWidgets((tester) async {
    var saveCount = 0;
    final focusNode = FocusNode();
    addTearDown(focusNode.dispose);
    await tester.pumpWidget(
      PlatformApp(
        shortcuts: const {SingleActivator(.f2): _SaveIntent()},
        actions: {_SaveIntent: CallbackAction<_SaveIntent>(onInvoke: (_) => saveCount++)},
        home: Column(
          children: [
            const Focus(autofocus: true, child: SizedBox.square(dimension: 48)),
            Focus(focusNode: focusNode, child: const SizedBox.square(dimension: 48)),
          ],
        ),
      ),
    );
    await tester.pump();

    await pressKey(tester, .f2);
    check(saveCount).equals(1);
    await pressKey(tester, .tab);
    check(focusNode.hasFocus).isTrue;
  });

  Bdd(feature)
      .scenario("an app's own shortcut wins over Flutter's for the same key")
      .runOutlineWidgets<ShortcutActivator>(
        examples: {
          'spelled as Flutter does': const SingleActivator(.tab),
          'spelled another way': LogicalKeySet(.tab),
        },
        outline: (tester, shortcut) async {
          var saveCount = 0;
          await tester.pumpWidget(
            PlatformApp(
              shortcuts: {shortcut: const _SaveIntent()},
              actions: {_SaveIntent: CallbackAction<_SaveIntent>(onInvoke: (_) => saveCount++)},
              home: const Focus(autofocus: true, child: SizedBox()),
            ),
          );
          await tester.pump();

          await pressKey(tester, .tab);
          check(saveCount).equals(1);
        },
        // The same on both looks, once the bindings arrive.
        variant: androidOnly,
      );

  Bdd(feature).scenario("shows the app's router, and toasts over it").runWidgets((tester) async {
    final routerDelegate = _RouterDelegate();
    addTearDown(routerDelegate.dispose);
    await tester.pumpWidget(PlatformApp.router(routerDelegate: routerDelegate));

    unawaited(showPlatformToast(context: tester.element(find.byWidget(_body)), message: 'Saved'));
    await pumpTransition(tester);
    check(find.text('Saved').hitTestable().evaluate()).isNotEmpty;
  });
}
