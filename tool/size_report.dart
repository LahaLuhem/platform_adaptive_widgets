// ignore_for_file: prefer-match-file-name

import 'dart:convert';
import 'dart:io';

/// A leaf of the tree, and the names that lead to it.
typedef SizeLeaf = ({String path, int bytes});

/// A node of the tree `flutter build --analyze-size` reports.
extension type const SizeNode(Map<String, dynamic> _json) {
  /// The root of [report].
  factory read(File report) =>
      SizeNode(jsonDecode(report.readAsStringSync()) as Map<String, dynamic>);

  String get name => _json['n']?.toString() ?? '';

  /// The report's platform, set on the root only.
  String? get type => _json['type']?.toString();

  Iterable<SizeNode> get children =>
      (_json['children'] as List?)?.cast<Map<String, dynamic>>().map(SizeNode.new) ?? const [];

  int? get bytes => (_json['value'] as num?)?.toInt();

  /// Every leaf under it. Their paths start with [path], or with its own name.
  List<SizeLeaf> leaves([String? path]) {
    final ownPath = path ?? name;
    // Spreads, not `expand`: AOT walks a big report a little faster.
    if (children.isNotEmpty) {
      return [for (final child in children) ...child.leaves('$ownPath/${child.name}')];
    }

    final bytes = this.bytes;

    return [if (bytes != null) (path: ownPath, bytes: bytes)];
  }
}
