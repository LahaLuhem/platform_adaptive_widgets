/// @docImport '/src/interaction/internal/section_header.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoColors, CupertinoFormSection;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// A section on Cupertino: a card around its rows.
@internal
final class const CupertinoSection({
  required final List<Widget> rows,

  /// A [SectionHeader].
  final Widget? header,
  final Widget? footer,

  /// Around the card. Left out, cupertino_ui's grouped grey.
  final Color? backgroundColor,
  super.key,
}) extends StatelessWidget {
  /// Creates a Cupertino section.
  this;

  @override
  Widget build(BuildContext context) => CupertinoFormSection.insetGrouped(
    header: header,
    footer: footer,
    // cupertino_ui's own default, since the parameter takes no null.
    backgroundColor: backgroundColor ?? CupertinoColors.systemGroupedBackground,
    // As cupertino_ui's list section does, so a pressed row keeps the card's round corners.
    clipBehavior: .hardEdge,
    children: rows,
  );
}
