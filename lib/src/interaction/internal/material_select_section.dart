import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/src/interaction/internal/form_section_scope.dart';
import '/src/interaction/internal/material_section.dart';
import '/src/interaction/internal/section_header.dart';

/// A select list on Material. Its header lines up with its rows, or in a form section with the fields
/// there.
@internal
final class const MaterialSelectSection({
  required final String? header,
  required final List<Widget> rows,
  super.key,
}) extends StatelessWidget {
  // Where the radio and checkbox rows start their text.
  static const _textInset = EdgeInsetsDirectional.only(start: 72, end: 24);

  @override
  Widget build(BuildContext context) {
    final header = this.header;
    final isInSection = FormSectionScope.contains(context);

    return MaterialSection(
      textInset: !isInSection ? _textInset : kFormSectionInset,
      header: header == null ? null : SectionHeader(isInSection: isInSection, child: Text(header)),
      rows: rows,
    );
  }
}
