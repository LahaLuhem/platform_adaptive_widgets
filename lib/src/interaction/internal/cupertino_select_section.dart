/// @docImport '/src/interaction/form_section/platform_form_section.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart'
    show CupertinoFormSection, CupertinoListSection, CupertinoListTile;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/src/interaction/internal/form_section_scope.dart';
import '/src/interaction/internal/section_header.dart';

/// A select list on Cupertino: a section of its own, or rows in a [PlatformFormSection]'s card, as
/// SwiftUI's inline picker.
@internal
final class const CupertinoSelectSection({
  required final String? header,
  required final bool isEnabled,
  required final List<Widget> rows,
  super.key,
}) extends StatelessWidget {
  /// Creates a select list's section.
  this;

  @override
  Widget build(BuildContext context) {
    final header = this.header;

    // The list's node, named by the header.
    return Semantics(
      container: true,
      child: !FormSectionScope.contains(context)
          // A form section, header and all, as SwiftUI's picker heads a section of its own.
          ? CupertinoFormSection.insetGrouped(
              header: header == null ? null : SectionHeader(child: Text(header)),
              // As in a PlatformFormSection, so a pressed row keeps the card's round corners.
              clipBehavior: .hardEdge,
              children: rows,
            )
          : CupertinoListSection.insetGrouped(
              // No card of its own, so cupertino_ui draws its dividers just as the section's.
              margin: .zero,
              decoration: const BoxDecoration(),
              backgroundColor: const Color(0x00000000),
              // The section's card clips it.
              clipBehavior: .none,
              hasLeading: false,
              children: [
                if (header != null)
                  Semantics(
                    // Drawn as is but read dimmed with the options, as SwiftUI's label row.
                    enabled: isEnabled ? null : false,
                    child: CupertinoListTile(
                      title: SectionHeader(isInSection: true, child: Text(header)),
                    ),
                  ),
                ...rows,
              ],
            ),
    );
  }
}
