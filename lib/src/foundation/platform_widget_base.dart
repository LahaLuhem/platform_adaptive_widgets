// Widgets may need space to compute their layout.
// ignore_for_file: avoid-returning-widgets

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/src/utils/design_language.dart';

/// A widget with a look per platform. Fill in [buildMaterial] and [buildCupertino], and release builds
/// keep only the one [designLanguage] picks.
abstract class const PlatformWidgetBase({super.key}) extends StatelessWidget {
  /// Creates a platform-adaptive widget.
  this;

  @override
  @protected
  @nonVirtual
  Widget build(BuildContext context) => switch (designLanguage) {
    .material => buildMaterial(MaterialBuildContext._(context)),
    .cupertino => buildCupertino(CupertinoBuildContext._(context)),
  };

  /// Builds the Material look.
  @protected
  @visibleForOverriding
  Widget buildMaterial(MaterialBuildContext context);

  /// Builds the Cupertino look.
  @protected
  @visibleForOverriding
  Widget buildCupertino(CupertinoBuildContext context);
}

/// What [PlatformWidgetBase.buildMaterial] gets. Only the base makes one, so nothing else can build
/// that look and skip [designLanguage].
extension type MaterialBuildContext._(BuildContext _context) implements BuildContext;

/// What [PlatformWidgetBase.buildCupertino] gets, for the same reason.
extension type CupertinoBuildContext._(BuildContext _context) implements BuildContext;

/// A [PlatformWidgetBase] that takes a key for the platform's own widget too.
@internal
abstract class const PlatformWidgetKeyedBase({
  /// The key of the platform's own widget inside.
  final Key? widgetKey,
  super.key,
}) extends PlatformWidgetBase {
  /// Creates a keyed platform-adaptive widget.
  this;
}

/// A [PlatformWidgetBase] that wraps a required [child].
@internal
abstract class const PlatformWidgetBuilderBase({
  /// The widget inside.
  required final Widget child,
  super.key,
}) extends PlatformWidgetBase {
  /// Creates a platform-adaptive builder widget with a required [child].
  this;
}

/// Both of the above at once.
@internal
abstract class const PlatformWidgetKeyedBuilderBase({
  /// The widget inside.
  required final Widget child,
  super.widgetKey,
  super.key,
}) extends PlatformWidgetKeyedBase {
  /// Creates a keyed platform-adaptive builder widget with a required [child].
  this;
}
