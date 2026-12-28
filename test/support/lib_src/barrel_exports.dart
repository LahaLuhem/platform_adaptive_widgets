import 'package:analyzer/dart/ast/ast.dart';
import 'package:collection/collection.dart' show IterableExtension;

import 'lib_src.dart';

/// What the barrel lets out of a [LibSrcUnit].
extension LibSrcExports on LibSrcUnit {
  /// Whether the barrel exports [member] under one of its names.
  bool barrelExports(CompilationUnitMember member) =>
      declaredNames(member).any((name) => isExported(path, name));
}

/// Whether the barrel exports [name] from the `lib/` file at [path], through nested exports and past
/// every `show` and `hide` on the way.
bool isExported(String path, String name) =>
    !name.startsWith('_') &&
    (_routes[fromRoot(path)]?.any((route) => route.letsOut(name)) ?? false);

/// Whether the barrel exports anything from the `lib/` file at [path].
bool isExportedFile(String path) => _routes.containsKey(fromRoot(path));

const _barrel = 'lib/$packageName.dart';

typedef _Route = ({String path, bool Function(String name) letsOut});

/// Each way out through the barrel, by the file it leaves.
final Map<String, List<_Route>> _routes = _routesFrom(_barrel, (_) => true, const {
  _barrel,
}).groupListsBy((route) => route.path);

final Map<String, CompilationUnit> _parsedByPath = {
  for (final unit in parsedLibSrc) unit.path: unit.ast,
};

/// Every file [path] exports, nested ones included, each letting out what [letsOut] and its own
/// `show` and `hide` do. [chain] stops an export cycle.
Iterable<_Route> _routesFrom(
  String path,
  bool Function(String name) letsOut,
  Set<String> chain,
) sync* {
  final ast = _parsedByPath[path] ?? parseLibFile(path);
  for (final export in ast.directives.whereType<ExportDirective>()) {
    final target = _ownFile(path, export.uri.stringValue ?? '');
    if (target == null || chain.contains(target)) continue;
    bool through(String name) =>
        letsOut(name) && export.combinators.every((combinator) => _lets(combinator, name));
    yield (path: target, letsOut: through);
    yield* _routesFrom(target, through, {...chain, target});
  }
}

/// The `lib/` file [uri] points at from the one at [from], resolved as the compiler does, or `null`
/// for another package's.
String? _ownFile(String from, String uri) =>
    switch (Uri.parse('package:$packageName/${from.replaceFirst('lib/', '')}').resolve(uri)) {
      Uri(scheme: 'package', pathSegments: [packageName, ...final rest]) => 'lib/${rest.join('/')}',
      _ => null,
    };

bool _lets(Combinator combinator, String name) => switch (combinator) {
  ShowCombinator(:final shownNames) => shownNames.any((shown) => shown.name == name),
  HideCombinator(:final hiddenNames) => hiddenNames.every((hidden) => hidden.name != name),
};
