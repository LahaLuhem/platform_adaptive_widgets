/// @docImport 'package:material_ui/material_ui.dart';
/// @docImport '/src/painting/loading_indicator/platform_loading_indicator.dart';
library;

/// How big a [PlatformLoadingIndicator] is, in M3's sizes on Material and SwiftUI's
/// [`controlSize`](https://developer.apple.com/documentation/swiftui/view/controlsize(_:)) on Cupertino.
enum PlatformIndicatorSize() {
  /// Next to text, or in a row: 24 on Material, 14 on Cupertino.
  small,

  /// On a page or in a card: 48 on Material, unless a [LoadingIndicatorTheme] changes it, and 20 on Cupertino.
  medium,

  /// On a page in a large window: 96 on Material, 37 on Cupertino.
  large,
}
