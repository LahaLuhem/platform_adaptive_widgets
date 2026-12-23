@TestOn('vm')
library;

import 'dart:async';

import 'package:analyzer/dart/ast/ast.dart';
import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoNavigationBar;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart' show AppBar;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../support/lib_src.dart';
import '../support/support.dart';

const _bodyKey = Key('body');
const _homeKey = Key('home');
const _barKey = Key('bar');
const _body = SizedBox.expand(key: _bodyKey);
const _pinnedButton = PlatformBottomActions(
  primaryAction: PlatformBottomAction(label: 'Continue', onPressed: noop),
  child: SizedBox(),
);
const _phone = Size(390, 844);
const _statusBarHeight = 47.0;
const _homeIndicatorHeight = 34.0;

typedef _Open = Future<void> Function(
  WidgetTester tester, {
  required bool useSafeArea,
  required Widget body,
});

const _pageBar = PlatformAppBar(title: Text('Title'));

PlatformAppBarData _bar(BuildContext _) => _pageBar;

// A phone with a status bar and a home indicator, so the body has an inset to keep clear of at each end.
Future<void> _pumpPhone(WidgetTester tester, Widget home) {
  final view = tester.view;
  view.physicalSize = _phone * view.devicePixelRatio;
  view.padding = FakeViewPadding(
    top: _statusBarHeight * view.devicePixelRatio,
    bottom: _homeIndicatorHeight * view.devicePixelRatio,
  );
  addTearDown(view.reset);

  return pumpPlatformWidget(tester, home);
}

Future<void> _openOver(WidgetTester tester, void Function(BuildContext context) open) async {
  await _pumpPhone(tester, const SizedBox(key: _homeKey));
  open(tester.element(find.byKey(_homeKey)));
}

// Each entry point taking useSafeArea. The deprecated show* ones hand it to the same body as these.
final _entryPoints = <String, _Open>{
  'PlatformScaffold': (tester, {required useSafeArea, required body}) => _pumpPhone(
    tester,
    PlatformScaffold(appBarData: _pageBar, useSafeArea: useSafeArea, body: body),
  ),
  'openPlatformSheet': (tester, {required useSafeArea, required body}) => _openOver(
    tester,
    (context) => unawaited(
      openPlatformSheet<void>(
        context: context,
        appBarBuilder: _bar,
        useSafeArea: useSafeArea,
        builder: (_) => body,
      ),
    ),
  ),
  'openPlatformFullscreenDialog': (tester, {required useSafeArea, required body}) => _openOver(
    tester,
    (context) => unawaited(
      openPlatformFullscreenDialog<void>(
        context: context,
        appBarBuilder: _bar,
        useSafeArea: useSafeArea,
        builder: (_) => body,
      ),
    ),
  ),
};

Future<({Rect body, Rect bar})> _rectsAfter(
  WidgetTester tester,
  _Open open, {
  bool useSafeArea = kDefaultUseSafeArea,
}) async {
  await open(tester, useSafeArea: useSafeArea, body: _body);
  await pumpTransition(tester);

  return (
    body: tester.getRect(find.byKey(_bodyKey)),
    bar: tester.getRect(
      find.byType(switch (designLanguage) {
        .material => AppBar,
        .cupertino => CupertinoNavigationBar,
      }).last,
    ),
  );
}

// A useSafeArea that defaults to kDefaultUseSafeArea, the body's own flag, not a route's.
bool _takesSafeArea(CompilationUnitMember declaration) =>
    switch (declaration) {
      FunctionDeclaration(:final functionExpression) => functionExpression.parameters?.parameters,
      ClassDeclaration(namePart: PrimaryConstructorDeclaration(:final formalParameters)) =>
        formalParameters.parameters,
      _ => null,
    }?.any(
      (parameter) =>
          parameter.name?.lexeme == 'useSafeArea' &&
          parameter.defaultClause?.value.toSource() == 'kDefaultUseSafeArea',
    ) ??
    false;

String _nameOf(CompilationUnitMember declaration) => switch (declaration) {
  ClassDeclaration(:final namePart) => namePart.typeName.lexeme,
  FunctionDeclaration(:final name) => name.lexeme,
  _ => declaration.toSource(),
};

void main() {
  final feature = BddFeature('useSafeArea');

  Bdd(feature)
      .scenario('keeps the body clear of the home indicator')
      .runOutlineWidgets<_Open>(
        examples: _entryPoints,
        outline: (tester, open) async {
          final rects = await _rectsAfter(tester, open, useSafeArea: true);

          check(rects.body.bottom).isLessOrEqual(_phone.height - _homeIndicatorHeight);
        },
      );

  // Material's scaffold lays the body out below its bar by itself.
  Bdd(feature)
      .scenario('keeps the body clear of the bar on iOS')
      .runOutlineWidgets<_Open>(
        examples: _entryPoints,
        outline: (tester, open) async {
          final rects = await _rectsAfter(tester, open, useSafeArea: true);

          check(rects.body.top).isGreaterOrEqual(rects.bar.bottom);
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario('leaves the body down to the bottom edge without it, so a list can scroll under it')
      .runOutlineWidgets<_Open>(
        examples: _entryPoints,
        outline: (tester, open) async {
          final rects = await _rectsAfter(tester, open);

          check(rects.body.bottom).equals(_phone.height);
        },
      );

  Bdd(feature)
      .scenario('leaves the body under the bar without it on iOS')
      .runOutlineWidgets<_Open>(
        examples: _entryPoints,
        outline: (tester, open) async {
          final rects = await _rectsAfter(tester, open);

          check(rects.body.top).isLessThan(rects.bar.bottom);
        },
        variant: iosOnly,
      );

  Bdd(feature)
      .scenario('leaves pinned buttons where they are without it')
      .runOutlineWidgets<_Open>(
        examples: _entryPoints,
        outline: (tester, open) async {
          Future<Rect> button({required bool useSafeArea}) async {
            await tester.pumpWidget(const SizedBox());
            await open(tester, useSafeArea: useSafeArea, body: _pinnedButton);
            await pumpTransition(tester);

            return tester.getRect(find.byType(PlatformButton));
          }

          final withoutIt = await button(useSafeArea: false);

          check(await button(useSafeArea: true)).equals(withoutIt);
        },
      );

  Bdd(feature)
      .scenario("keeps a nested page's pinned buttons off a bar below that page")
      .runWidgets((tester) async {
        await _pumpPhone(
          tester,
          const PlatformScaffold(
            useSafeArea: true,
            body: Column(
              children: [
                Expanded(child: PlatformScaffold(body: _pinnedButton)),
                SizedBox(key: _barKey, height: 50),
              ],
            ),
          ),
        );

        check(tester.getRect(find.byType(PlatformButton)).bottom)
            .isLessThan(tester.getRect(find.byKey(_barKey)).top);
      });

  test('covers every entry point that takes useSafeArea', () {
    final entryPoints = parsedLibSrc
        .expand((unit) => unit.ast.declarations.where(unit.barrelExports))
        .where(_takesSafeArea)
        .where((declaration) => !declaration.metadata.any((tag) => tag.name.name == 'Deprecated'))
        .map(_nameOf);

    check(
      because: 'An entry point taking useSafeArea needs a row here.',
      entryPoints,
    ).unorderedEquals(_entryPoints.keys);
  });
}
