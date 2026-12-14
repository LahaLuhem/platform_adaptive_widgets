import 'package:flutter/foundation.dart';
import 'package:fuzzywuzzy/fuzzywuzzy.dart';
import 'package:pmvvm/pmvvm.dart';

import '/features/icons/data/icon_entries.dart';

/// The Icons tab's search over every icon getter.
final class IconsViewModel() extends ViewModel {
  // list_smith's suggested cutoff: lower lets more near-misses in, higher wants the name itself.
  static const _minMatchScore = 80;

  final _queryNotifier = ValueNotifier('');

  List<IconEntry> get entries => iconEntries;

  /// What the search field holds.
  ValueListenable<String> get queryListenable => _queryNotifier;

  // A view-event callback, named on<Event> per CODESTYLE.
  // ignore: use_setters_to_change_properties
  void onQueryChanged(String query) => _queryNotifier.value = query;

  /// Whether a name of [entry] is close enough to [query], typos and all.
  bool matches(IconEntry entry, String query) =>
      entry.names.any((name) => weightedRatio(name, query) >= _minMatchScore);

  @override
  void dispose() {
    _queryNotifier.dispose();

    super.dispose();
  }
}
