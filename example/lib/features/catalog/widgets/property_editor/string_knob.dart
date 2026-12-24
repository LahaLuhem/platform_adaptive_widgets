import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

/// A [PlatformTextField] knob. It reads [value] once, so later changes don't reach it.
class const StringKnob({
  required final String label,
  required final String value,
  required final ValueChanged<String> onChanged,
  super.key,
}) extends StatefulWidget {
  @override
  State<StringKnob> createState() => _StringKnobState();
}

class _StringKnobState() extends State<StringKnob> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PlatformTextField(
    controller: _controller,
    label: widget.label,
    labelPosition: .outside,
    onChanged: widget.onChanged,
  );
}
