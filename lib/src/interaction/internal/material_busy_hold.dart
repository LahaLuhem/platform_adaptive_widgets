import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show ButtonStyle, NoSplash;

import '/src/utils/internal/noop.dart';

/// Holds on to what a Material button loses once busy turns it off: its colours, the keyboard's focus, and its
/// taps, which would go to the row around it.
///
/// Wrap an idle one too, or turning busy loses its state.
@internal
class const MaterialBusyHold({
  required final bool isBusy,

  /// Whether busy has turned the button off, which waits for the spinner.
  required final bool isOff,

  /// Hand the button both, or it won't keep its look.
  required final Widget Function(WidgetStatesController statesController, ButtonStyle? style)
  builder,

  /// The app's own, if it has one.
  final WidgetStatesController? statesController,
  final ButtonStyle? style,
  super.key,
}) extends StatefulWidget {
  @override
  State<MaterialBusyHold> createState() => _MaterialBusyHoldState();
}

class _MaterialBusyHoldState() extends State<MaterialBusyHold> {
  // Enter draws a ripple even on a button that's off: https://github.com/flutter/flutter/issues/199417.
  static const _busyStyle = ButtonStyle(splashFactory: NoSplash.splashFactory);

  // In from the start, since one that joins later doesn't know the button has the focus.
  final _ownStatesController = WidgetStatesController();
  late var _busyStatesController = _BusyStatesController(_statesController);

  WidgetStatesController get _statesController => widget.statesController ?? _ownStatesController;

  @override
  void didUpdateWidget(MaterialBusyHold oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.statesController == oldWidget.statesController) return;

    _busyStatesController.dispose();
    _busyStatesController = _BusyStatesController(_statesController);
  }

  @override
  void dispose() {
    _busyStatesController.dispose();
    _ownStatesController.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) => _FocusHold(
    isOff: widget.isOff,
    child: ExcludeFocusTraversal(
      // Material wouldn't show the focus there: https://github.com/flutter/flutter/issues/199416.
      excluding: widget.isOff,
      child: GestureDetector(
        // Beats a row around it to the tap, even for a finger that's down as the button turns off.
        onTap: !(widget.isBusy || widget.isOff) ? null : noop,
        excludeFromSemantics: true,
        child: widget.builder(
          !widget.isOff ? _statesController : _busyStatesController,
          !widget.isOff ? widget.style : _busyStyle.merge(widget.style),
        ),
      ),
    ),
  );
}

// A widget of its own, so a keyboard sliding in doesn't rebuild every button with it.
class const _FocusHold({required final bool isOff, required final Widget child})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MediaQuery(
    // Flutter's mode for remotes, the only one where a button that turns off keeps the focus.
    data: MediaQuery.of(context).copyWith(navigationMode: !isOff ? null : .directional),
    child: child,
  );
}

// Its source's states without `disabled`, which would turn a busy button grey.
class _BusyStatesController(final WidgetStatesController _source) extends WidgetStatesController {
  @override
  Set<WidgetState> get value => _source.value.difference(const {WidgetState.disabled});

  @override
  void update(WidgetState state, bool add) => _source.update(state, add);

  @override
  void addListener(VoidCallback listener) => _source.addListener(listener);

  @override
  void removeListener(VoidCallback listener) => _source.removeListener(listener);
}
