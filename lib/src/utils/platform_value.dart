import 'package:flutter/foundation.dart';

import '/src/utils/design_language.dart';
import '/src/utils/internal/deprecation_messages.dart';

/// [material] or [cupertino], whichever [designLanguage] picks.
///
/// {@template platform_adaptive_widgets.both_arms_deprecated}
/// Both arms exist before the pick, so release builds keep whatever the losing one builds
/// ([measured](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/costs.md#both-looks-in-one-call)).
/// A `switch (designLanguage)` drops it
/// ([how](https://github.com/LahaLuhem/platform_adaptive_widgets/blob/master/doc/design_language.md)).
/// {@endtemplate}
@Deprecated(kUseSwitchMessage)
T platformValue<T extends Object>({required T material, required T cupertino}) =>
    _valueProvider(material: material, cupertino: cupertino);

/// [platformValue] where either side may be `null`.
///
/// {@macro platform_adaptive_widgets.both_arms_deprecated}
@Deprecated(kUseSwitchMessage)
T? platformValueNullable<T extends Object>({T? material, T? cupertino}) =>
    _valueProviderNullable(material: material, cupertino: cupertino);

/// [material] or [cupertino] by [designLanguage], calling only the getter that wins.
///
/// {@macro platform_adaptive_widgets.both_arms_deprecated}
@Deprecated(kUseSwitchMessage)
T platformLazyValue<T extends Object>({
  required ValueGetter<T> material,
  required ValueGetter<T> cupertino,
}) => _valueProvider(material: material, cupertino: cupertino).call();

/// [platformLazyValue] where either getter may be `null`.
///
/// {@macro platform_adaptive_widgets.both_arms_deprecated}
@Deprecated(kUseSwitchMessage)
T? platformLazyNullable<T extends Object>({ValueGetter<T>? material, ValueGetter<T>? cupertino}) =>
    _valueProviderNullable(material: material, cupertino: cupertino)?.call();

T _valueProvider<T extends Object>({required T material, required T cupertino}) =>
    switch (designLanguage) {
      .material => material,
      .cupertino => cupertino,
    };

T? _valueProviderNullable<T extends Object>({T? material, T? cupertino}) =>
    switch (designLanguage) {
      .material => material,
      .cupertino => cupertino,
    };
