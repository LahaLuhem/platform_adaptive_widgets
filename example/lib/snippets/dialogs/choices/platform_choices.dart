// Named after the widget file it mirrors, not after its first host class.
// ignore_for_file: prefer-match-file-name

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show Icons;
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

enum DraftAction() {
  save,
  delete,
}

class const PlatformChoicesSnippet({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PlatformButton(
    onPressed: () => _draftPressed(context),
    emphasis: .medium,
    child: const Text('Draft'),
  );

  Future<void> _draftPressed(BuildContext context) async {
    // #region platform_choices
    final draftAction = await showPlatformChoices(
      context: context,
      title: 'Unsent draft',
      choices: {
        PlatformChoice.icon(
          value: DraftAction.save,
          label: 'Save Draft',
          actionKind: .normal,
          materialIcon: const Icon(Icons.drafts_outlined),
        ),
        PlatformChoice.icon(
          value: DraftAction.delete,
          label: 'Delete Draft',
          actionKind: .delete,
          materialIcon: const Icon(Icons.delete_outline),
        ),
      },
    );
    // #endregion
    debugPrint('$draftAction'); // #hide
  }
}
