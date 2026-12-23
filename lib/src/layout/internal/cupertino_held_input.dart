import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/src/dialogs/internal/optional_listenable_builder.dart';
import '/src/layout/app_bar/platform_required_input.dart';

/// Nulls [onPressed] until the input is in, as the HIG asks. Material keeps its button on.
@internal
class const CupertinoHeldInput({
  required final PlatformRequiredInput? requiredInput,
  required final VoidCallback? onPressed,
  required final Widget Function(VoidCallback? onPressed, Widget child) builder,
  required final Widget child,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => OptionalListenableBuilder(
    listenable: requiredInput?.listenable,
    builder: (_, child) => builder(requiredInput?.isComplete() ?? true ? onPressed : null, child!),
    child: child,
  );
}
