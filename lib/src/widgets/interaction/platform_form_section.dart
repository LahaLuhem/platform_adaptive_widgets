/// @docImport '/src/widgets/interaction/platform_text_form_field.dart';
/// @docImport '/src/widgets/painting/platform_list_tile.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoFormSection;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/src/models/platform_widget_base.dart';
import '/src/widgets/interaction/internal/form_section_scope.dart';
import '/src/widgets/interaction/internal/material_section.dart';
import '/src/widgets/interaction/internal/section_header.dart';

/// Groups a form's rows: an inset-grouped [CupertinoFormSection] on Cupertino, a headed column on
/// Material, which has no section. A [PlatformTextFormField] inside draws as a row.
///
/// Guidelines: [M3 text fields](https://m3.material.io/components/text-fields/guidelines),
/// [HIG lists and tables](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/interaction/platform_form_section.dart#platform_form_section}
class const PlatformFormSection({
  /// Rows that pad themselves, like a [PlatformListTile]. Forwards to [CupertinoFormSection.children]
  /// on Cupertino.
  required final List<Widget> children,

  /// Names the group. Screen readers hear it as a heading.
  final Widget? header,

  /// Says more about the group, under its rows.
  final Widget? footer,
  super.widgetKey,
  super.key,
}) extends PlatformWidgetKeyedBase {
  /// Creates a section of form rows.
  this;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) => FormSectionScope(
    child: MaterialSection(
      key: widgetKey,
      textInset: kFormSectionInset,
      header: header,
      footer: footer,
      rows: children,
    ),
  );

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) {
    final header = this.header;

    return FormSectionScope(
      child: CupertinoFormSection.insetGrouped(
        key: widgetKey,
        header: header == null ? null : SectionHeader(child: header),
        footer: footer,
        children: children,
      ),
    );
  }
}
