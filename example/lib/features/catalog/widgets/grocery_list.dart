import 'package:flutter/widgets.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';

/// A sheet's list. Its last row deletes it, which closes the sheet with `true`.
class const GroceryList({required final bool shouldEnableDelete, super.key})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: .min,
    children: [
      const PlatformFormSection(
        header: Text('To buy'),
        children: [
          PlatformListTile(title: Text('Bread')),
          PlatformListTile(title: Text('Milk')),
          PlatformListTile(title: Text('Eggs')),
        ],
      ),
      PlatformFormSection(
        children: [
          PlatformActionTile.delete(
            label: 'Delete List',
            confirmMessage: 'This deletes the list and its reminders.',
            icon: Icon(PlatformIcons.delete),
            isEnabled: shouldEnableDelete,
            onPressed: () => Navigator.maybeOf(context)?.pop(true),
          ),
        ],
      ),
    ],
  );
}
