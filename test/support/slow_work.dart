import 'dart:async';

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoActivityIndicator;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show LoadingIndicator;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart' show designLanguage;
import 'package:platform_adaptive_widgets/src/painting/internal/short_wait_spinner.dart'
    show kShortWaitDelay;

import 'platform_harness.dart';

/// A debounced action's work, which a scenario ends by hand.
final class SlowWork() {
  final _runs = <Completer<void>>[];

  int get starts => _runs.length;

  Future<void> run() {
    final runCompleter = Completer<void>();
    _runs.add(runCompleter);

    return runCompleter.future;
  }

  void end() => _runs.last.complete();

  void fail(Object error) => _runs.last.completeError(error);
}

Finder get actionSpinner => switch (designLanguage) {
  .material => find.byType(LoadingIndicator),
  .cupertino => find.byType(CupertinoActivityIndicator),
};

Color? actionSpinnerColour(WidgetTester tester) => switch (designLanguage) {
  .material => tester.widget<LoadingIndicator>(actionSpinner).color,
  .cupertino => tester.widget<CupertinoActivityIndicator>(actionSpinner).color,
};

Future<void> tapUntilBusy(WidgetTester tester, Finder button) async {
  await tester.tap(button);
  // The wait starts with the frame after the tap.
  await tester.pump();
  await pumpThrough(tester, kShortWaitDelay);
}
