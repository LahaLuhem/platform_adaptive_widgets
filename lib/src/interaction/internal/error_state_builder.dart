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
  /// Creates a builder that follows a field's error.
  this;

  @override
  State<ErrorStateBuilder> createState() => _ErrorStateBuilderState();
}

class _ErrorStateBuilderState() extends State<ErrorStateBuilder> {
  WidgetStatesController? _ownStatesController;
  late var _statesController = _pickStatesController();
  var _hasError = false;
  var _isRedrawScheduled = false;

  @override
  void initState() {
    super.initState();

    _statesController.addListener(_onStatesChanged);
  }

  @override
  void didUpdateWidget(ErrorStateBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.statesController == oldWidget.statesController) return;

    _statesController.removeListener(_onStatesChanged);
    _ownStatesController?.dispose();
    _ownStatesController = null;
    _statesController = _pickStatesController()..addListener(_onStatesChanged);
  }

  WidgetStatesController _pickStatesController() =>
      widget.statesController ?? (_ownStatesController = WidgetStatesController());

  @override
  void dispose() {
    _statesController.removeListener(_onStatesChanged);
    _ownStatesController?.dispose();

    super.dispose();
  }

  void _onStatesChanged() {
    if (_isRedrawScheduled || _statesController.value.contains(WidgetState.error) == _hasError) {
      return;
    }

    _isRedrawScheduled = true;
    // The field reports mid-build, too late to redraw in this frame.
    SchedulerBinding.instance.addPostFrameCallback((_) {
      _isRedrawScheduled = false;
      if (mounted) setState(() => _hasError = _statesController.value.contains(WidgetState.error));
    });
  }

  @override
  Widget build(BuildContext context) => widget.builder(_statesController, _hasError);
}
