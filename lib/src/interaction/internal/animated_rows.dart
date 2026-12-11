import 'dart:async';

import 'package:diffutil_dart/diffutil.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/src/utils/internal/less_motion.dart';

/// Moves the rows that come and go between builds with [motion], keeping a leaving one until it's
/// out. Rows match across builds the way Flutter matches widgets, by type and key.
@internal
final class const AnimatedRows({
  required final List<Widget> rows,
  required final RowMotion motion,
  required final Widget Function(List<Widget> rows) builder,
  super.key,
}) extends StatefulWidget {
  @override
  State<AnimatedRows> createState() => _AnimatedRowsState();
}

/// How a row comes in and goes out.
@internal
abstract interface class RowMotion {
  /// Draws [row] at [animation], from 0 gone to 1 all the way in.
  Widget transition(Animation<double> animation, Widget row);

  /// Runs [controller] to 1 for a row coming in, or to 0 for one going out.
  TickerFuture run(AnimationController controller, {required bool isComingIn});
}

final class _Row(var Widget widget) {
  AnimationController? controller;
  var isLeaving = false;
}

class _AnimatedRowsState() extends State<AnimatedRows> with TickerProviderStateMixin {
  late final _rows = [for (final row in widget.rows) _Row(row)];

  @override
  void didUpdateWidget(AnimatedRows oldWidget) {
    super.didUpdateWidget(oldWidget);

    calculateListDiff<Widget>(
      oldWidget.rows,
      widget.rows,
      detectMoves: false,
      equalityChecker: Widget.canUpdate,
    ).getUpdatesWithData().forEach((update) {
      switch (update) {
        case DataInsert(:final position, :final data):
          _comeIn(position, data);
        case DataRemove(:final position):
          _goOut(position);
        // A kept row takes its new widget below.
        case DataChange() || DataMove():
          break;
      }
    });
    _rows
        .where((row) => !row.isLeaving)
        .indexed
        .forEach((shown) => shown.$2.widget = widget.rows[shown.$1]);
  }

  @override
  void dispose() {
    for (final row in _rows) {
      row.controller?.dispose();
    }

    super.dispose();
  }

  /// Where the shown row at [position] sits in [_rows], leaving ones included, or the end for one
  /// past the last.
  int _indexOfShown(int position) =>
      _rows.indexed.where((entry) => !entry.$2.isLeaving).elementAtOrNull(position)?.$1 ??
      _rows.length;

  void _comeIn(int position, Widget widget) {
    final index = _indexOfShown(position);
    // One on its way out from that spot comes back from where it is, rather than as a copy.
    final returning = _rows.reversed
        .skip(_rows.length - index)
        .takeWhile((row) => row.isLeaving)
        .where((row) => Widget.canUpdate(row.widget, widget))
        .firstOrNull;
    final row = returning ?? _Row(widget);
    if (returning == null) _rows.insert(index, row);
    row.isLeaving = false;
    _run(row, isComingIn: true);
  }

  void _goOut(int position) =>
      _run(_rows[_indexOfShown(position)]..isLeaving = true, isComingIn: false);

  void _run(_Row row, {required bool isComingIn}) {
    if (asksForLessMotion) {
      if (isComingIn) {
        row.controller?.value = 1;
      } else {
        _remove(row);
      }

      return;
    }
    final controller = row.controller ??= AnimationController(
      vsync: this,
      value: isComingIn ? 0 : 1,
    );
    final running = widget.motion.run(controller, isComingIn: isComingIn);
    // A run that's stopped or disposed never completes, so a row brought back on its way out stays.
    unawaited(isComingIn ? running : running.then((_) => setState(() => _remove(row))));
  }

  void _remove(_Row row) {
    _rows.remove(row);
    row.controller?.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder([
    for (final row in _rows)
      KeyedSubtree(
        // Its own key, so a row keeps its state as others come and go around it.
        key: ObjectKey(row),
        child: widget.motion.transition(row.controller ?? kAlwaysCompleteAnimation, row.widget),
      ),
  ]);
}
