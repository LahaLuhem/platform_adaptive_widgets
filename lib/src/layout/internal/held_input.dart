import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/src/dialogs/internal/optional_listenable_builder.dart';
import '/src/layout/platform_required_input.dart';
import '/src/utils/design_language.dart';

/// Turns a button off until its input is in, as the HIG asks. Material keeps it on, so a tap can say
/// what's missing.
@internal
class const HeldInput({
  required final PlatformRequiredInput? requiredInput,
  required final VoidCallback? onPressed,
  required final Widget Function(VoidCallback? onPressed, Widget child) builder,
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => switch (designLanguage) {
    .material => builder(onPressed, child),
    .cupertino => OptionalListenableBuilder(
      listenable: requiredInput?.listenable,
      builder: (_, child) =>
          builder(requiredInput?.isComplete() ?? true ? onPressed : null, child!),
      child: child,
    ),
  };
}
