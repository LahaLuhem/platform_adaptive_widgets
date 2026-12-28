import 'dart:async';

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show MaterialLocalizations;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

// Not English, so it can't pass by matching Material's own Close.
const _label = 'Schließen';

const _pageKey = Key('page');
const _page = Center(
  key: _pageKey,
  child: PlatformCloseButton(label: _label),
);

const _pageWithoutLabel = Center(key: _pageKey, child: PlatformCloseButton());

Future<String?> _open(BuildContext context, {Widget page = _page}) =>
    Navigator.of(context).push(PageRouteBuilder<String>(pageBuilder: (_, _, _) => page));

bool _isOpen() => find.byKey(_pageKey).evaluate().isNotEmpty;

void main() {
  final feature = BddFeature('PlatformCloseButton');

  Bdd(feature).scenario('closes the route it sits in, with no value').runWidgets((tester) async {
    final result = _open(await pumpForContext(tester));
    await pumpTransition(tester);
    check(_isOpen()).isTrue;

    await tester.tap(find.byType(PlatformCloseButton));
    await pumpTransition(tester);

    check(_isOpen()).isFalse;
    check(await result).isNull;
  });

  Bdd(feature).scenario("asks the route's PopScope before closing it").runWidgets((tester) async {
    var attempts = 0;
    unawaited(
      _open(
        await pumpForContext(tester),
        page: PopScope<String>(
          canPop: false,
          onPopInvokedWithResult: (_, _) => attempts++,
          child: _page,
        ),
      ),
    );
    await pumpTransition(tester);

    await tester.tap(find.byType(PlatformCloseButton));
    await pumpTransition(tester);

    check(_isOpen()).isTrue;
    check(attempts).equals(1);
  });

  Bdd(feature).scenario('names itself for screen readers').runWidgets((tester) async {
    unawaited(_open(await pumpForContext(tester)));
    await pumpTransition(tester);
    final name = switch (designLanguage) {
      .material => MaterialLocalizations.of(
        tester.element(find.byKey(_pageKey)),
      ).closeButtonTooltip,
      .cupertino => _label,
    };

    check(buttonsNamed(name).evaluate()).isNotEmpty;
  });

  // Material's CloseButton names itself either way.
  Bdd(feature)
      .scenario('names itself for screen readers without a label')
      .runWidgets((tester) async {
        unawaited(_open(await pumpForContext(tester), page: _pageWithoutLabel));
        await pumpTransition(tester);

        check(
          find.semantics.byPredicate((node) {
            final data = node.getSemanticsData();

            return data.flagsCollection.isButton && data.label.isNotEmpty;
          }).evaluate(),
        ).isNotEmpty;
      }, variant: iosOnly);

  // Turkish, so a hard-coded English Close can't pass. Material's CloseButton translates itself.
  Bdd(feature)
      .scenario("names itself in the app's language without a label")
      .runWidgets((tester) async {
        final context = await pumpForContext(tester, locale: const Locale('tr'));
        unawaited(_open(context, page: _pageWithoutLabel));
        await pumpTransition(tester);

        final translatedLabel = MaterialLocalizations.of(context).closeButtonLabel;
        check(buttonsNamed(translatedLabel).evaluate()).isNotEmpty;
      }, variant: iosOnly);
}
