import 'dart:async' show FutureOr;

import 'package:leak_tracker_flutter_testing/leak_tracker_flutter_testing.dart' show LeakTesting;

/// Flutter runs this around every widget test. Anything left undisposed fails the file.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  LeakTesting.enable();

  await testMain();
}
