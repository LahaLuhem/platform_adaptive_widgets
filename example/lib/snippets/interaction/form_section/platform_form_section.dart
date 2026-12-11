// Named after the widget file it mirrors, not after its first host class.
// ignore_for_file: prefer-match-file-name

import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

class const PlatformFormSectionSnippet({super.key}) extends StatefulWidget {
  @override
  State<PlatformFormSectionSnippet> createState() => _PlatformFormSectionSnippetState();
}

class _PlatformFormSectionSnippetState() extends State<PlatformFormSectionSnippet> {
  var _shouldSilence = false;

  @override
  Widget build(BuildContext context) =>
      // #region platform_form_section
      PlatformFormSection(
        header: const Text('Notifications'),
        footer: const Text('Calls still ring.'),
        children: [
          PlatformListTile(
            title: const Text('Silence notifications'),
            trailing: PlatformSwitch(
              value: _shouldSilence,
              onChanged: (value) => setState(() => _shouldSilence = value),
            ),
          ),
          // Animates in and out with the switch.
          if (_shouldSilence) const PlatformListTile(title: Text('Until'), trailing: Text('7:00')),
        ],
      );
  // #endregion
}
