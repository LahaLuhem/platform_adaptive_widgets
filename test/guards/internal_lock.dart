// Internal-lock guard for APPENDIX.md#public-api-via-single-export-file.

import 'package:analyzer/dart/ast/ast.dart';
import 'package:checks/checks.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/lib_src/barrel_exports.dart';
import '../support/lib_src/lib_src.dart';

void internalLockGuard() {
  late final List<LibSrcUnit> units;

  group('Internal-lock guard', () {
    setUpAll(() async => units = await analyzedLibSrc);

    test("every public declaration the barrel doesn't export is @internal", () {
      final declarations = units
          .expand(
            (unit) => unit.ast.declarations
                .where((member) => _publicNames(member).isNotEmpty && !unit.barrelExports(member))
                .map((member) => (unit: unit, member: member)),
          )
          .toList(growable: false);
      check(
        because: 'Found no unexported declaration at all, so the check below passes on nothing.',
        declarations,
      ).isNotEmpty;
      check(
        because:
            'Another package can import anything in lib/src, and `@internal` makes that a warning.',
        declarations
            .where(
              (declaration) => !declaration.member.metadata.any(
                (annotation) => annotation.name.name == 'internal',
              ),
            )
            .map(
              (declaration) =>
                  '${declaration.unit.locate(declaration.member)}: '
                  '${_publicNames(declaration.member).join(', ')}',
            ),
      ).isEmpty;
    });

    test("a file sits in an internal/ folder exactly when the barrel doesn't export it", () {
      check(
        because:
            "A file's folder says whether it's public (APPENDIX.md#src-layout). Move it into its "
            "category's internal/ or out of it, or change the barrel.",
        units
            .where((unit) => unit.path.contains('/internal/') == isExportedFile(unit.path))
            .map((unit) => unit.path),
      ).isEmpty;
    });
  });
}

Iterable<String> _publicNames(CompilationUnitMember member) =>
    declaredNames(member).where((name) => !name.startsWith('_'));
