import 'dart:async';

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

const _sharedText = 'Shared';

typedef _Show = Future<void> Function(
  BuildContext context, {
  WidgetBuilder? builder,
  WidgetBuilder? materialBuilder,
  WidgetBuilder? cupertinoBuilder,
});

// Every function taking the builder trio shares one guard, so they share one examples table. The
// deprecated show* ones call it the same way.
final _entryPoints = <String, _Show>{
  'openPlatformRawDialog': (context, {builder, materialBuilder, cupertinoBuilder}) =>
      openPlatformRawDialog<void>(
        context: context,
        builder: builder,
        materialBuilder: materialBuilder,
        cupertinoBuilder: cupertinoBuilder,
      ),
  'openPlatformRawModalBottomSheet': (context, {builder, materialBuilder, cupertinoBuilder}) =>
      openPlatformRawModalBottomSheet<void>(
        context: context,
        builder: builder,
        materialBuilder: materialBuilder,
        cupertinoBuilder: cupertinoBuilder,
      ),
};

void main() {
  // The assert runs before the look is picked, so once is enough.
  final feature = BddFeature('Builder invariant');

  Bdd(feature)
      .scenario('refuses no builder at all')
      .runOutlineWidgets<_Show>(
        examples: _entryPoints,
        outline: (tester, show) async {
          final context = await pumpForContext(tester);

          check(() => show(context)).throws<AssertionError>();
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario('refuses one platform builder alone')
      .runOutlineWidgets<_Show>(
        examples: _entryPoints,
        outline: (tester, show) async {
          final context = await pumpForContext(tester);

          check(
            because: 'Material',
            () => show(context, materialBuilder: (_) => const SizedBox()),
          ).throws<AssertionError>();
          check(
            because: 'Cupertino',
            () => show(context, cupertinoBuilder: (_) => const SizedBox()),
          ).throws<AssertionError>();
        },
        variant: androidOnly,
      );

  Bdd(feature)
      .scenario('refuses a shared builder next to a platform one')
      .runOutlineWidgets<_Show>(
        examples: _entryPoints,
        outline: (tester, show) async {
          final context = await pumpForContext(tester);

          check(
            because: 'Material',
            () => show(
              context,
              builder: (_) => const SizedBox(),
              materialBuilder: (_) => const SizedBox(),
            ),
          ).throws<AssertionError>();
          check(
            because: 'Cupertino',
            () => show(
              context,
              builder: (_) => const SizedBox(),
              cupertinoBuilder: (_) => const SizedBox(),
            ),
          ).throws<AssertionError>();
        },
        variant: androidOnly,
      );

  // The refusals above all pass on an assert that refuses every call.
  Bdd(feature)
      .scenario("shows a shared builder, or its own platform's")
      .runOutlineWidgets<_Show>(
        examples: _entryPoints,
        outline: (tester, show) async {
          final context = await pumpForContext(tester);

          unawaited(show(context, builder: (_) => const Text(_sharedText)));
          await pumpTransition(tester);
          check(find.text(_sharedText).evaluate()).isNotEmpty;

          unawaited(
            show(
              context,
              materialBuilder: (_) => Text(DesignLanguage.material.name),
              cupertinoBuilder: (_) => Text(DesignLanguage.cupertino.name),
            ),
          );
          await pumpTransition(tester);
          check(find.text(designLanguage.name).evaluate()).isNotEmpty;
        },
      );
}
