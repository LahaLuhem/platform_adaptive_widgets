import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// Runs [work] one tap at a time, and tells [builder] while it runs.
@internal
class const DebouncedWork({
  required final AsyncCallback work,
  required final Widget Function(VoidCallback onPressed, bool isRunning) builder,
  super.key,
}) extends StatefulWidget {
  @override
  State<DebouncedWork> createState() => _DebouncedWorkState();
}

class _DebouncedWorkState() extends State<DebouncedWork> {
  final _isRunningNotifier = ValueNotifier(false);

  @override
  void dispose() {
    _isRunningNotifier.dispose();

    super.dispose();
  }

  void _onPressed() {
    // Read at the tap, so a quick 2nd one is dropped before anything rebuilds.
    if (!_isRunningNotifier.value) unawaited(_run());
  }

  // Left uncaught, so a failure lands where an unawaited future's would.
  Future<void> _run() async {
    _isRunningNotifier.value = true;
    try {
      await widget.work();
    } finally {
      // The work may have closed the screen.
      if (mounted) _isRunningNotifier.value = false;
    }
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _isRunningNotifier,
    builder: (_, isRunning, _) => widget.builder(_onPressed, isRunning),
  );
}
