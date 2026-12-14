import 'package:flutter/widgets.dart';

import '/src/painting/platform_adaptive_icons.dart';
import '/src/utils/design_language.dart';
import '/src/utils/internal/deprecation_messages.dart';

/// Icon helpers hung off [BuildContext].
@Deprecated(kUseIconGettersMessage)
// Purely for name-spacing collisions
// ignore: prefer-match-file-name
extension PlatformAdaptiveContextExtensions on BuildContext {
  /// The right icon set for the platform.
  @Deprecated(kUseIconGettersMessage)
  PlatformAdaptiveIcons get platformAdaptiveIcons => PlatformAdaptiveIcons(this);

  /// [material] or [cupertino], whichever [designLanguage] picks. Passing the other look's icon still
  /// costs a little code, which a switch doesn't.
  @Deprecated(kUseIconGettersMessage)
  IconData platformIcon({required IconData material, required IconData cupertino}) =>
      switch (designLanguage) {
        .material => material,
        .cupertino => cupertino,
      };
}
