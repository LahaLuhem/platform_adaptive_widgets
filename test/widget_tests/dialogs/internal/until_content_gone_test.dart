// Named after what it tests, not after its content widget.
// ignore_for_file: prefer-match-file-name

import 'dart:async';

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';
import 'package:platform_adaptive_widgets/src/dialogs/internal/until_content_gone.dart';

import '../../../support/support.dart';

const _disposed = 'content disposed';

typedef _Open = Future<String?> Function(BuildContext context, WidgetBuilder builder);

// Each hands its content to the engine on its own, so each gets a row.
final _openFunctions = <String, _Open>{
  'openPlatformSheet': (context, builder) =>
      openPlatformSheet<String>(context: context, builder: builder),
  'openPlatformFullscreenDialog': (context, builder) => openPlatformFullscreenDialog<String>(
    context: context,
    appBarBuilder: (_) => const PlatformAppBar(),
    builder: builder,
  ),
  'openPlatformRawDialog': (context, builder) =>
      openPlatformRawDialog<String>(context: context, builder: builder),
  'openPlatformRawModalBottomSheet': (context, builder) =>
      openPlatformRawModalBottomSheet<String>(context: context, builder: builder),
};

final _showFunctions = <String, _Open>{
  'showPlatformSheet': (context, builder) =>
      showPlatformSheet<String>(context: context, builder: builder),
  'showPlatformFullscreenDialog': (context, builder) => showPlatformFullscreenDialog<String>(
    context: context,
    appBarBuilder: (_) => const PlatformAppBar(),
    builder: builder,
  ),
  'showPlatformRawDialog': (context, builder) =>
      showPlatformRawDialog<String>(context: context, builder: builder),
  'showPlatformRawModalBottomSheet': (context, builder) =>
      showPlatformRawModalBottomSheet<String>(context: context, builder: builder),
};

// The engine alone, around a plain page, since its branches are the same for every function and look.
Future<String?> _openPage(BuildContext context, WidgetBuilder builder) => untilContentGone<String>(
  builder,
  (builder) =>
      Navigator.of(context)
          .push(PageRouteBuilder(pageBuilder: (context, _, _) => builder(context))),
);

List<String> _openLogged(BuildContext context, _Open open) {
  final events = <String>[];
  unawaited(
    open(
      context,
      (_) => _Content(onDispose: () => events.add(_disposed)),
    ).then((value) => events.add('completed with $value')),
  );

  return events;
}

Future<List<String>> _openThenPop(WidgetTester tester, _Open open) async {
  final events = _openLogged(await pumpForContext(tester), open);
  await pumpTransition(tester);

  Navigator.of(tester.element(find.byType(_Content))).pop();
  await pumpTransition(tester);

  return events;
}

void main() {
  Bdd(BddFeature('openPlatformXxx future'))
      .scenario('completes once its content is gone')
      .runOutlineWidgets<_Open>(
        examples: _openFunctions,
        outline: (tester, open) async =>
            check(await _openThenPop(tester, open)).deepEquals([_disposed, 'completed with null']),
      );

  // Kept until the next major, since an app's own tests may read the result a frame after the pop.
  Bdd(BddFeature('showPlatformXxx future'))
      .scenario('completes at the pop, while its content is still up')
      .runOutlineWidgets<_Open>(
        examples: _showFunctions,
        outline: (tester, show) async =>
            check(await _openThenPop(tester, show)).deepEquals(['completed with null', _disposed]),
      );

  final engine = BddFeature('untilContentGone');

  // A removal hands its value to the pop's future, while the route's own completion comes back null.
  Bdd(engine).scenario("completes with a removal's value").runWidgets((tester) async {
    final events = _openLogged(await pumpForContext(tester), _openPage);
    await pumpTransition(tester);

    final contentContext = tester.element(find.byType(_Content));
    Navigator.of(contentContext).removeRoute(ModalRoute.of(contentContext)!, 'removed');
    await pumpTransition(tester);

    check(events).contains('completed with removed');
  }, variant: androidOnly);

  // Nothing pops, so the pop's future never completes.
  Bdd(engine).scenario('completes with null when the navigator goes').runWidgets((tester) async {
    final events = _openLogged(await pumpForContext(tester), _openPage);
    await pumpTransition(tester);

    await tester.pumpWidget(const SizedBox());

    check(events).contains('completed with null');
  }, variant: androidOnly);

  // The content never builds, so there's no dispose to wait for.
  Bdd(engine)
      .scenario('completes with the value of a pop before the first frame')
      .runWidgets((tester) async {
        final context = await pumpForContext(tester);
        final events = _openLogged(context, _openPage);

        Navigator.of(context).pop('early');
        await pumpTransition(tester);

        check(events).contains('completed with early');
      }, variant: androidOnly);
}

class const _Content({required final VoidCallback onDispose}) extends StatefulWidget {
  @override
  State<_Content> createState() => _ContentState();
}

class _ContentState() extends State<_Content> {
  @override
  void dispose() {
    widget.onDispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox(height: 200);
}
