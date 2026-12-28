/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
/// @docImport 'package:material_ui/material_ui.dart';
/// @docImport '/src/dialogs/dialog/platform_dialog.dart';
library;

import 'dart:ui' show SemanticsRole;

import 'package:flutter/widgets.dart';

/// `showDialog`'s own default for `useSafeArea`.
@Deprecated(
  "Does nothing, the dialogs leave it to showDialog's own default. Goes in the next major.",
)
const kDefaultMaterialDialogUseSafeArea = true;

/// Default value for [MaterialFullscreenDialogData.insetAnimationDuration]. Same as `Dialog.fullscreen`'s.
const kDefaultMaterialDialogInsetAnimationDuration = Duration.zero;

/// Default value for [MaterialFullscreenDialogData.insetAnimationCurve]. Same as `Dialog.fullscreen`'s.
const kDefaultMaterialDialogInsetAnimationCurve = Curves.decelerate;

/// Default value for [MaterialFullscreenDialogData.semanticsRole]. Same as `Dialog.fullscreen`'s.
const kDefaultMaterialDialogSemanticsRole = SemanticsRole.dialog;

/// Material-side settings for `openPlatformFullscreenDialog`, passed as its `materialDialogData`.
///
/// Only what a full-screen dialog honours. The background is the flat `backgroundColor` on the show
/// function, shared with Cupertino, whose route has nothing more to set.
// Named after what it configures, like every data file.
// ignore: prefer-match-file-name
final class const MaterialFullscreenDialogData({
  /// Overrides the dialog's open and close animation, passed to [showDialog].
  final AnimationStyle? animationStyle,

  /// Where focus goes past the dialog's first or last control, passed to [showDialog].
  final TraversalEdgeBehavior? traversalEdgeBehavior,

  /// Picks which screen of a foldable the dialog opens on.
  final Offset? anchorPoint,

  /// How the dialog slides up out of the keyboard's way.
  final Duration insetAnimationDuration = kDefaultMaterialDialogInsetAnimationDuration,

  /// {@macro cupertino_ui.dialog.insetAnimationCurve}
  final Curve insetAnimationCurve = kDefaultMaterialDialogInsetAnimationCurve,

  /// Forwards to [Dialog.semanticsRole].
  final SemanticsRole semanticsRole = kDefaultMaterialDialogSemanticsRole,
}) {
  /// Creates Material-side settings for `openPlatformFullscreenDialog`.
  this;
}
