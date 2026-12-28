import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/nullability_suffix.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/lib_src/lib_src.dart';
import 'readers/default_tracer.dart';

const _ownBool = "The package's own non-null bool, which upstream reads the same as its null.";
const _grayButton = "iOS's gray button for `.mediumNeutral`, cupertino_ui's own recipe.";
const _mediumButton =
    "Medium, the size UIKit and SwiftUI give a button, where upstream's is large "
    '(https://github.com/flutter/flutter/issues/196373).';
const _screenReaderDismiss =
    "Follows the barrier. Upstream's false leaves screen readers no way out.";
const _formFieldMenu =
    "The form widget keeps its builder private, so this hands over to its plain field's, the same menu.";

/// The package's own picks, which stay.
const _ownPicks = {
  'cupertino_picker_popup.dart: showCupertinoModalPopup.semanticsDismissible': _screenReaderDismiss,
  'cupertino_section.dart: CupertinoFormSection.insetGrouped.backgroundColor':
      "Clear, so the page shows around the card. Upstream's grey ends where the section does.",
  'platform_alert_dialog.dart: AlertDialog.actionsOverflowDirection':
      'Up, so a stack puts the confirming action on top as M3 asks.',
  'platform_alert_dialog.dart: AlertDialog.contentPadding':
      "M3's 24 around an untitled message, where upstream leaves 16 "
      '(https://github.com/flutter/flutter/issues/195096).',
  'platform_app_bar.dart: AppBar.leading':
      'A close button in a sheet, where upstream only gives a full-screen dialog one.',
  'platform_button.dart: CupertinoButton.color': _grayButton,
  'platform_button.dart: CupertinoButton.filled.color': _grayButton,
  'platform_button.dart: CupertinoButton.tinted.color': _grayButton,
  'platform_button.dart: CupertinoButton.sizeStyle': _mediumButton,
  'platform_button.dart: CupertinoButton.filled.sizeStyle': _mediumButton,
  'platform_button.dart: CupertinoButton.tinted.sizeStyle': _mediumButton,
  'platform_scaffold.dart: Scaffold.resizeToAvoidBottomInset': _ownBool,
  'platform_search_bar.dart: CupertinoSearchTextField.enabled': _ownBool,
  'platform_tab_scaffold.dart: Scaffold.resizeToAvoidBottomInset': _ownBool,
  'platform_text_field.dart: TextField.autocorrect': _ownBool,
  'platform_text_field.dart: TextField.enabled': _ownBool,
  'platform_text_form_field.dart: CupertinoTextFormFieldRow.contextMenuBuilder': _formFieldMenu,
  'platform_text_form_field.dart: CupertinoTextFormFieldRow.decoration':
      "Outside a section the row draws a plain bordered field, the look SwiftUI's text field takes "
      'there.',
  'platform_text_form_field.dart: CupertinoTextFormFieldRow.enabled': _ownBool,
  'platform_text_form_field.dart: TextFormField.autovalidateMode':
      "The package's own non-null mode, which upstream reads the same as its null.",
  'platform_text_form_field.dart: TextFormField.contextMenuBuilder': _formFieldMenu,
  'platform_text_form_field.dart: TextFormField.enabled': _ownBool,
};

void upstreamDefaultsGuard() {
  final listed = _ownPicks.keys.toSet();
  late final List<DefaultOffender> offenders;
  late final List<_RecordParameter> recordParameters;

  group('Upstream defaults guard', () {
    setUpAll(() async {
      final units = await analyzedLib;
      offenders = DefaultTracer.of(units).offenders();
      recordParameters = _recordParameters(units);
    });

    test('a field left out sends what the plain upstream widget defaults to, or is listed', () {
      check(
        because:
            "Send upstream's own default (APPENDIX.md#left-out-fields), or list the row here with "
            'its reason.',
        offenders
            .where((offender) => !listed.contains(offender.row))
            .map((offender) => offender.description),
      ).isEmpty;
    });

    test('every listed row still differs from upstream', () {
      check(
        because: 'Take a fixed row off the list, or it hides the next drift there.',
        listed.difference(offenders.map((offender) => offender.row).toSet()),
      ).isEmpty;
    });

    test('a record left out is its empty record, never null', () {
      check(
        because: 'Found no parameter that takes a record, so the check below passes on nothing.',
        recordParameters,
      ).isNotEmpty;
      check(
        because:
            'Default the record to its `const` empty one, or a left-out record and a left-out '
            'field send different things (APPENDIX.md#left-out-fields).',
        recordParameters
            .where((parameter) => !_isEmptyWhenLeftOut(parameter))
            .map((parameter) => '${parameter.location}: ${parameter.node.name?.lexeme}'),
      ).isEmpty;
    });
  });
}

typedef _RecordParameter = ({String location, FormalParameter node, InterfaceType type});

/// Every parameter that takes one of the package's records.
List<_RecordParameter> _recordParameters(List<ResolvedUnitResult> units) => units
    .expand(
      (unit) => nodesUnder(unit.unit).whereType<FormalParameter>().map(
        (node) => switch (node.declaredFragment?.element.type) {
          final InterfaceType type when isLookRecord(type) => (
            location: pathLine(
              unit.path,
              unit.lineInfo,
              node.firstTokenAfterCommentAndMetadata.offset,
            ),
            node: node,
            type: type,
          ),
          _ => null,
        },
      ),
    )
    .nonNulls
    .toList(growable: false);

/// Whether [parameter] is never null, and is its record's empty one when left out.
bool _isEmptyWhenLeftOut(_RecordParameter parameter) =>
    parameter.type.nullabilitySuffix == NullabilitySuffix.none &&
    switch (parameter.node.defaultClause?.value) {
      null => parameter.node.isRequired,
      InstanceCreationExpression(:final constructorName, :final argumentList) =>
        constructorName.type.element == parameter.type.element &&
            constructorName.name == null &&
            argumentList.arguments.isEmpty,
      _ => false,
    };
