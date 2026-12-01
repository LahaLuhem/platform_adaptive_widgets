import 'package:flutter/foundation.dart';

/// The widget family a `PlatformXxx` widget draws with.
enum DesignLanguage() {
  /// `material_ui` widgets.
  material,

  /// `cupertino_ui` widgets.
  cupertino,
}

/// Switch on it, one look per case, and release builds drop the other look
/// ([more shapes](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/design_language.md)).
@pragma('vm:platform-const-if', !kDebugMode)
DesignLanguage get designLanguage =>
    // A switch expression here breaks release builds, since the pragma can't evaluate one.
    defaultTargetPlatform == .iOS || defaultTargetPlatform == .macOS ? .cupertino : .material;
