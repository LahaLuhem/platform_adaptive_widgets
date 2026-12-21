import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoSearchTextField;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

/// An iOS-only keyboard setting: where it's set, and how to read it off the field built.
typedef _KeyboardSetting = ({
  PlatformSearchBar bar,
  Object? Function(CupertinoSearchTextField built) read,
  Object expected,
});

void main() {
  final feature = BddFeature('PlatformSearchBar');

  Bdd(feature)
      .scenario('hands its field an iOS-only keyboard setting from its record or the flat one')
      .runOutlineWidgets<_KeyboardSetting>(
        examples: {
          'smart dashes': (
            bar: const PlatformSearchBar(
              onChanged: noopValue,
              cupertinoSearchBarData: CupertinoSearchBarData(smartDashesType: .disabled),
            ),
            read: (built) => built.smartDashesType,
            expected: SmartDashesType.disabled,
          ),
          'smart dashes, flat': (
            bar: const PlatformSearchBar(onChanged: noopValue, smartDashesType: .disabled),
            read: (built) => built.smartDashesType,
            expected: SmartDashesType.disabled,
          ),
          'smart quotes': (
            bar: const PlatformSearchBar(
              onChanged: noopValue,
              cupertinoSearchBarData: CupertinoSearchBarData(smartQuotesType: .disabled),
            ),
            read: (built) => built.smartQuotesType,
            expected: SmartQuotesType.disabled,
          ),
          'smart quotes, flat': (
            bar: const PlatformSearchBar(onChanged: noopValue, smartQuotesType: .disabled),
            read: (built) => built.smartQuotesType,
            expected: SmartQuotesType.disabled,
          ),
        },
        outline: (tester, setting) async {
          await pumpInPlatformScaffold(tester, setting.bar);

          check(setting.read(tester.widget(find.byType(CupertinoSearchTextField))))
              .equals(setting.expected);
        },
        variant: iosOnly,
      );
}
