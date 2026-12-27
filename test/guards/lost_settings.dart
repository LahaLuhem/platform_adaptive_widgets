import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:checks/checks.dart';
import 'package:collection/collection.dart' show IterableExtension;
import 'package:flutter_test/flutter_test.dart';

import '../support/lib_src.dart';

/// Settings one look has no use for, and why.
const _oneLook = {'PlatformCloseButton.label, on material': "Material's names itself."};

/// Upstream parameters that don't get the setting of their name, and why.
const _notPassedOn = {
  'platform_button.dart: IconButton.onLongPress': "Material's tooltip takes the long press.",
};

typedef _Entry = ({LibSrcUnit unit, AstNode node});

typedef _Finding = ({String row, String location});

void lostSettingsGuard() {
  late final _SettingsReader reader;

  group('Lost settings guard', () {
    setUpAll(() async => reader = _SettingsReader(await analyzedLibSrc));

    test('every setting is read somewhere', () {
      check(
        because: 'Found no setting at all, so the check below passes on nothing.',
        reader.settings,
      ).isNotEmpty;
      check(
        because: 'Nothing takes what the caller sets. Pass it on, or remove it.',
        reader.settings.whereNot(reader.isRead).map(_labelOf),
      ).isEmpty;
    });

    test('each look reads every setting it can be given', () {
      _checkListed(
        reader.unreadByLook(),
        listed: _oneLook,
        because:
            'This look drops what the caller sets. Pass it on here too, or move it to the other '
            "look's record (APPENDIX.md#field-classification).",
      );
    });

    test('an upstream parameter gets the setting of its name', () {
      _checkListed(
        reader.notPassedOn(),
        listed: _notPassedOn,
        because: 'Pass the setting on, or list the row with its reason.',
      );
    });
  });
}

void _checkListed(
  List<_Finding> findings, {
  required Map<String, String> listed,
  required String because,
}) {
  check(
    because: because,
    findings
        .whereNot((finding) => listed.containsKey(finding.row))
        .map((finding) => '${finding.location}: ${finding.row}'),
  ).isEmpty;
  check(
    because: 'Take a fixed row off the list, or it hides the next one lost there.',
    listed.keys.toSet().difference(findings.map((finding) => finding.row).toSet()),
  ).isEmpty;
}

/// Follows each setting, a field or a parameter a caller fills, to where it's read.
// A test file is named for what it checks, not for its helpers.
// ignore: prefer-match-file-name
final class _SettingsReader(final List<LibSrcUnit> _units) {
  late final List<_Entry> _entries = [
    for (final unit in _units)
      for (final node in nodesUnder(unit.ast)) (unit: unit, node: node),
  ];

  late final List<VariableElement> settings = _entries
      .expand(
        (entry) => switch (entry.node) {
          ClassDeclaration(:final declaredFragment?) => _fieldsOf(declaredFragment.element),
          FunctionDeclaration(:final functionExpression) => _parametersOf(functionExpression),
          _ => const <VariableElement>[],
        },
      )
      .where(_isInUse)
      .toList(growable: false);

  late final Set<Element> _read = _entries.expand((entry) => _readAt(entry.node)).toSet();

  /// What each of the package's own names stands for: a class, a function or a local's value.
  late final Map<Element, AstNode> _code = {
    for (final (unit: _, :node) in _entries)
      if (node case Declaration(declaredFragment: Fragment(:final element)))
        _variableBehind(element): node is VariableDeclaration ? node.initializer ?? node : node,
  };

  bool isRead(VariableElement setting) =>
      _read.contains(setting.baseElement) || setting.metadata.hasOverride;

  List<_Finding> unreadByLook() => _entries
      .expand(
        (entry) => switch (entry.node) {
          final ClassDeclaration classDeclaration => halfNamesByLook.keys.expand(
            (look) => _unreadBy(classDeclaration, look: look).map(
              (setting) => (
                row: '${_labelOf(setting)}, on $look',
                location: entry.unit.locate(classDeclaration),
              ),
            ),
          ),
          _ => const <_Finding>[],
        },
      )
      .toList(growable: false);

  List<_Finding> notPassedOn() => _entries
      .expand(
        (entry) => switch (entry.node) {
          final ArgumentList argumentList => _missedBy(argumentList).map(
            (parameter) => (
              // By class, since its constructors take the same.
              row:
                  '${entry.unit.basename}: '
                  '${callNameOf(calleeOf(argumentList)!).split('.').first}.${parameter.name}',
              location: entry.unit.locate(argumentList),
            ),
          ),
          _ => const <_Finding>[],
        },
      )
      .toList(growable: false);

  /// The settings of [classDeclaration] that its [look] half never reads, none when it has no halves.
  Iterable<VariableElement> _unreadBy(ClassDeclaration classDeclaration, {required String look}) {
    final half = classDeclaration.body.members
        .whereType<MethodDeclaration>()
        .where((method) => halfNamesByLook[look]!.contains(method.name.lexeme))
        .firstOrNull;
    if (half == null || half.body is EmptyFunctionBody) return const [];
    final read = _reachedFrom(half).expand(_readAt).toSet();
    final fields = _fieldsOf(classDeclaration.declaredFragment!.element, isInherited: true);

    return _settingsFor(look, fields).whereNot((setting) => read.contains(setting.baseElement));
  }

  /// The parameters of an upstream call that share a setting's name but don't get it.
  Iterable<FormalParameterElement> _missedBy(ArgumentList argumentList) {
    final callee = calleeOf(argumentList);
    final look = upstreamPackages.keys.firstWhereOrNull(
      (look) => upstreamPackages[look] == packageOf(callee),
    );
    if (callee == null || look == null || callee is MethodElement && !callee.isStatic) {
      return const [];
    }

    final settings = _settingsFor(look, _givenAround(argumentList)).toSet();
    final passedOn = _valueOf(argumentList);
    // A call that takes none of them, like one read for its default, isn't theirs.
    if (passedOn.intersection(settings).isEmpty) return const [];

    return callee.formalParameters.where((parameter) {
      final settingName = parameter.name == 'key' ? 'widgetKey' : parameter.name;
      final namesakes = settings
          .where((setting) => setting.name == settingName && _fits(setting.type, parameter.type))
          .toSet();
      // What a call inside or around this one gets has arrived too.
      final arrived = passedOn.union(_passedAround(argumentList, parameter.name));

      return namesakes.isNotEmpty && arrived.intersection(namesakes).isEmpty;
    });
  }

  /// What the code around [node] was given: its class's fields and its functions' parameters.
  Iterable<VariableElement> _givenAround(AstNode node) => _ancestorsOf(node).expand(
    (around) => switch (around) {
      ClassDeclaration(:final declaredFragment?) => _fieldsOf(
        declaredFragment.element,
        isInherited: true,
      ),
      FunctionExpression() || MethodDeclaration() => _parametersOf(around),
      _ => const <VariableElement>[],
    },
  );

  /// What the calls around [argumentList] pass as their own [parameterName].
  Set<Element> _passedAround(ArgumentList argumentList, String? parameterName) =>
      _ancestorsOf(argumentList)
          .whereType<ArgumentList>()
          .expand((around) => around.arguments)
          .where((argument) => argument.correspondingParameter?.name == parameterName)
          .expand(_valueOf)
          .toSet();

  /// Everything [node]'s value comes from, through locals and our own functions.
  Set<Element> _valueOf(AstNode node) =>
      _reachedFrom(node, throughClasses: false).expand(_readAt).toSet();

  Set<AstNode> _reachedFrom(AstNode start, {bool throughClasses = true}) {
    final reached = <AstNode>{};
    void follow(AstNode code) {
      if (reached.contains(code)) return;
      for (final node in nodesUnder(code)) {
        if (!reached.add(node)) continue;
        final name = switch (node) {
          NamedType(:final element) => element,
          DotShorthandConstructorInvocation(:final element) => element?.enclosingElement,
          _ => _readAt(node).firstOrNull,
        };
        final next = _code[name?.baseElement];
        if (next == null) continue;
        // A widget's class would bring its other look in.
        if (next is! ClassDeclaration || (throughClasses && !_hasLooks(next))) follow(next);
      }
    }

    follow(start);

    return reached;
  }
}

/// [own] and its records' fields, without the other look's.
Iterable<VariableElement> _settingsFor(String look, Iterable<VariableElement> own) {
  final otherLook = upstreamPackages.keys.firstWhere((key) => key != look);
  bool isOtherLooks(String? name) => name?.toLowerCase().startsWith(otherLook) ?? false;

  return <VariableElement>[
    ...own,
    ...own
        .map((setting) => setting.type)
        .whereType<InterfaceType>()
        .where((type) => isLookRecord(type) && !isOtherLooks(type.element.name))
        .expand((type) => _fieldsOf(type.element, isInherited: true)),
  ].where((setting) => _isInUse(setting) && !isOtherLooks(setting.name));
}

/// The fields a caller can set on [owner].
Iterable<FieldElement> _fieldsOf(InterfaceElement owner, {bool isInherited = false}) =>
    [owner, if (isInherited) ...owner.allSupertypes.map((type) => type.element).where(isOurs)]
        .expand((element) => element.fields)
        // Not a getter's.
        .where((field) => field.isOriginDeclaration || field.isOriginDeclaringFormalParameter)
        .where(
          (field) => owner.constructors.any(
            (constructor) =>
                constructor.formalParameters.any((formal) => formal.name == field.name),
          ),
        );

Iterable<VariableElement> _parametersOf(AstNode function) =>
    switch (function) {
      FunctionExpression(:final parameters) || MethodDeclaration(:final parameters) => parameters,
      _ => null,
    }?.parameters.map((parameter) => parameter.declaredFragment!.element) ??
    const [];

/// The variable read at [node], outside the docs.
Iterable<Element> _readAt(AstNode node) {
  final element = switch (node) {
    SimpleIdentifier(:final element) || PatternField(:final element) => element,
    _ => null,
  };
  if (element == null || node.thisOrAncestorOfType<Comment>() != null) return const [];

  return [_variableBehind(element)];
}

/// A getter's variable, or [element] itself.
Element _variableBehind(Element element) =>
    (element is GetterElement ? element.variable : element).baseElement;

Iterable<AstNode> _ancestorsOf(AstNode node) sync* {
  for (var around = node.parent; around != null; around = around.parent) {
    yield around;
  }
}

bool _hasLooks(ClassDeclaration classDeclaration) => classDeclaration.body.members
    .whereType<MethodDeclaration>()
    .any((method) => halfNamesByLook.values.any((names) => names.contains(method.name.lexeme)));

// A deprecated one may do nothing until it goes.
bool _isInUse(VariableElement setting) =>
    setting.name != '_' &&
    !setting.metadata.hasDeprecated &&
    !(setting.enclosingElement?.metadata.hasDeprecated ?? false);

/// Whether [setting] and [parameter] hold the same kind of value, null aside.
bool _fits(DartType setting, DartType parameter) {
  bool isA(DartType type, DartType other) =>
      type is InterfaceType &&
      other is InterfaceType &&
      (type.element == other.element ||
          type.allSupertypes.any((supertype) => supertype.element == other.element));

  return isA(setting, parameter) ||
      isA(parameter, setting) ||
      setting is FunctionType && parameter is FunctionType;
}

String _labelOf(VariableElement setting) =>
    '${setting.enclosingElement?.displayName}.${setting.name}';
