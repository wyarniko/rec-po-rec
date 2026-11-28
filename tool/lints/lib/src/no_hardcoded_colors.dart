import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

/// Forbids direct `Color(0xFF...)`, `Color.fromARGB(...)`, and
/// `Color.fromRGBO(...)` calls in widget code.
///
/// Colors come from the theme defined in `app_theme.dart`, so every screen
/// follows the active theme (light / dark) automatically.
///
/// The following files are excluded because they define the theme:
/// - `app_theme.dart`
class NoHardcodedColors extends AnalysisRule {
  NoHardcodedColors()
    : super(
        name: 'no_hardcoded_colors',
        description: 'Colors come from the app theme, not Color literals.',
      );

  static const LintCode code = LintCode(
    'no_hardcoded_colors',
    'Hardcoded Color value — take the color from the app theme instead.',
    correctionMessage:
        'Use Theme.of(context).colorScheme or a theme token '
        'defined in app_theme.dart.',
    severity: DiagnosticSeverity.WARNING,
  );

  /// Files allowed to contain raw Color constructors.
  static const _excludedFileNames = {'app_theme.dart'};

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final path = context.definingUnit.file.path;
    if (_excludedFileNames.contains(path.split('/').last)) return;
    // Exclude test directories — color assertions in tests are intentional.
    if (path.contains('/test/') || path.contains('/integration_test/')) return;
    registry.addInstanceCreationExpression(this, _Visitor(this));
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule);

  final AnalysisRule rule;

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    if (_isRawColorConstructor(node)) rule.reportAtNode(node);
  }

  /// Returns `true` for:
  ///   - `Color(intLiteral)`
  ///   - `Color.fromARGB(a, r, g, b)`
  ///   - `Color.fromRGBO(r, g, b, opacity)`
  static bool _isRawColorConstructor(InstanceCreationExpression node) {
    final typeName = node.constructorName.type.name.lexeme;
    if (typeName != 'Color') return false;

    final constructorName = node.constructorName.name?.name;

    // Color(0xFF...)
    if (constructorName == null) {
      final args = node.argumentList.arguments;
      return args.length == 1 && args.first is IntegerLiteral;
    }

    // Color.fromARGB(...) / Color.fromRGBO(...)
    return constructorName == 'fromARGB' || constructorName == 'fromRGBO';
  }
}
