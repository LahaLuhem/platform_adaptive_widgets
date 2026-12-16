// Named after the widget file it mirrors, not after its first host class.
// ignore_for_file: prefer-match-file-name

import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

class const PlatformSheetSnippet({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PlatformButton(
    onPressed: () => _openPressed(context),
    emphasis: .medium,
    child: const Text('New list'),
  );

  Future<void> _openPressed(BuildContext context) async {
    // #region platform_sheet
    final nameController = TextEditingController();
    final formKey = GlobalKey<FormState>();
    final name = await openPlatformSheet<String>(
      context: context,
      appBarBuilder: (context) => PlatformAppBar(
        title: const Text('New list'),
        primaryAction: PlatformBarAction(
          label: 'Save',
          // iOS holds it until a name is in. Android keeps it on, and a tap shows the field's error.
          requiredInput: PlatformRequiredInput(
            isComplete: () => nameController.text.isNotEmpty,
            onIncomplete: () => formKey.currentState?.validate(),
          ),
          onPressed: () => Navigator.maybeOf(context)?.pop(nameController.text),
        ),
      ),
      // The bar follows the name as it's typed.
      appBarListenable: nameController,
      // Closing with a name typed in asks first.
      unsavedChanges: PlatformUnsavedChanges(
        hasChanges: () => nameController.text.isNotEmpty,
        message: 'Discard this list?',
        discardLabel: 'Discard List',
      ),
      // The body doesn't scroll, so iOS would otherwise draw it under the bar.
      useSafeArea: true,
      builder: (_) => Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: PlatformTextFormField(
            controller: nameController,
            label: 'Name',
            validator: (name) => (name ?? '').isEmpty ? 'Name the list' : null,
          ),
        ),
      ),
    );
    // Safe right away: the sheet's widgets are gone by now.
    nameController.dispose();
    // #endregion
    debugPrint('$name'); // #hide
  }
}
