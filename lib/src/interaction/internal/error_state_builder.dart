import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/widgets.dart';

/// Builds a Material form field knowing whether it shows an error, which `TextFormField` tells only its
/// [statesController], mid-build. Known Flutter gap: `InputDecoration` has no error-state icon
/// ([flutter/flutter#52746](https://github.com/flutter/flutter/issues/52746)).
@internal
final class const ErrorStateBuilder({
  /// Builds the field around [statesController].
  required final Widget Function(WidgetStatesController statesController, bool hasError) builder,

  /// The caller's own. Left out, this keeps one.
  final WidgetStatesController? statesController,
  super.key,
}) extends StatefulWidget {
  @override
  State<ErrorStateBuilder> createState() => _ErrorStateBuilderState();
}

class _ErrorStateBuilderState() extends State<ErrorStateBuilder> {
  final _ownStatesController = WidgetStatesController();
  final _hasErrorNotifier = ValueNotifier(false);
  late var _statesController = _currentStatesController;

  WidgetStatesController get _currentStatesController =>
      widget.statesController ?? _ownStatesController;

  bool get _hasError => _statesController.value.contains(WidgetState.error);

  @override
  void initState() {
    super.initState();

    _statesController.addListener(_onStatesChanged);
  }

  @override
  void didUpdateWidget(ErrorStateBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (_currentStatesController == _statesController) return;

    _statesController.removeListener(_onStatesChanged);
    _statesController = _currentStatesController;
    _statesController.addListener(_onStatesChanged);
  }

  @override
  void dispose() {
    _statesController.removeListener(_onStatesChanged);
    _ownStatesController.dispose();
    _hasErrorNotifier.dispose();

    super.dispose();
  }

  void _onStatesChanged() {
    if (_hasError == _hasErrorNotifier.value) return;

    // The field reports mid-build, too late to redraw in this frame.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      if (mounted) _hasErrorNotifier.value = _hasError;
    });
  }

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: _hasErrorNotifier,
    builder: (_, hasError, _) => widget.builder(_statesController, hasError),
  );
}
