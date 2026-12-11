import 'dart:async';

import 'package:diffutil_dart/diffutil.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

import '/src/utils/internal/less_motion.dart';

/// Animates rows that come and go with [motion], keeping a leaving one until it's out. Rows match as
/// Flutter's children do, by type and key.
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
  /// Draws [row] at [animation], 0 gone and 1 in.
  Widget transition(Animation<double> animation, Widget row);

  /// Runs [controller] to 1 coming in, 0 going out.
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

    final oldRows = oldWidget.rows;
    final rows = widget.rows;
    // Ends first, as Flutter matches children. The diff alone pairs unkeyed rows from the end, which
    // hands a row's state to a newcomer after it.
    var start = 0;
    while (start < oldRows.length &&
        start < rows.length &&
        Widget.canUpdate(oldRows[start], rows[start])) {
      start++;
    }
    var oldEnd = oldRows.length;
    var end = rows.length;
    while (oldEnd > start && end > start && Widget.canUpdate(oldRows[oldEnd - 1], rows[end - 1])) {
      oldEnd--;
      end--;
    }
    calculateListDiff<Widget>(
      oldRows.sublist(start, oldEnd),
      rows.sublist(start, end),
      detectMoves: false,
      equalityChecker: Widget.canUpdate,
    ).getUpdatesWithData().forEach((update) {
      switch (update) {
        case DataInsert(:final position, :final data):
          _comeIn(start + position, data);
        case DataRemove(:final position):
          _goOut(start + position);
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

  /// The index in [_rows] of the shown row at [position], or the end past the last.
  int _indexOfShown(int position) =>
      _rows.indexed.where((entry) => !entry.$2.isLeaving).elementAtOrNull(position)?.$1 ??
      _rows.length;

  void _comeIn(int position, Widget widget) {
    final index = _indexOfShown(position);
    // A row leaving from that spot comes back, rather than a copy.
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
    // A stopped run never completes, so a row brought back stays.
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
        // So a row keeps its state as others come and go.
        key: ObjectKey(row),
        child: widget.motion.transition(row.controller ?? kAlwaysCompleteAnimation, row.widget),
      ),
  ]);
}
