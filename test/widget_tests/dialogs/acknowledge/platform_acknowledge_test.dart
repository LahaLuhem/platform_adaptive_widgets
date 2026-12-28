import 'dart:async';

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart'
    show DefaultMaterialLocalizations, MaterialLocalizations;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

const _title = 'Saved';
const _okLabel = 'Got it';

// Upstream has its OK in capitals.
const _spanishLocale = Locale('es');

void main() {
  final feature = BddFeature('showPlatformAcknowledge');

  Bdd(feature)
      .scenario('closes on its okLabel button, and only then completes its future')
      .runWidgets((tester) async {
        var isDone = false;
        final context = await pumpForContext(tester);

        unawaited(
          showPlatformAcknowledge(
            context: context,
            title: _title,
            okLabel: _okLabel,
          ).then((_) => isDone = true),
        );
        await pumpTransition(tester);
        check(isDone).isFalse;

        await tester.tap(find.text(_okLabel));
        await pumpTransition(tester);

        check(find.text(_title).evaluate()).isEmpty;
        check(isDone).isTrue;
      });

  // Turkish has a word of its own, so a hard-coded OK can't pass.
  Bdd(feature).scenario("labels its button in the app's language").runWidgets((tester) async {
    final context = await pumpForContext(tester, locale: const Locale('tr'));
    unawaited(showPlatformAcknowledge(context: context, title: _title));
    await pumpTransition(tester);

    check(find.text(MaterialLocalizations.of(context).okButtonLabel).evaluate()).isNotEmpty;
  });

  // Material always brings its own words.
  Bdd(feature)
      .scenario('labels its button OK in an app without translations')
      .runWidgets((tester) async {
        final context = await pumpForContext(tester);
        unawaited(showPlatformAcknowledge(context: context, title: _title));
        await pumpTransition(tester);

        final englishLabel = const DefaultMaterialLocalizations().okButtonLabel;
        check(find.text(englishLabel).evaluate()).isNotEmpty;
      }, variant: iosOnly);

  // Both looks read the same word.
  Bdd(feature)
      .scenario('writes its button in normal case, as M3 and the HIG ask')
      .runWidgets((tester) async {
        final context = await pumpForContext(tester, locale: _spanishLocale);
        unawaited(showPlatformAcknowledge(context: context, title: _title));
        await pumpTransition(tester);

        check(find.text('Aceptar').evaluate()).isNotEmpty;
      }, variant: androidOnly);

  final untilUpstream = BddFeature('showPlatformAcknowledge, until upstream');

  Bdd(untilUpstream)
      .scenario('material_ui has its Spanish OK in capitals')
      .runWidgets((tester) async {
        final context = await pumpForContext(tester, locale: _spanishLocale);
        final upstreamLabel = MaterialLocalizations.of(context).okButtonLabel;

        check(
          because:
              'Upstream has it in normal case now (https://github.com/flutter/flutter/issues/199514). If '
              'its other languages have too, show its word as it is.',
          upstreamLabel,
        ).equals(upstreamLabel.toUpperCase());
      }, variant: androidOnly);
}
