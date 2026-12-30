import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/constant/value.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:collection/collection.dart' show IterableExtension;

import '../../support/lib_src/barrel_exports.dart';
import '../../support/lib_src/lib_src.dart';

/// Names a copy of an upstream default.
final _defaultName = RegExp('_?kDefault');

/// A value that isn't upstream's default: its `'<file>: <call>.<parameter>'` row, and what and where.
typedef DefaultOffender = ({String row, String description});

typedef _Call = ({ResolvedUnitResult unit, ArgumentList node, ExecutableElement callee});

/// Traces each argument to an optional material_ui or cupertino_ui parameter back to what a left-out
/// field becomes. A value it can't trace, or one the package builds itself, isn't compared.
final class DefaultTracer._(
  final List<_Call> _calls,
  final Map<ExecutableElement, List<_Call>> _sites,
  final Map<LocalVariableElement, Expression> _locals,
  final Map<ConstructorElement, List<ConstructorFieldInitializer>> _initializers,
  final Map<ExecutableElement, Expression> _bodies,
) {
  factory of(List<ResolvedUnitResult> units) {
    final calls = units
        .expand(
          (unit) => nodesUnder(unit.unit).whereType<ArgumentList>().map((node) {
            final callee = calleeOf(node);

            return callee == null ? null : (unit: unit, node: node, callee: callee);
          }),
        )
        .nonNulls
        .toList(growable: false);
    final nodes = units.expand((unit) => nodesUnder(unit.unit)).toList(growable: false);

    return DefaultTracer._(
      calls,
      calls.groupListsBy((call) => call.callee),
      Map.fromEntries(
        nodes
            .whereType<VariableDeclaration>()
            .map(
              (node) => switch ((node.declaredFragment?.element, node.initializer)) {
                // A `var` can change after it's set, so only a final local's start value is what it
                // sends.
                (final LocalVariableElement element, final initializer?) when element.isFinal =>
                  MapEntry(element, initializer),
                _ => null,
              },
            )
            .nonNulls,
      ),
      Map.fromEntries(
        nodes.whereType<ConstructorDeclaration>().map((node) {
          final element = node.declaredFragment?.element;

          return element == null
              ? null
              : MapEntry(
                  element.baseElement,
                  node.initializers.whereType<ConstructorFieldInitializer>().toList(
                    growable: false,
                  ),
                );
        }).nonNulls,
      ),
      Map.fromEntries(
        nodes
            .whereType<FunctionDeclaration>()
            .map(
              (node) => switch ((node.declaredFragment?.element, node.functionExpression.body)) {
                (final element?, ExpressionFunctionBody(:final expression)) => MapEntry(
                  element.baseElement,
                  expression,
                ),
                _ => null,
              },
            )
            .nonNulls,
      ),
    );
  }

  final _tracing = <FormalParameterElement>{};

  /// Every value a left-out field sends where upstream defaults to something else.
  List<DefaultOffender> offenders() => _calls
      .where(
        (call) => switch (call.callee) {
          // `theme.copyWith(…)` and the like have no left-out field to mirror.
          MethodElement(isStatic: false) => false,
          final callee => _isUpstream(callee),
        },
      )
      .expand(
        (call) => call.node.arguments.expand((argument) {
          final parameter = argument.correspondingParameter?.baseElement;
          if (parameter == null || parameter.isRequired) return const <DefaultOffender>[];
          final upstream = parameter.computeConstantValue();
          final expression = argument.argumentExpression;
          final target = '${callNameOf(call.callee)}.${parameter.name}';
          final location = pathLine(call.unit.path, call.unit.lineInfo, argument.offset);

          return _trace(expression)
              // A `designLanguage` arm only runs where its look draws.
              .where(
                (value) =>
                    value is! _InLook ||
                    value.look == looksByUpstreamPackage[packageOf(call.callee)],
              )
              .where((value) => !value.matches(upstream))
              .map(
                (value) => (
                  row: '${call.unit.uri.pathSegments.last}: $target',
                  description:
                      '$location: $target sends $value, upstream defaults to '
                      '${_Value.of(upstream)}',
                ),
              );
        }),
      )
      .toList(growable: false);

  /// [fillIn] is set on the right of a `??`, where any constant or literal is what "left out" becomes.
  /// Anywhere else only a `kDefault…` copy is: other values there are the package's own picks.
  Iterable<_Value> _trace(
    Expression expression, {
    bool fillIn = false,
  }) => switch (expression.unParenthesized) {
    BinaryExpression(:final operator, :final leftOperand, :final rightOperand)
        when operator.type == TokenType.QUESTION_QUESTION =>
      _ifNull(leftOperand, rightOperand, fillIn: fillIn),
    ConditionalExpression(:final thenExpression, :final elseExpression) => _trace(
      thenExpression,
      fillIn: fillIn,
    ).followedBy(_trace(elseExpression, fillIn: fillIn)),
    PostfixExpression(:final operand, :final operator) when operator.type == TokenType.BANG =>
      _trace(operand, fillIn: fillIn).where((value) => !value.isNull),
    SimpleIdentifier(:final element) => _ofElement(element, null, fillIn: fillIn),
    DotShorthandPropertyAccess(:final propertyName) => _ofElement(
      propertyName.element,
      null,
      fillIn: fillIn,
    ),
    PrefixedIdentifier(:final prefix, :final identifier) => _ofElement(
      identifier.element,
      prefix.staticType,
      fillIn: fillIn,
    ),
    // A read off a plain upstream widget, like `const CupertinoTextField().cursorRadius`, is that
    // constructor's own default.
    PropertyAccess(
      target: InstanceCreationExpression(constructorName: ConstructorName(:final element?)),
      :final propertyName,
    )
        when _isUpstream(element) =>
      element.formalParameters
          .where((formal) => formal.name == propertyName.name)
          .expand(_defaultOf),
    PropertyAccess(:final target?, :final propertyName, :final isNullAware) => [
      // `record?.field` sends null while the record itself is left out.
      if (isNullAware && _trace(target, fillIn: fillIn).any((value) => value.isNull)) const _Null(),
      ..._ofElement(propertyName.element, target.staticType, fillIn: fillIn),
    ],
    // A literal or a `const` value, like `Color(0x00000000)`.
    final constant when fillIn => [?constant.computeConstantValue()?.value].map(_Value.of),
    _ => const [],
  };

  Iterable<_Value> _ifNull(Expression left, Expression right, {required bool fillIn}) {
    final values = _trace(left, fillIn: fillIn).toList(growable: false);

    return values.any((value) => value.isNull)
        ? values.where((value) => !value.isNull).followedBy(_trace(right, fillIn: true))
        : values;
  }

  Iterable<_Value> _ofElement(Element? element, DartType? ownerType, {required bool fillIn}) {
    final variable = element is GetterElement ? element.variable : element;
    switch (variable) {
      case VariableElement(isConst: true):
        final value = variable.computeConstantValue();
        final isCopy = variable.name?.startsWith(_defaultName) ?? false;

        return value != null && (fillIn || isCopy) ? [_Value.of(value)] : const [];
      case FieldElement():
        return _ofField(variable, ownerType);
      case FormalParameterElement():
        return _ofParameter(variable);
      case LocalVariableElement():
        final initializer = _locals[variable.baseElement];

        return initializer == null ? const [] : _trace(initializer, fillIn: fillIn);
    }

    return const [];
  }

  /// A field gets what its constructors set it to, read off the record's type for `record.field`.
  Iterable<_Value> _ofField(FieldElement field, DartType? ownerType) {
    final owner = ownerType is InterfaceType ? ownerType.element : field.enclosingElement;
    if (owner is! InterfaceElement || !isOurs(owner)) return const [];

    return owner.constructors.expand((constructor) {
      final formal = constructor.formalParameters
          .where((formal) => formal.name == field.name)
          .firstOrNull;

      return formal != null
          ? _ofParameter(formal)
          : (_initializers[constructor.baseElement] ?? const <ConstructorFieldInitializer>[])
                .where((initializer) => initializer.fieldName.name == field.name)
                .expand((initializer) => _trace(initializer.expression));
    });
  }

  /// A parameter gets its default when a caller of the public API leaves it out, and whatever the
  /// package's own call sites pass it.
  Iterable<_Value> _ofParameter(FormalParameterElement parameter) {
    final formal = parameter.baseElement;
    final executable = formal.enclosingElement;
    if (executable is! ExecutableElement || !isOurs(executable) || !_tracing.add(formal)) {
      return const [];
    }
    // Built in full before [_tracing] lets go, or a parameter that reaches itself recurses forever.
    final sent = [
      if (_isPublic(executable) && !formal.isRequired) ..._defaultOf(formal),
      ...(_sites[executable.baseElement] ?? const <_Call>[]).expand((site) {
        final argument = site.node.arguments
            .where((argument) => argument.correspondingParameter?.baseElement == formal)
            .firstOrNull;

        return argument == null ? _defaultOf(formal) : _trace(argument.argumentExpression);
      }),
    ];
    _tracing.remove(formal);

    return sent;
  }

  Iterable<_Value> _defaultOf(FormalParameterElement formal) {
    if (!formal.hasDefaultValue) return const [_Null()];
    final value = formal.computeConstantValue();
    if (value == null) return const [];
    final body = _bodies[value.toFunctionValue()?.baseElement];

    return body == null ? [_Value.of(value)] : _handOver(body, value);
  }

  /// A package function standing in for upstream's sends what its [body] calls, per look where it
  /// switches on `designLanguage`. Any other body sends the function itself, which matches nothing.
  Iterable<_Value> _handOver(Expression body, DartObject handOver) => switch (body) {
    FunctionExpressionInvocation(:final function) => _trace(function),
    SwitchExpression(:final cases) => cases.expand((arm) {
      final look = lookOf(arm.guardedPattern);

      return look == null
          ? [_Value.of(handOver)]
          : _handOver(arm.expression, handOver).map((value) => _InLook(value, look));
    }),
    _ => [_Value.of(handOver)],
  };

  /// Callable from outside: exported itself, or a member of what's exported.
  bool _isPublic(ExecutableElement executable) {
    final Element? holder = switch (executable.enclosingElement) {
      LibraryElement() => executable,
      final InstanceElement owner => owner,
      // A local function, which nothing outside can call.
      _ => null,
    };
    final path = holder?.firstFragment.libraryFragment?.source.fullName;
    final name = holder?.name;

    return !executable.isPrivate && path != null && name != null && isExported(path, name);
  }
}

/// What a left-out field can send: `null` or a constant.
sealed class const _Value() {
  factory of(DartObject? object) =>
      object == null || object.isNull ? const _Null() : _Constant(object);

  bool get isNull => this is _Null;

  /// Whether this is upstream's own default, [upstream], which is null when it has none.
  bool matches(DartObject? upstream);
}

final class const _Null() extends _Value {
  @override
  bool matches(DartObject? upstream) => upstream == null || upstream.isNull;

  @override
  String toString() => 'null';
}

final class const _Constant(final DartObject _object) extends _Value {
  @override
  bool matches(DartObject? upstream) =>
      upstream != null && (_object == upstream || _sameInsets(_object, upstream));

  /// Names a method with its class, since upstream's builders share a name.
  @override
  String toString() => switch (_object.toFunctionValue()) {
    MethodElement(:final enclosingElement?, :final name) => '${enclosingElement.name}.$name',
    final function? => '${function.name}',
    null => '$_object',
  };
}

/// A value sent only where [look] draws, from its `designLanguage` arm.
final class const _InLook(final _Value _value, final String look) extends _Value {
  @override
  bool get isNull => _value.isNull;

  @override
  bool matches(DartObject? upstream) => _value.matches(upstream);

  @override
  String toString() => '$_value';
}

/// DCM wants a copy of upstream's `EdgeInsetsDirectional` written as plain `EdgeInsets` (CODESTYLE.md,
/// `prefer-correct-edge-insets-constructor`). The 2 read the same when start and end match.
bool _sameInsets(DartObject ours, DartObject upstream) {
  double? side(DartObject insets, String name) => insets.getField(name)?.toDoubleValue();

  return ours.type?.element?.name == 'EdgeInsets' &&
      upstream.type?.element?.name == 'EdgeInsetsDirectional' &&
      {
            side(ours, 'left'),
            side(ours, 'right'),
            side(upstream, 'start'),
            side(upstream, 'end'),
          }.length ==
          1 &&
      side(ours, 'top') == side(upstream, 'top') &&
      side(ours, 'bottom') == side(upstream, 'bottom');
}

bool _isUpstream(Element element) => looksByUpstreamPackage.containsKey(packageOf(element));
