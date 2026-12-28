import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSearchTextField;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show SearchBar;

import '/src/foundation/platform_widget_base.dart';
import '/src/interaction/search_bar/platform_search_bar_data.dart';
import '/src/utils/internal/deprecation_messages.dart';

/// [SearchBar] on Material, [CupertinoSearchTextField] on Cupertino.
///
/// Its background, padding and text styles live in [materialSearchBarData] / [cupertinoSearchBarData], since
/// Material takes a [WidgetStateProperty] for each and Cupertino a plain value. See
/// `APPENDIX.md#field-classification`.
///
/// Known Flutter gap: a keyboard can still press a disabled bar's buttons, on Material
/// ([flutter/flutter#199385](https://github.com/flutter/flutter/issues/199385)) and Cupertino
/// ([flutter/flutter#199383](https://github.com/flutter/flutter/issues/199383)).
///
/// Guidelines: [M3 search](https://m3.material.io/components/search/guidelines),
/// [HIG search fields](https://developer.apple.com/design/human-interface-guidelines/search-fields#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/interaction/search_bar/platform_search_bar_snippet.dart#platform_search_bar}
class const PlatformSearchBar({
  /// Required even when disabled, which is [isEnabled]'s job. See `APPENDIX.md#callback-nullability`.
  required final ValueChanged<String> onChanged,

  /// Forwards to [SearchBar.controller] on Material and [CupertinoSearchTextField.controller] on Cupertino.
  final TextEditingController? controller,

  /// Shown while the bar is empty. Cupertino calls it the placeholder.
  final String? hintText,

  /// Usually the magnifying glass. Left out, Cupertino shows [kDefaultCupertinoSearchBarLeading], since it
  /// needs one.
  final Widget? leading,

  /// Fires on the keyboard's action key.
  final ValueChanged<String>? onSubmitted,

  /// Fires on a tap of the bar itself.
  final VoidCallback? onTap,

  /// Left out, each platform brings its own default.
  final TextInputType? keyboardType,

  /// Whether the bar grabs focus when mounted. Forwards to [SearchBar.autoFocus] on Material and
  /// [CupertinoSearchTextField.autofocus] on Cupertino.
  final bool autoFocus = false,

  /// {@macro flutter.widgets.Focus.focusNode}
  final FocusNode? focusNode,

  /// Cupertino's nullable `enabled`, as one boolean.
  final bool isEnabled = true,

  /// Forwards to [CupertinoSearchTextField.smartDashesType].
  @Deprecated(kOnlyIosReadsSearchBarMessage) final SmartDashesType? smartDashesType,

  /// Forwards to [CupertinoSearchTextField.smartQuotesType].
  @Deprecated(kOnlyIosReadsSearchBarMessage) final SmartQuotesType? smartQuotesType,

  /// Material-branch overrides, plus the knobs Cupertino has no answer for.
  final MaterialSearchBarData materialSearchBarData = const MaterialSearchBarData(),

  /// Cupertino-branch overrides, plus the knobs Material has no answer for.
  final CupertinoSearchBarData cupertinoSearchBarData = const CupertinoSearchBarData(),
  super.widgetKey,
  super.key,
}) extends PlatformWidgetKeyedBase {
  /// Creates a platform-adaptive search bar.
  this;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) => SearchBar(
    key: widgetKey,
    controller: controller,
    focusNode: focusNode,
    hintText: hintText,
    leading: leading,
    trailing: materialSearchBarData.trailing,
    onTap: onTap,
    onTapOutside: materialSearchBarData.onTapOutside,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    constraints: materialSearchBarData.constraints,
    elevation: materialSearchBarData.elevation,
    backgroundColor: materialSearchBarData.backgroundColor,
    shadowColor: materialSearchBarData.shadowColor,
    surfaceTintColor: materialSearchBarData.surfaceTintColor,
    overlayColor: materialSearchBarData.overlayColor,
    side: materialSearchBarData.side,
    shape: materialSearchBarData.shape,
    padding: materialSearchBarData.padding,
    textStyle: materialSearchBarData.textStyle,
    hintStyle: materialSearchBarData.hintStyle,
    textCapitalization: materialSearchBarData.textCapitalization,
    enabled: isEnabled,
    autoFocus: autoFocus,
    textInputAction: materialSearchBarData.textInputAction,
    keyboardType: keyboardType,
    scrollPadding: materialSearchBarData.scrollPadding,
    contextMenuBuilder: materialSearchBarData.contextMenuBuilder,
    readOnly: materialSearchBarData.readOnly,
  );

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) => CupertinoSearchTextField(
    key: widgetKey,
    controller: controller,
    onChanged: onChanged,
    onSubmitted: onSubmitted,
    style: cupertinoSearchBarData.style,
    placeholder: hintText,
    placeholderStyle: cupertinoSearchBarData.placeholderStyle,
    decoration: cupertinoSearchBarData.decoration,
    backgroundColor: cupertinoSearchBarData.backgroundColor,
    borderRadius: cupertinoSearchBarData.borderRadius,
    keyboardType: keyboardType ?? const CupertinoSearchTextField().keyboardType,
    padding: cupertinoSearchBarData.padding,
    itemColor: cupertinoSearchBarData.itemColor,
    itemSize: cupertinoSearchBarData.itemSize,
    prefixInsets: cupertinoSearchBarData.prefixInsets,
    prefixIcon: leading ?? kDefaultCupertinoSearchBarLeading,
    suffixInsets: cupertinoSearchBarData.suffixInsets,
    suffixIcon: cupertinoSearchBarData.suffixIcon,
    suffixMode: cupertinoSearchBarData.suffixMode,
    onSuffixTap: cupertinoSearchBarData.onSuffixTap,
    restorationId: cupertinoSearchBarData.restorationId,
    focusNode: focusNode,
    smartQuotesType: cupertinoSearchBarData.smartQuotesType ?? smartQuotesType,
    smartDashesType: cupertinoSearchBarData.smartDashesType ?? smartDashesType,
    enableIMEPersonalizedLearning: cupertinoSearchBarData.enableIMEPersonalizedLearning,
    autofocus: autoFocus,
    onTap: onTap,
    autocorrect: cupertinoSearchBarData.autocorrect,
    enabled: isEnabled,
    cursorWidth: cupertinoSearchBarData.cursorWidth,
    cursorHeight: cupertinoSearchBarData.cursorHeight,
    cursorRadius: cupertinoSearchBarData.cursorRadius,
    cursorOpacityAnimates: cupertinoSearchBarData.cursorOpacityAnimates,
    cursorColor: cupertinoSearchBarData.cursorColor,
  );
}
