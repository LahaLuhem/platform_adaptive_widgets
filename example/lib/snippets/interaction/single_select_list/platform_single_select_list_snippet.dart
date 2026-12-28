import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

class const PlatformSingleSelectListSnippet({super.key}) extends StatefulWidget {
  @override
  State<PlatformSingleSelectListSnippet> createState() => _PlatformSingleSelectListSnippetState();
}

class _PlatformSingleSelectListSnippetState() extends State<PlatformSingleSelectListSnippet> {
  var _size = 'Medium';

  @override
  Widget build(BuildContext context) =>
      // #region platform_single_select_list
      PlatformSingleSelectList<String>(
        options: const {'Small', 'Medium', 'Large'},
        selected: _size,
        label: (size) => size,
        onChanged: (size) => setState(() => _size = size),
        header: 'Size',
      );
  // #endregion
}
