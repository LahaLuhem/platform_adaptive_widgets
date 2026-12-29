import 'package:checks/checks.dart';
import 'package:collection/collection.dart' show IterableExtension;
import 'package:flutter_test/flutter_test.dart';

import '../support/lib_src/lib_src.dart';
import 'readers/settings_reader.dart';

/// Settings one look has no use for, and why.
const _oneLook = {'PlatformCloseButton.label, on material': "Material's names itself."};

/// Upstream parameters that don't get the setting of their name, and why.
const _notPassedOn = {
  'cupertino_picker_popup.dart: CupertinoDatePicker.backgroundColor':
      "The popup paints it. The wheel's stops short of its sides "
      '(https://github.com/flutter/flutter/issues/199245).',
  'platform_button.dart: IconButton.onLongPress': "Material's tooltip takes the long press.",
};

void lostSettingsGuard() {
  late final SettingsReader settingsReader;

  group('Lost settings guard', () {
    setUpAll(() async => settingsReader = SettingsReader(await analyzedLibSrc));

    test('every setting is read somewhere', () {
      check(
        because: 'Found no setting at all, so the check below passes on nothing.',
        settingsReader.settings,
      ).isNotEmpty;
      check(
        because: 'Nothing takes what the caller sets. Pass it on, or remove it.',
        settingsReader.settings.whereNot(settingsReader.isRead).map(settingLabelOf),
      ).isEmpty;
    });

    test('each look reads every setting it can be given', () {
      _checkListed(
        settingsReader.unreadByLook(),
        listed: _oneLook,
        because:
            'This look drops what the caller sets. Pass it on here too, or move it to the other '
            "look's record (APPENDIX.md#field-classification).",
      );
    });

    test('an upstream parameter gets the setting of its name', () {
      _checkListed(
        settingsReader.notPassedOn(),
        listed: _notPassedOn,
        because: 'Pass the setting on, or list the row with its reason.',
      );
    });
  });
}

void _checkListed(
  List<SettingFinding> findings, {
  required Map<String, String> listed,
  required String because,
}) {
  check(
    because: because,
    findings
        .whereNot((finding) => listed.containsKey(finding.row))
        .map((finding) => '${finding.location}: ${finding.row}'),
  ).isEmpty;
  check(
    because: 'Take a fixed row off the list, or it hides the next one lost there.',
    listed.keys.toSet().difference(findings.map((finding) => finding.row).toSet()),
  ).isEmpty;
}
