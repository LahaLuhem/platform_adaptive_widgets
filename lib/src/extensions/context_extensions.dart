import 'package:flutter/widgets.dart';

import '/src/painting/platform_adaptive_icons.dart';
import '/src/utils/design_language.dart';

/// Icon helpers hung off [BuildContext].
// Purely for name-spacing collisions
// ignore: prefer-match-file-name
extension PlatformAdaptiveContextExtensions on BuildContext {
  /// The right icon set for the platform.
  PlatformAdaptiveIcons get platformAdaptiveIcons => PlatformAdaptiveIcons(this);

  /// [material] or [cupertino], whichever [designLanguage] picks. The receiver goes unused today and
  /// is here for the call-site reads and for icons that may want the theme later.
  IconData platformIcon({required IconData material, required IconData cupertino}) =>
      switch (designLanguage) {
        .material => material,
        .cupertino => cupertino,
      };
}
