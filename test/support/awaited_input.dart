import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart' show addTearDown;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart'
    show PlatformRequiredInput;

const pressed = 'pressed';
const incomplete = 'incomplete';

/// Input an action waits on, and what taps on that action ran.
final class AwaitedInput({bool isIn = false}) {
  final _isInNotifier = ValueNotifier(isIn);
  final taps = <String>[];
  late final requiredInput = PlatformRequiredInput(
    listenable: _isInNotifier,
    isComplete: () => _isInNotifier.value,
    onIncomplete: () => taps.add(incomplete),
  );

  this {
    addTearDown(_isInNotifier.dispose);
  }

  set isIn(bool value) => _isInNotifier.value = value;

  void press() => taps.add(pressed);
}
