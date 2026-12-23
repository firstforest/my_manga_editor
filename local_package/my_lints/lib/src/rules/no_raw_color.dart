import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/error.dart';
import 'package:my_lints/src/ast_utils.dart';
import 'package:my_lints/src/layer.dart';

class NoRawColor extends AnalysisRule {
  NoRawColor()
    : super(name: code.lowerCaseName, description: '色を lib/theme/ の外に直書きしない。');

  static const code = LintCode(
    'no_raw_color',
    '色を直書きしています。',
    correctionMessage:
        'Theme.of(context).colorScheme か AppTokens.of(context) から読んでください。',
    severity: DiagnosticSeverity.ERROR,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final uri = libraryUriOf(context);
    if (uri == null || !uri.isScheme('package')) return;
    if (uri.pathSegments case [
      appPackage,
      final first,
      ...,
    ] when first != 'theme') {
      final visitor = _Visitor(this, context);
      registry
        ..addSimpleIdentifier(this, visitor)
        ..addInstanceCreationExpression(this, visitor)
        ..addDotShorthandConstructorInvocation(this, visitor);
    }
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final NoRawColor rule;
  final RuleContext context;

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    final element = node.element;
    if (element is! ClassElement || isGenerated(context)) return;
    if (node.thisOrAncestorOfType<Comment>() != null ||
        node.thisOrAncestorOfType<Directive>() != null) {
      return;
    }
    if (const {'Colors', 'CupertinoColors'}.contains(element.name) &&
        _isFlutter(element)) {
      rule.reportAtNode(node);
    }
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) =>
      _checkConstructor(node, node.constructorName.element);

  @override
  void visitDotShorthandConstructorInvocation(
    DotShorthandConstructorInvocation node,
  ) => _checkConstructor(node, node.constructorName.element);

  void _checkConstructor(AstNode node, Element? constructor) {
    final type = constructor?.enclosingElement;
    if (type == null || isGenerated(context)) return;
    if (type.name == 'Color' && _isFlutter(type)) rule.reportAtNode(node);
  }

  static bool _isFlutter(Element element) {
    final uri = element.library?.uri;
    return uri != null &&
        (uri.isScheme('dart') || uri.pathSegments.first == 'flutter');
  }
}
