/// @docImport '/src/interaction/internal/section_header.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart'
    show
        CupertinoColors,
        CupertinoDynamicColor,
        CupertinoFormSection,
        CupertinoPageScaffoldBackgroundColor,
        CupertinoTheme;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// cupertino_ui's own, private there. The clip alone leaves jagged corners on the web.
const _kCardRadius = BorderRadius.all(Radius.circular(10));

/// A section on Cupertino: a card of rows, straight on the page (APPENDIX.md#section-card).
@internal
final class const CupertinoSection({
  required final List<Widget> rows,

  /// A [SectionHeader].
  final Widget? header,
  final Widget? footer,

  /// Left out, iOS's own, in a shade that shows on the page.
  final Color? cardColor,

  /// Around the card. Left out, the page shows there.
  final Color? backgroundColor,
  super.key,
}) extends StatelessWidget {
  /// Creates a Cupertino section.
  this;

  @override
  Widget build(BuildContext context) => CupertinoFormSection.insetGrouped(
    header: header,
    footer: footer,
    // cupertino_ui's own grey ends where the section does, as a band across the page.
    backgroundColor: backgroundColor ?? const Color(0x00000000),
    decoration: BoxDecoration(
      color: CupertinoDynamicColor.maybeResolve(cardColor, context) ?? _defaultCardColour(context),
      borderRadius: _kCardRadius,
    ),
    // So a pressed row keeps the card's round corners.
    clipBehavior: .hardEdge,
    children: rows,
  );

  /// iOS's own, or its next shade up on a page that would hide the card, like a white one.
  Color _defaultCardColour(BuildContext context) {
    final pageLuminance = _luminanceOf(
      context,
      backgroundColor ??
          CupertinoPageScaffoldBackgroundColor.maybeOf(context) ??
          CupertinoTheme.of(context).scaffoldBackgroundColor,
    );
    final cardLuminanceGap = _luminanceGapTo(context, _cardDynamicColour, pageLuminance);

    // Hidden once the page is closer to the card than to iOS's own page or the next shade.
    final isCardHidden =
        cardLuminanceGap <
            _luminanceGapTo(context, CupertinoColors.systemGroupedBackground, pageLuminance) &&
        cardLuminanceGap < _luminanceGapTo(context, _nextDynamicShade, pageLuminance);

    return (isCardHidden ? _nextDynamicShade : _cardDynamicColour).resolveFrom(context);
  }

  static const _cardDynamicColour = CupertinoColors.secondarySystemGroupedBackground;
  static const _nextDynamicShade = CupertinoColors.tertiarySystemGroupedBackground;

  static double _luminanceOf(BuildContext context, Color colour) =>
      CupertinoDynamicColor.resolve(colour, context).computeLuminance();

  static double _luminanceGapTo(BuildContext context, Color colour, double pageLuminance) =>
      (_luminanceOf(context, colour) - pageLuminance).abs();
}
