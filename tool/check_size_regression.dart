import 'dart:convert';
import 'dart:io';

import 'package:record_use/record_use.dart';

import 'size_node.dart';

/// A harness build, and the look its platform doesn't draw, which the check counts.
// A script, named after what it does.
// ignore: prefer-match-file-name
enum _Build({
  /// The report's `type`, which also starts its file name.
  required final String reportType,
  required final String otherLook,

  /// Sits just above what the build can't help keeping, so a leaked sheet trips it and SDK drift doesn't.
  /// Raise it only for SDK growth, never for a leak: APPENDIX.md#aot-pruning-rules.
  required final int budget,

  /// The icon font of the look it doesn't draw, which must keep no icon, and of the one it does.
  required final String otherIconFont,
  required final String drawnIconFont,

  /// Whole files a widget of the drawn look holds, left out of the count.
  final Set<String> excludedFiles = const {},

  /// Packages only the other look uses, counted whole though their paths don't name it.
  final Set<String> otherLookPackages = const {},
}) {
  /// Keeps the Cupertino the SDK's own Material widgets hold.
  android(
    reportType: 'apk',
    otherLook: 'Cupertino',
    budget: 94 * 1024,
    excludedFiles: {
      'package:cupertino_ui/src/radio.dart', // material_ui's Radio keeps its `.adaptive` arm: https://github.com/flutter/flutter/issues/195489
      'package:cupertino_ui/src/checkbox.dart', // material_ui's Checkbox, keeps its `.adaptive` arm: https://github.com/flutter/flutter/issues/195489
    },
    // The raw sheet's iOS side.
    otherLookPackages: {'package:smooth_sheets', 'package:navigator_resizable'},
    otherIconFont: 'CupertinoIcons',
    drawnIconFont: 'MaterialIcons',
  ),

  /// Keeps material_ui's bundled assets and the `TimeOfDay` the time picker takes. Matching by name
  /// also catches Flutter's `FrameAwaitingMaterialization`, a few stray bytes.
  ios(
    reportType: 'ios',
    otherLook: 'Material',
    budget: 13 * 1024,
    otherIconFont: 'MaterialIcons',
    drawnIconFont: 'CupertinoIcons',
  );

  bool excludes(SizeLeaf symbol) => excludedFiles.any((file) => symbol.path.contains('$file/'));
}

/// Number of top offenders to print on failure.
const _maxOffendersShown = 30;

/// `flutter build --analyze-size` writes its report here, named for its type, and keeps the earlier ones.
final _reportsDir = Directory('${Platform.environment['HOME']!}/.flutter-devtools');

/// Where each harness build records the `IconData` constants it kept, which the icon tree shaker reads.
final _harnessBuildsDir = Directory('tool/size_harness/.dart_tool/flutter_build');
const _recordName = 'recorded_uses.json';

final _reportName = RegExp(
  '^(${_Build.values.map((build) => build.reportType).join('|')})-code-size-analysis_.*\\.json\$',
);

Future<void> main(List<String> args) async {
  if (args.length > 1) {
    stderr.writeln('Usage: dart tool/check_size_regression.dart [path-to-app-size-analysis.json]');
    exit(64);
  }
  final file = args.isEmpty ? _newestFile(_reportsDir, _reportName) : File(args.single);
  if (file == null) {
    stderr.writeln('No size report in ${_reportsDir.path} to check.');
    exit(66);
  }
  if (!file.existsSync()) {
    stderr.writeln('File not found: ${file.path}');
    exit(66);
  }

  final rootNode = SizeNode.read(file);
  final build = _Build.values.where((build) => build.reportType == rootNode.type).firstOrNull;
  if (build == null) {
    stderr.writeln('No budget for "${rootNode.type}" reports: ${file.path}');
    exit(65);
  }

  final recordFile = _newestFile(_harnessBuildsDir, _recordName);
  if (recordFile == null) {
    stderr.writeln('No $_recordName under ${_harnessBuildsDir.path} to check icons in.');
    exit(66);
  }
  final iconsByFont = _iconsByFont(
    Recordings.fromJson(jsonDecode(recordFile.readAsStringSync()) as Map<String, Object?>),
  );
  // The harness draws its own look's icons, so none recorded means the check can't see a leak either.
  if (iconsByFont[build.drawnIconFont] == null) {
    stderr.writeln('No ${build.drawnIconFont} icon recorded in ${recordFile.path}.');
    exit(65);
  }
  final otherIcons = iconsByFont[build.otherIconFont] ?? const <int>{};

  final lookName = build.otherLook.toLowerCase();
  final symbols = _symbolsMentioning(lookName, build.otherLookPackages, rootNode, rootNode.name);
  final countedSymbols = symbols.where((symbol) => !build.excludes(symbol)).toList(growable: false)
    ..sort((a, b) => b.bytes.compareTo(a.bytes));
  final countedBytes = countedSymbols.fold<int>(0, (sum, symbol) => sum + symbol.bytes);
  final excludedBytes = symbols
      .where(build.excludes)
      .fold<int>(0, (sum, symbol) => sum + symbol.bytes);

  const reportIndent = '  ';
  stdout
    ..writeln('AOT-pruning size-regression check, ${build.name}')
    ..writeln('${reportIndent}source: ${file.path}')
    ..writeln('$reportIndent${build.otherLook} symbols: ${countedSymbols.length}')
    ..writeln('$reportIndent${build.otherLook} bytes:   $countedBytes (budget: ${build.budget})')
    ..writeln('${reportIndent}left out, held whole by the drawn look: $excludedBytes')
    ..writeln('${reportIndent}icons record: ${recordFile.path}')
    ..writeln('$reportIndent${build.otherLook} icons:   ${otherIcons.length} (budget: 0)');

  final codeFits = countedBytes <= build.budget;
  if (codeFits && otherIcons.isEmpty) return stdout.writeln('  PASS');

  if (otherIcons.isNotEmpty) {
    stderr
      ..writeln(
        '\nFAIL: the build keeps ${build.otherLook} icons: ${otherIcons.map(_hex).join(', ')}.',
      )
      ..writeln(
        'Something names a ${build.otherLook} icon outside a `designLanguage` switch. Draw icons '
        'through `PlatformIcons` and `PlatformGlyphs`. See APPENDIX.md#aot-pruning-rules.',
      );
  }
  if (codeFits) exit(1);

  stderr
    ..writeln('\nFAIL: ${build.otherLook} bytes ($countedBytes) exceed budget (${build.budget}).')
    ..writeln(
      'Likely a public `showPlatformXxx` helper takes both looks again, or `designLanguage` lost its '
      'pragma, so the ${build.otherLook} arm no longer drops out. '
      'See APPENDIX.md#aot-pruning-rules and test/guards/aot_pruning.dart.',
    )
    ..writeln('\nTop $_maxOffendersShown by size:');
  countedSymbols
      .take(_maxOffendersShown)
      .forEach(
        (symbol) =>
            stderr.writeln('$reportIndent${symbol.bytes.toString().padLeft(8)} B  ${symbol.path}'),
      );
  if (countedSymbols.length > _maxOffendersShown) {
    stderr.writeln('$reportIndent... and ${countedSymbols.length - _maxOffendersShown} more.');
  }

  exit(1);
}

/// The last file written under [folder] whose name starts with [namePattern].
File? _newestFile(Directory folder, Pattern namePattern) {
  if (!folder.existsSync()) return null;

  final files =
      folder
          .listSync(recursive: true)
          .whereType<File>()
          .where((file) => file.uri.pathSegments.last.startsWith(namePattern))
          .toList(growable: false)
        ..sort((a, b) => a.lastModifiedSync().compareTo(b.lastModifiedSync()));

  return files.lastOrNull;
}

/// The code points of each icon font's `IconData` constants in [recordings].
Map<String, Set<int>> _iconsByFont(Recordings recordings) {
  final iconsByFont = <String, Set<int>>{};
  for (final MapEntry(key: definition, value: references) in recordings.instances.entries) {
    if (definition case Class(
      name: 'IconData',
      library: Library(uri: 'package:flutter/src/widgets/icon_data.dart'),
    )) {
      for (final reference in references) {
        if (reference case InstanceConstantReference(
          instanceConstant: InstanceConstant(
            fields: {
              'codePoint': IntConstant(value: final codePoint),
              'fontFamily': StringConstant(value: final fontFamily),
            },
          ),
        )) {
          iconsByFont.putIfAbsent(fontFamily, () => {}).add(codePoint);
        }
      }
    }
  }

  return iconsByFont;
}

String _hex(int codePoint) => '0x${codePoint.toRadixString(16)}';

/// The leaves under [node], at [path], whose path mentions [lookName] or sits in one of [packages]. A
/// look's name holds no `/`, so a path mentions it exactly when one of its names does.
List<SizeLeaf> _symbolsMentioning(
  String lookName,
  Set<String> packages,
  SizeNode node,
  String path,
) => node.name.toLowerCase().contains(lookName) || packages.contains(node.name)
    ? node.leaves(path)
    : [
        // Spreads, not `expand`: AOT walks a big report a little faster.
        for (final child in node.children)
          ..._symbolsMentioning(lookName, packages, child, '$path/${child.name}'),
      ];
