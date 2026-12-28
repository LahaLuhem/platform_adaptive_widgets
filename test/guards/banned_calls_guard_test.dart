@TestOn('vm')
library;

import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/lib_src/lib_src.dart';

/// What no test calls, with what to do instead.
const _bannedCalls = {
  'pumpAndSettle': 'Use pumpTransition or pumpThrough, or what shows in between goes unseen.',
  'ensureSemantics': 'Drop it, every widget test already has semantics on.',
};

void main() => test('no test calls what CODESTYLE.md#test-style bans', () {
  check([
    for (final file in dartFilesUnder('test'))
      for (final (index, line) in file.readAsLinesSync().indexed)
        for (final MapEntry(key: call, value: instead) in _bannedCalls.entries)
          if (line.contains('.$call(')) '${file.path}:${index + 1}: $instead',
  ]).isEmpty;
});
