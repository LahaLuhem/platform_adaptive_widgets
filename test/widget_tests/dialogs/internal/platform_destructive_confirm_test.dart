import 'dart:async';

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/src/dialogs/internal/platform_destructive_confirm.dart';

import '../../../support/support.dart';

const _message = 'Its reminders are deleted too.';
const _confirm = 'Delete List';

Future<bool> _show(BuildContext context) =>
    showPlatformDestructiveConfirm(context: context, message: _message, confirmLabel: _confirm);

void main() {
  final feature = BddFeature('showPlatformDestructiveConfirm');

  Bdd(feature).scenario('marks the confirming button as destructive').runWidgets((tester) async {
    final context = await pumpForContext(tester);
    unawaited(_show(context));
    await pumpTransition(tester);

    check(argbOf(labelStyle(tester, _confirm))).equals(destructiveArgbOf(context));
  });
}
