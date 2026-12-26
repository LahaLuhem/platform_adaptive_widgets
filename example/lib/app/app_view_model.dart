import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:pmvvm/pmvvm.dart';

/// What the About tab sets for the whole app: light or dark, and which platform to draw as.
final class AppViewModel() extends ViewModel {
  final _themeModeNotifier = ValueNotifier(ThemeMode.system);

  ValueListenable<ThemeMode> get themeModeListenable => _themeModeNotifier;

  // A view-event callback, named on<Event> per CODESTYLE.
  // ignore: use_setters_to_change_properties
  void onThemeModeSelected(ThemeMode mode) => _themeModeNotifier.value = mode;

  /// Only for debug builds. The setter throws in others.
  void onPlatformSelected(TargetPlatform platform) {
    debugDefaultTargetPlatformOverride = platform;
    // No notifier of our own: a 2nd copy would go stale when `o` in `flutter run` flips the platform.
    notifyListeners();
  }

  @override
  void dispose() {
    if (kDebugMode) debugDefaultTargetPlatformOverride = null;
    _themeModeNotifier.dispose();

    super.dispose();
  }
}
