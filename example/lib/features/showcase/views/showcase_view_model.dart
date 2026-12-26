import 'package:flutter/foundation.dart';
import 'package:pmvvm/pmvvm.dart';

import '/features/showcase/data/navigation/platform_route.dart';
import 'pushed_demo_page.dart';

/// State for the "Under the hood" tab's live proofs, and the 2 page pushes, which go through [pushPlatformRoute].
final class ShowcaseViewModel() extends ViewModel {
  final _tapCountNotifier = ValueNotifier(0);
  final _shouldEnableControlNotifier = ValueNotifier(true);
  final _isGatedControlOnNotifier = ValueNotifier(true);

  /// Survives tab switches, which is the proof: the tab is kept alive, not rebuilt.
  ValueListenable<int> get tapCountListenable => _tapCountNotifier;

  /// Drives the control below the master switch.
  ValueListenable<bool> get shouldEnableControlListenable => _shouldEnableControlNotifier;

  ValueListenable<bool> get isGatedControlOnListenable => _isGatedControlOnNotifier;

  void onIncrementPressed() => _tapCountNotifier.value++;

  // A view-event callback, named on<Event> per CODESTYLE.
  // ignore: use_setters_to_change_properties
  void onEnableControlToggled({required bool value}) => _shouldEnableControlNotifier.value = value;

  // A view-event callback, named on<Event> per CODESTYLE.
  // ignore: use_setters_to_change_properties
  void onGatedControlToggled({required bool value}) => _isGatedControlOnNotifier.value = value;

  Future<void> onPushPagePressed({required bool shouldUseLargeTitle}) =>
      pushPlatformRoute(context, (_) => PushedDemoPage(shouldUseLargeTitle: shouldUseLargeTitle));

  @override
  void dispose() {
    _tapCountNotifier.dispose();
    _shouldEnableControlNotifier.dispose();
    _isGatedControlOnNotifier.dispose();

    super.dispose();
  }
}
