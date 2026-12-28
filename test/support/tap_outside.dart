import 'package:flutter_test/flutter_test.dart';

import 'platform_harness.dart';

/// Taps the screen's corner, clear of any dialog, sheet or menu, and lets it close.
Future<void> tapOutside(WidgetTester tester) async {
  await tester.tapAt(const Offset(4, 4));
  await pumpTransition(tester);
}
