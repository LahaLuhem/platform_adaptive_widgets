/// @docImport 'package:cupertino_ui/cupertino_ui.dart';
///
/// @docImport '/src/interaction/action_tile/platform_action_tile.dart';
/// @docImport '/src/interaction/text_form_field/platform_text_form_field.dart';
/// @docImport '/src/layout/scaffold/platform_scaffold_data.dart';
/// @docImport '/src/painting/list_tile/platform_list_tile.dart';
library;

import 'package:flutter/foundation.dart';
import 'package:flutter/physics.dart' show SpringSimulation;
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show InputDecorationTheme, OutlineInputBorder, Springs, UnderlineInputBorder;

import '/src/foundation/platform_widget_base.dart';
import '/src/interaction/form_section/platform_form_section_data.dart';
import '/src/interaction/internal/animated_rows.dart';
import '/src/interaction/internal/cupertino_section.dart';
import '/src/interaction/internal/field_decoration.dart';
import '/src/interaction/internal/form_section_scope.dart';
import '/src/interaction/internal/material_section.dart';
import '/src/interaction/internal/section_header.dart';

/// Groups a form's rows: an inset-grouped [CupertinoFormSection] on Cupertino, a headed column on
/// Material. A [PlatformTextFormField] inside draws as a row. A row that does something, like Delete Contact,
/// is a [PlatformActionTile].
///
/// Rows that come and go fade on Cupertino, and grow and fade on Material, unless the device asks for less
/// motion. Key one that comes before others of its type, so each keeps its state.
///
/// On Cupertino the page shows around the card. For white cards on grey, like iOS Settings, colour the page
/// with [CupertinoColors.systemGroupedBackground]: one page through [CupertinoScaffoldData.backgroundColor],
/// or all of them through [CupertinoThemeData.scaffoldBackgroundColor].
///
/// Known Flutter gap: on Cupertino, rows and sections keep iOS 14's spacing, a few points off SwiftUI's
/// ([flutter/flutter#198327](https://github.com/flutter/flutter/issues/198327)).
///
/// Known Flutter gap: on Cupertino, a row fades without its card and separator, which iOS fades too
/// ([flutter/flutter#198465](https://github.com/flutter/flutter/issues/198465)).
///
/// Guidelines: [M3 text fields](https://m3.material.io/components/text-fields/guidelines),
/// [M3 motion](https://m3.material.io/styles/motion/overview/how-it-works),
/// [HIG lists and tables](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables#Best-practices).
///
/// Example:
/// {@example /example/lib/snippets/interaction/form_section/platform_form_section_snippet.dart#platform_form_section}
class const PlatformFormSection({
  /// Rows that pad themselves, like a [PlatformListTile]. At least 1.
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
  static const _kNoRowsMessage = 'Pass at least 1 row, or leave the section out.';

  /// Creates a section of form rows.
  this;

  @override
  @protected
  @visibleForOverriding
  Widget buildMaterial(BuildContext context) {
    assert(children.isNotEmpty, _kNoRowsMessage);

    final header = this.header;
    final formSectionScope = FormSectionScope(
      // Or the header gets read with whatever's beside it.
      child: Semantics(
        explicitChildNodes: true,
        child: AnimatedRows(
          rows: children,
          motion: const _MaterialRowMotion(),
          builder: (rows) => MaterialSection(
            key: widgetKey,
            textInset: kFormSectionInset,
            header: header == null ? null : SectionHeader(child: header),
            footer: footer,
            rows: rows,
          ),
        ),
      ),
    );
    final fieldVariant = materialFormSectionData.fieldVariant;
    if (fieldVariant == null) return formSectionScope;

    final inputDecorationThemeData = InputDecorationTheme.of(context);
    final isAppOwned = switch (fieldVariant) {
      .filled => inputDecorationThemeData.filled,
      .outlined =>
        (!inputDecorationThemeData.filled &&
                inputDecorationThemeData.border is OutlineInputBorder) ||
            leavesVariantOpen(inputDecorationThemeData),
    };
    // Left alone, so the app's own radius and the like stay.
    if (isAppOwned) return formSectionScope;

    return InputDecorationTheme(
      // Scoped like the app's own theme, so every field inside takes it.
      data: inputDecorationThemeData.copyWith(
        filled: fieldVariant == .filled,
        border: switch (fieldVariant) {
          .filled => const UnderlineInputBorder(),
          .outlined => const OutlineInputBorder(),
        },
      ),
      child: formSectionScope,
    );
  }

  @override
  @protected
  @visibleForOverriding
  Widget buildCupertino(BuildContext context) {
    assert(children.isNotEmpty, _kNoRowsMessage);

    final header = this.header;

    return FormSectionScope(
      // As on Material.
      child: Semantics(
        explicitChildNodes: true,
        child: AnimatedRows(
          rows: children,
          motion: const _CupertinoRowMotion(),
          builder: (rows) => CupertinoSection(
            key: widgetKey,
            header: header == null ? null : SectionHeader(child: header),
            footer: footer,
            cardColor: cupertinoFormSectionData.cardColor,
            backgroundColor: cupertinoFormSectionData.backgroundColor,
            rows: rows,
          ),
        ),
      ),
    );
  }
}

/// SwiftUI's `Form` on iOS 18.5: a row fades in and out in place, at full height.
final class const _CupertinoRowMotion() implements RowMotion {
  // As measured. The curve is our guess, since only its slow ends showed.
  static const _duration = Duration(milliseconds: 250);

  @override
  int get tracks => 1;

  @override
  Widget transition(List<Animation<double>> animations, Widget rowWidget) =>
      FadeTransition(opacity: animations.single, child: rowWidget);

  @override
  Future<void> run(List<AnimationController> controllers, {required bool isComingIn}) {
    // On the controller, so a row turned back halfway takes half the time.
    final controller = controllers.single..duration = _duration;

    return isComingIn
        ? controller.animateTo(1, curve: Curves.easeInOut)
        : controller.animateBack(0, curve: Curves.easeInOut);
  }
}

/// What a Material row moves, each on M3's standard spring for its kind.
enum _MaterialTrack {
  size(Springs.standardDefaultSpatial),
  opacity(Springs.standardDefaultEffects);

  new(this.spring);

  final SpringDescription spring;
}

/// Compose's `AnimatedVisibility` in a column: a row fades in as it grows from under the one above.
final class const _MaterialRowMotion() implements RowMotion {
  // Compose stops within Spring.DefaultDisplacementThreshold, whatever the speed.
  static const _tolerance = Tolerance(distance: 0.01, velocity: .infinity);

  @override
  int get tracks => _MaterialTrack.values.length;

  @override
  Widget transition(List<Animation<double>> animations, Widget rowWidget) {
    final size = animations[_MaterialTrack.size.index];

    return AnimatedBuilder(
      animation: size,
      child: FadeTransition(
        opacity: animations[_MaterialTrack.opacity.index],
        // The section stretches its rows, which Align would undo.
        child: SizedBox(width: .infinity, child: rowWidget),
      ),
      builder: (context, transitionedRowWidget) => ClipRect(
        // Only while part hidden, so a settled row's floated label, past its top, still shows.
        clipBehavior: size.value < 1 ? .hardEdge : .none,
        child: Align(
          // Compose expands from the bottom edge and shrinks towards it.
          alignment: .bottomCenter,
          heightFactor: size.value,
          child: transitionedRowWidget,
        ),
      ),
    );
  }

  @override
  Future<void> run(List<AnimationController> controllers, {required bool isComingIn}) =>
      Future.wait(
        _MaterialTrack.values.map((track) {
          final controller = controllers[track.index];
          final simulation = SpringSimulation(
            track.spring,
            controller.value,
            isComingIn ? 1 : 0,
            controller.velocity,
            // Compose lands on the target, and a row short of it would keep its clip.
            snapToEnd: true,
            tolerance: _tolerance,
          );

          return isComingIn
              ? controller.animateWith(simulation)
              : controller.animateBackWith(simulation);
        }),
      );
}
