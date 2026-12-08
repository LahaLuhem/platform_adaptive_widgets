import 'package:bdd_framework/bdd_framework.dart';
import 'package:checks/checks.dart';
import 'package:flutter/foundation.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../support/on_platform.dart';

void main() {
  final designLanguageFeature = BddFeature('Design language');

  const platformKey = 'platform';
  const lookKey = 'look';

  // Spelled out, not read off the package, so a wrong mapping can't pass.
  Bdd(designLanguageFeature)
      .scenario('Apple platforms get Cupertino, the rest Material')
      .given('the app runs on <$platformKey>')
      .when('a widget picks its look')
      .then('it draws <$lookKey>')
      .example(val(platformKey, TargetPlatform.iOS), val(lookKey, DesignLanguage.cupertino))
      .example(val(platformKey, TargetPlatform.macOS), val(lookKey, DesignLanguage.cupertino))
      .example(val(platformKey, TargetPlatform.android), val(lookKey, DesignLanguage.material))
      .example(val(platformKey, TargetPlatform.fuchsia), val(lookKey, DesignLanguage.material))
      .example(val(platformKey, TargetPlatform.linux), val(lookKey, DesignLanguage.material))
      .example(val(platformKey, TargetPlatform.windows), val(lookKey, DesignLanguage.material))
      .run(
        (context) => onPlatform(
          context.example.val(platformKey) as TargetPlatform,
          () => check(designLanguage).equals(context.example.val(lookKey) as DesignLanguage),
        ),
      );

  const isMaterialKey = 'isMaterial';
  const isCupertinoKey = 'isCupertino';

  Bdd(designLanguageFeature)
      .scenario('Only the look the app draws answers yes')
      .given('the app runs on <$platformKey>')
      .when('code asks which look it draws')
      .then('isMaterial is <$isMaterialKey> and isCupertino is <$isCupertinoKey>')
      .example(
        val(platformKey, TargetPlatform.iOS),
        val(isMaterialKey, false),
        val(isCupertinoKey, true),
      )
      .example(
        val(platformKey, TargetPlatform.android),
        val(isMaterialKey, true),
        val(isCupertinoKey, false),
      )
      .run(
        (context) => onPlatform(context.example.val(platformKey) as TargetPlatform, () {
          check(isMaterial).equals(context.example.val(isMaterialKey) as bool);
          check(isCupertino).equals(context.example.val(isCupertinoKey) as bool);
        }),
      );
}
