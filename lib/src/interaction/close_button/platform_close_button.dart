/// @docImport '/src/dialogs/dialog/platform_dialog.dart';
/// @docImport '/src/dialogs/modal_bottom_sheet/platform_modal_bottom_sheet.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoButton, CupertinoColors, CupertinoDynamicColor, CupertinoIcons;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show CloseButton;

import '/src/foundation/platform_widget_base.dart';
import '/src/utils/internal/material_localizations_or_english.dart';

/// UIKit's iOS 18 close button.
const _kCupertinoCloseButtonDiameter = 30.0;

/// As wide as UIKit's X. cupertino_icons has no bold, so it reads lighter.
const _kCupertinoCloseButtonXmarkSize = 17.7;

/// A round X that closes its route: M3's [CloseButton] on Material, UIKit's iOS 18 close button on Cupertino.
///
/// For content with no bar, like an [openPlatformRawModalBottomSheet] or [openPlatformRawDialog]. Put
/// it top-leading, where the HIG puts Close. It pops through [Navigator.maybePop], so a [PopScope] can
/// ask first.
///
/// Known gap: cupertino_ui has no Close string until
/// [flutter/packages#13589](https://github.com/flutter/packages/pull/13589), so this reads Material's.
///
/// Guidelines: [M3 bottom sheets](https://m3.material.io/components/bottom-sheets/guidelines),
/// [HIG sheets](https://developer.apple.com/design/human-interface-guidelines/sheets#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/interaction/close_button/platform_close_button_snippet.dart#platform_close_button}
class const PlatformCloseButton({
  /// Its screen-reader name on Cupertino. Left out, it's Close in the app's language, from Material's
  /// translations. Material's [CloseButton] names itself.
  final String? label,
  super.widgetKey,
  super.key,
}) extends PlatformWidgetKeyedBase {
  /// Creates a platform-adaptive close button.
  this;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) => CloseButton(key: widgetKey);

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) => CupertinoButton(
    // Left at large: its 44pt minimum is UIKit's close-button tap area.
    key: widgetKey,
    // Unpadded, so taps land a little past the circle, as on UIKit.
    padding: .zero,
    onPressed: () => Navigator.maybePop(context),
    child: Semantics(
      // Only Material's word, which cupertino_ui lacks. None of its widgets come along.
      label: label ?? materialLocalizationsOrEnglish(context).closeButtonLabel,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: CupertinoDynamicColor.resolve(CupertinoColors.tertiarySystemFill, context),
          shape: .circle,
        ),
        child: SizedBox.square(
          dimension: _kCupertinoCloseButtonDiameter,
          child: Icon(
            CupertinoIcons.xmark,
            size: _kCupertinoCloseButtonXmarkSize,
            color: CupertinoDynamicColor.resolve(CupertinoColors.secondaryLabel, context),
          ),
        ),
      ),
    ),
  );
}
