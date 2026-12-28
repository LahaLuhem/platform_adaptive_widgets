import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

/// The field for a [RequiredText], as a sheet or dialog's whole body.
class const RequiredTextForm({
  required final RequiredText requiredText,
  required final String label,

  /// Shown when the action is tapped too early.
  required final String errorText,
  final TextInputType? keyboardType,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Padding(
    padding: const .all(16),
    child: Form(
      key: requiredText.formKey,
      // Clears the error as soon as there's text.
      autovalidateMode: .onUserInteractionIfError,
      child: PlatformTextFormField(
        controller: requiredText.controller,
        label: label,
        keyboardType: keyboardType,
        autofocus: true,
        validator: (text) => (text ?? '').isEmpty ? errorText : null,
      ),
    ),
  );
}

/// Text an action waits on. Dispose it once its sheet or dialog is closed.
final class RequiredText() {
  final controller = TextEditingController();
  final formKey = GlobalKey<FormState>();

  String get text => controller.text;

  bool get isIn => text.isNotEmpty;

  /// iOS holds the action until the text is in. Android keeps it on, and a tap shows the field's error.
  PlatformRequiredInput get requiredInput => PlatformRequiredInput(
    listenable: controller,
    isComplete: () => isIn,
    onIncomplete: () => formKey.currentState?.validate(),
  );

  void dispose() => controller.dispose();
}
