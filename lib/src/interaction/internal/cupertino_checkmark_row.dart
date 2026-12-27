/// @docImport '/src/dialogs/menu_picker/platform_menu_picker.dart';
library;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons, CupertinoListTile;
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

/// An option with a checkmark once it's picked, for [PlatformMenuPicker]'s page and the select lists.
@internal
final class const CupertinoCheckmarkRow({
  required final String label,
  required final bool isPicked,
  required final VoidCallback onTap,
  final Widget? icon,
  final bool isEnabled = true,
  super.key,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Semantics(
    // CupertinoListTile has no selected state of its own
    // (https://github.com/flutter/flutter/issues/124425), so VoiceOver wouldn't hear which row is picked.
    selected: isPicked,
    // Nor a disabled one (https://github.com/flutter/flutter/issues/195327).
    enabled: isEnabled ? null : false,
    child: CupertinoListTile(
      leading: icon,
      title: Text(label),
      trailing: isPicked ? const Icon(CupertinoIcons.check_mark) : null,
      onTap: isEnabled ? onTap : null,
    ),
  );
}
