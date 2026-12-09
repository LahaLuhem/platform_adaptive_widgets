/// @docImport '/src/interaction/text_field/platform_text_field.dart';
library;

import 'package:flutter/foundation.dart';

/// Whether a field's value passed its checks, from whichever form library runs them. A field that
/// isn't checked yet takes none at all.
///
/// Guidelines: [M3 text fields](https://m3.material.io/components/text-fields/guidelines),
/// [HIG writing](https://developer.apple.com/design/human-interface-guidelines/writing#Best-practices).
sealed class const PlatformValidity._() {
  /// The value passed.
  const factory valid() = ValidValidity;

  /// The value failed, and [PlatformTextField] shows [message] under it. Say how to fix it.
  const factory invalid(String message) = InvalidValidity;
}

/// What [PlatformValidity.valid] builds.
@internal
final class const ValidValidity() extends PlatformValidity {
  this : super._();
}

/// What [PlatformValidity.invalid] builds.
@internal
final class const InvalidValidity(final String message) extends PlatformValidity {
  this : super._();
}
