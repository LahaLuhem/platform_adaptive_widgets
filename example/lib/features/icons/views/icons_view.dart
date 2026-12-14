import 'package:flutter/widgets.dart';
import 'package:list_smith/list_smith.dart';
import 'package:platform_adaptive_widgets/platform_adaptive_widgets.dart';
import 'package:pmvvm/pmvvm.dart';

import '/features/icons/data/icon_entries.dart';
import 'icons_view_model.dart';

/// Every icon getter the library generates, by class, found by any name that leads to it.
class const IconsView({super.key}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => MVVM.builder(
    viewModel: IconsViewModel(),
    viewBuilder: (context, viewModel) => PlatformScaffold(
      appBarData: const PlatformAppBar(title: Text('Icons')),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const .all(16),
              child: PlatformSearchBar(
                onChanged: viewModel.onQueryChanged,
                hintText: 'Getter, alias or catalog name',
              ),
            ),
            Expanded(
              child: ValueListenableBuilder(
                valueListenable: viewModel.queryListenable,
                builder: (_, query, _) => ListSmith<IconEntry>.sync(
                  items: viewModel.entries,
                  searchBy: viewModel.matches,
                  searchDebounce: const Duration(milliseconds: 300),
                  query: query,
                  grouping: _grouping,
                  itemBuilder: (_, entry, _) => PlatformListTile(
                    title: Text(entry.getter),
                    subtitle: _LookColumns(
                      material: _LookCell(
                        isDrawnHere: isMaterial,
                        child: _IconName(icon: entry.materialIcon, name: entry.materialName),
                      ),
                      cupertino: _LookCell(
                        isDrawnHere: isCupertino,
                        child: _IconName(icon: entry.cupertinoIcon, name: entry.cupertinoName),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );

  static final _grouping = Grouping.by<IconEntry, String>(
    groupBy: (entry) => entry.holder,
    headerBuilder: (_, holder) => _GroupHeader(holder: holder),
  );
}

/// A tile, so its look labels sit over the rows' columns on both looks.
class const _GroupHeader({required final String holder}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => PlatformListTile(
    title: Text(holder, style: const TextStyle(fontWeight: .w600)),
    subtitle: const _LookColumns(
      material: _LookCell(child: Text('Material')),
      cupertino: _LookCell(child: Text('Cupertino')),
    ),
  );
}

class const _LookColumns({required final Widget material, required final Widget cupertino})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: material),
      Expanded(child: cupertino),
    ],
  );
}

class const _LookCell({required final Widget child, final bool isDrawnHere = false})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: !isDrawnHere ? null : PlatformTheme.of(context).primaryColor.withValues(alpha: 0.1),
      borderRadius: const .all(.circular(6)),
    ),
    child: Padding(padding: const .all(4), child: child),
  );
}

class const _IconName({required final IconData icon, required final String name})
    extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon),
      const SizedBox(width: 8),
      Flexible(
        // Breaks after each underscore, so a long name wraps between words, not mid-word.
        child: Text(name.replaceAll('_', '_\u200B'), maxLines: 2),
      ),
    ],
  );
}
