// Named after the widget it serves, not after its first declaration.
// ignore_for_file: prefer-match-file-name

/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
///
/// @docImport '/src/interaction/form_section/platform_form_section.dart';
library;

import 'package:flutter/widgets.dart';

/// M3's 2 text field variants. A form shouldn't mix them.
enum MaterialTextFieldVariant() {
  /// A tinted box with a line under it.
  filled,

  /// A line around the field.
  outlined,
}

/// Material-side settings for [PlatformFormSection].
final class const MaterialFormSectionData({
  /// The variant every field in the section draws in. Left out, the app's.
  final MaterialTextFieldVariant? fieldVariant,
}) {
  /// Creates Material-side settings for [PlatformFormSection].
  this;
}

/// Cupertino-side settings for [PlatformFormSection].
final class const CupertinoFormSectionData({
  /// Left out, iOS's own, in a shade that shows on the page. Set it on a box you paint yourself, which
  /// the section can't see.
  final Color? cardColor,

  /// Forwards to [CupertinoFormSection.backgroundColor].
  @Deprecated('The page shows there now, so colour that with PlatformScaffold.backgroundColor.')
  final Color? backgroundColor,
}) {
  /// Creates Cupertino-side settings for [PlatformFormSection].
  this;
}
