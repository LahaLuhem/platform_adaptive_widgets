/// @docImport '/src/interaction/form_section/platform_form_section.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoListSection, CupertinoListTile;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/src/interaction/internal/cupertino_section.dart';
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

    return !FormSectionScope.contains(context)
        ? Semantics(
            container: true,
            child: CupertinoSection(
              header: header == null ? null : SectionHeader(child: Text(header)),
              rows: rows,
            ),
          )
        : Semantics(
            container: true,
            // The header is read as dimmed but not drawn so, like SwiftUI's label row.
            enabled: header == null ? null : isEnabled,
            child: CupertinoListSection.insetGrouped(
              // No card of its own, only cupertino_ui's dividers.
              margin: .zero,
              decoration: const BoxDecoration(),
              backgroundColor: const Color(0x00000000),
              // The section's card clips it.
              clipBehavior: .none,
              hasLeading: false,
              children: [
                if (header != null)
                  CupertinoListTile(title: SectionHeader(isInSection: true, child: Text(header))),
                ...rows,
              ],
            ),
          );
  }
}
