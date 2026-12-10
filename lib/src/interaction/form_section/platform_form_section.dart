/// @docImport '/src/interaction/text_form_field/platform_text_form_field.dart';
/// @docImport '/src/painting/list_tile/platform_list_tile.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoColors, CupertinoFormSection;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show InputDecorationTheme, OutlineInputBorder, UnderlineInputBorder;

import '/src/foundation/platform_widget_base.dart';
import '/src/interaction/form_section/platform_form_section_data.dart';
import '/src/interaction/internal/field_decoration.dart';
import '/src/interaction/internal/form_section_scope.dart';
import '/src/interaction/internal/material_section.dart';
import '/src/interaction/internal/section_header.dart';

/// Groups a form's rows: an inset-grouped [CupertinoFormSection] on Cupertino, a headed column on
/// Material. A [PlatformTextFormField] inside draws as a row.
///
/// Known Flutter gap: on Cupertino, rows and sections keep iOS 14's spacing, a few points off SwiftUI's
/// ([flutter/flutter#198327](https://github.com/flutter/flutter/issues/198327)).
///
/// Guidelines: [M3 text fields](https://m3.material.io/components/text-fields/guidelines),
/// [HIG lists and tables](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/interaction/form_section/platform_form_section.dart#platform_form_section}
class const PlatformFormSection({
  /// Rows that pad themselves, like a [PlatformListTile]. Forwards to [CupertinoFormSection.children]
  /// on Cupertino.
  required final List<Widget> children,

  /// Names the group. Screen readers hear it as a heading.
  final Widget? header,

  /// Says more about the group, under its rows.
  final Widget? footer,

  /// Material's own settings.
  final MaterialFormSectionData materialFormSectionData = const MaterialFormSectionData(),

  /// Cupertino's own settings.
  final CupertinoFormSectionData cupertinoFormSectionData = const CupertinoFormSectionData(),
  super.widgetKey,
  super.key,
}) extends PlatformWidgetKeyedBase {
  /// Creates a section of form rows.
  this;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) {
    final header = this.header;
    final section = FormSectionScope(
      // A node each for the header, footer and rows, or the header gets read with whatever's beside it.
      child: Semantics(
        explicitChildNodes: true,
        child: MaterialSection(
          key: widgetKey,
          textInset: kFormSectionInset,
          header: header == null ? null : SectionHeader(child: header),
          footer: footer,
          rows: children,
        ),
      ),
    );
    final fieldVariant = materialFormSectionData.fieldVariant;
    if (fieldVariant == null) return section;
    final theme = InputDecorationTheme.of(context);
    final isAppOwned = switch (fieldVariant) {
      .filled => theme.filled,
      .outlined =>
        (!theme.filled && theme.border is OutlineInputBorder) || leavesVariantOpen(theme),
    };
    // Left alone, so the app's own radius and the like stay.
    if (isAppOwned) return section;

    return InputDecorationTheme(
      // Scoped like the app's own theme, so every field inside takes it.
      data: theme.copyWith(
        filled: fieldVariant == .filled,
        border: switch (fieldVariant) {
          .filled => const UnderlineInputBorder(),
          .outlined => const OutlineInputBorder(),
        },
      ),
      child: section,
    );
  }

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) {
    final header = this.header;

    return FormSectionScope(
      // As on Material.
      child: Semantics(
        explicitChildNodes: true,
        child: CupertinoFormSection.insetGrouped(
          key: widgetKey,
          header: header == null ? null : SectionHeader(child: header),
          footer: footer,
          // cupertino_ui's own default, since the parameter takes no null.
          backgroundColor:
              cupertinoFormSectionData.backgroundColor ?? CupertinoColors.systemGroupedBackground,
          // As cupertino_ui's list section does, so a pressed row keeps the card's round corners.
          clipBehavior: .hardEdge,
          children: children,
        ),
      ),
    );
  }
}
