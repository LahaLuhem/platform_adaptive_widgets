import 'package:flutter/foundation.dart';

/// The widget family a `PlatformXxx` widget draws with.
enum DesignLanguage() {
  /// `material_ui` widgets.
  material,

  /// `cupertino_ui` widgets.
  cupertino,
}

/// Only switch on it, one look per case, and release builds drop the other look. For anything else,
/// like an `if`, use [isMaterial] + [isCupertino]
/// ([more](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/design_language.md)).
@pragma('vm:platform-const-if', !kDebugMode)
DesignLanguage get designLanguage =>
    // A switch expression here breaks release builds, since the pragma can't evaluate one.
    defaultTargetPlatform == .iOS || defaultTargetPlatform == .macOS ? .cupertino : .material;

/// Whether widgets draw Material. Read it right in the `if`, and Cupertino release builds drop the
/// branch ([more](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/design_language.md#one-look)).
@pragma('vm:platform-const-if', !kDebugMode)
bool get isMaterial {
  switch (designLanguage) {
    case .material:
      return true;
    case .cupertino:
      return false;
  }
}

/// Whether widgets draw Cupertino. Read it right in the `if`, and Material release builds drop the
/// branch ([more](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/design_language.md#one-look)).
@pragma('vm:platform-const-if', !kDebugMode)
bool get isCupertino {
  switch (designLanguage) {
    case .material:
      return false;
    case .cupertino:
      return true;
  }
}
