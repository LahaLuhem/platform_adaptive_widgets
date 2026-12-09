import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Theme;

import '/src/widgets/interaction/internal/section_header.dart';

/// Lines a select list's header up with its rows' titles, which start past their leading control.
@internal
const kSelectListTextInset = EdgeInsetsDirectional.only(start: 72, end: 24);

/// What androidx Preference and Android Settings put around a group's header.
const _kHeaderSpacing = EdgeInsets.only(top: 24, bottom: 8);

/// Nothing on Android has a footer under one group, so this follows Android Settings' end-of-page one.
const _kFooterSpacing = EdgeInsets.symmetric(vertical: 16);

/// A section's rows on Material, between its header and footer. The rows pad themselves, as
/// Android's own list rows do.
@internal
final class const MaterialSection({
  required final List<Widget> rows,

  /// Where the header and footer text sits sideways, lined up with the rows.
  required final EdgeInsetsGeometry textInset,
  final Widget? header,
  final Widget? footer,
  super.key,
}) extends StatelessWidget {
  /// Creates the Material frame around a section's rows.
  this;

  @override
  Widget build(BuildContext context) {
    final header = this.header;
    final footer = this.footer;
    final themeData = Theme.of(context);

    return Column(
      mainAxisSize: .min,
      crossAxisAlignment: .stretch,
      children: [
        if (header != null)
          Padding(
            padding: textInset.add(_kHeaderSpacing),
            child: DefaultTextStyle.merge(
              style: themeData.textTheme.titleSmall?.copyWith(color: themeData.colorScheme.primary),
              child: SectionHeader(child: header),
            ),
          ),
        ...rows,
        if (footer != null)
          Padding(
            padding: textInset.add(_kFooterSpacing),
            child: DefaultTextStyle.merge(
              style: themeData.textTheme.bodyMedium?.copyWith(
                color: themeData.colorScheme.onSurfaceVariant,
              ),
              child: footer,
            ),
          ),
      ],
    );
  }
}
