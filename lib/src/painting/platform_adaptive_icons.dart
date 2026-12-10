import 'package:flutter/widgets.dart';

import '/src/utils/internal/deprecation_messages.dart';

/// A holder for the icon getters an app adds as extensions. It also clashes with material_ui's own
/// `PlatformAdaptiveIcons`, so an app importing both has to hide one.
@Deprecated(kUseIconGettersMessage)
final class const PlatformAdaptiveIcons(
  /// What the icon getters an app adds as extensions read, through `context.platformIcon`.
  final BuildContext context,
) {
  /// Creates a new instance of [PlatformAdaptiveIcons].
  @Deprecated(kUseIconGettersMessage)
  this;
}
