// Named after what it tests, not after its content widget.
// ignore_for_file: prefer-match-file-name

import 'dart:async';

import 'package:bdd_framework/flutter_widget_test.dart' show Bdd, BddFeature;
import 'package:checks/checks.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

import '../../../support/support.dart';

const _disposed = 'content disposed';

typedef _Open = Future<String?> Function(BuildContext context, WidgetBuilder builder);

Future<String?> _openSheet(BuildContext context, WidgetBuilder builder) =>
    openPlatformSheet<String>(context: context, builder: builder);

// Each hands its content to the engine on its own, so each gets a row.
final _openers = <String, _Open>{
  'openPlatformSheet': _openSheet,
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

List<String> _openLogged(BuildContext context, {_Open open = _openSheet}) {
  final events = <String>[];
  unawaited(
    open(
      context,
      (_) => _Content(onDispose: () => events.add(_disposed)),
    ).then((value) => events.add('gone with $value')),
  );

  return events;
}

void main() {
  final feature = BddFeature('openPlatformXxx future');

  Bdd(feature)
      .scenario('completes once its content is gone, with what was popped')
      .runOutlineWidgets<_Open>(
        examples: _openers,
        outline: (tester, open) async {
          final events = _openLogged(await pumpForContext(tester), open: open);
          await pumpTransition(tester);

          Navigator.of(tester.element(find.byType(_Content))).pop('saved');
          await pumpTransition(tester);

          check(events).deepEquals([_disposed, 'gone with saved']);
        },
      );

  // A removal hands its value to the pop's future, while the route's own completion comes back null.
  Bdd(feature).scenario("completes with a removal's value").runWidgets((tester) async {
    final events = _openLogged(await pumpForContext(tester));
    await pumpTransition(tester);

    final contentContext = tester.element(find.byType(_Content));
    Navigator.of(contentContext).removeRoute(ModalRoute.of(contentContext)!, 'removed');
    await pumpTransition(tester);

    check(events).contains('gone with removed');
  });

  // Nothing pops, so the pop's future never completes.
  Bdd(feature).scenario('completes with null when the navigator goes').runWidgets((tester) async {
    final events = _openLogged(await pumpForContext(tester));
    await pumpTransition(tester);

    await tester.pumpWidget(const SizedBox());

    check(events).contains('gone with null');
  });

  // The content never builds, so there's no dispose to wait for.
  Bdd(feature)
      .scenario('completes with the value of a pop before the first frame')
      .runWidgets((tester) async {
        final context = await pumpForContext(tester);
        final events = _openLogged(context);

        Navigator.of(context).pop('early');
        await pumpTransition(tester);

        check(events).contains('gone with early');
      });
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
