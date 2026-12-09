import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/src/foundation/platform_widget_base.dart';
import '/src/utils/internal/deprecation_messages.dart';

/// Builds one thing for Material and a different thing for Cupertino.
///
/// {@template platform_adaptive_widgets.builders_deprecated}
/// The compiler counts both builders as run, so release builds keep whatever the losing one builds
/// ([measured](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/costs.md#both-looks-in-one-call)).
/// A [PlatformWidgetBase] subclass or a `switch (designLanguage)` drops it
/// ([how](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/design_language.md)).
/// {@endtemplate}
@Deprecated(kUseBaseMessage)
class const PlatformWidget({
  /// Builds the Material look.
  @protected required final WidgetBuilder materialBuilder,

  /// Builds the Cupertino look.
  @protected required final WidgetBuilder cupertinoBuilder,
  super.key,
}) extends PlatformWidgetBase {
  /// Creates a platform-adaptive widget with a builder for each platform.
  @Deprecated(kUseBaseMessage)
  this;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) => materialBuilder(context);

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) => cupertinoBuilder(context);
}

/// Hands one [child] to whichever builder the platform calls for.
///
/// {@macro platform_adaptive_widgets.builders_deprecated}
@Deprecated(kUseBaseMessage)
class const PlatformWidgetBuilder({
  @protected
  /// Wraps [child] for Material.
  required final Widget Function(BuildContext context, Widget child) materialWidgetBuilder,

  @protected
  /// Wraps [child] for Cupertino.
  required final Widget Function(BuildContext context, Widget child) cupertinoWidgetBuilder,

  /// Goes to whichever builder runs.
  required final Widget child,
  super.key,
}) extends PlatformWidgetBase {
  /// Creates a platform-adaptive wrapper around a [child].
  @Deprecated(kUseBaseMessage)
  this;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) => materialWidgetBuilder(context, child);

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) => cupertinoWidgetBuilder(context, child);
}
