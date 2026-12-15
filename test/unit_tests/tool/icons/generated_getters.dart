import 'package:analyzer/dart/analysis/utilities.dart';
import 'package:analyzer/dart/ast/ast.dart';

CompilationUnit parseSource(String source) =>
    parseString(content: source, featureSet: .latestLanguageVersion()).unit;

/// Each getter in the generated [source], by name: what it draws per look, `material` and
/// `cupertino`, as its `designLanguage` switch's arms.
Map<String, Map<String, Expression>> getterArms(String source) => {
  for (final getter
      in parseSource(source).declarations
          .whereType<ClassDeclaration>()
          .expand((declaration) => declaration.body.members)
          .whereType<MethodDeclaration>())
    getter.name.lexeme: switch (getter.body) {
      ExpressionFunctionBody(
        expression: SwitchExpression(
          expression: SimpleIdentifier(name: 'designLanguage'),
          :final cases,
        ),
      ) =>
        {
          for (final arm in cases)
            switch (arm.guardedPattern.pattern) {
              ConstantPattern(expression: DotShorthandPropertyAccess(:final propertyName)) =>
                propertyName.name,
              final pattern => throw StateError('$pattern is no look'),
            }: arm.expression,
        },
      _ => throw StateError("${getter.name.lexeme} doesn't switch on designLanguage"),
    },
};

/// How many times [source] declares the top-level [name].
int topLevelDeclarations(String source, String name) =>
    parseSource(source).declarations
        .whereType<TopLevelVariableDeclaration>()
        .expand((declaration) => declaration.variables.variables)
        .where((variable) => variable.name.lexeme == name)
        .length;
