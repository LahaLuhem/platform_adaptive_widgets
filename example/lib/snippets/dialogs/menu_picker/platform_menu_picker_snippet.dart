import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

class const PlatformMenuPickerSnippet({super.key}) extends StatefulWidget {
  @override
  State<PlatformMenuPickerSnippet> createState() => _PlatformMenuPickerSnippetState();
}

class _PlatformMenuPickerSnippetState() extends State<PlatformMenuPickerSnippet> {
  var _view = 'Day';

  @override
  Widget build(BuildContext context) =>
      // #region platform_menu_picker
      PlatformMenuPicker<String>(
        items: const {'Day', 'Week', 'Month'},
        currentValue: _view,
        labelText: 'View',
        onSelected: (value) => setState(() => _view = value),
        menuPickerItemTransformer: (value) => MenuPickerItem(label: value),
      );
  // #endregion
}
