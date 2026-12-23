import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';
import 'package:my_lints/src/ast_utils.dart';
import 'package:my_lints/src/layer.dart';

class UiModelLocation extends AnalysisRule {
  UiModelLocation()
    : super(
        name: code.lowerCaseName,
        description: 'UI 用のデータクラスを ui_model/ に集める。',
      );

  static const code = LintCode(
    'ui_model_location',
    "UI モデル '{0}' が ui_model/ の外にあります。",
    correctionMessage: 'lib/feature/<機能>/ui_model/ に移してください。',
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
    if (uri == null || layerOf(uri) == Layer.uiModel) return;
    if (uri.pathSegments case [appPackage, 'feature', ...]) {
      registry.addClassDeclaration(this, _Visitor(this, context));
    }
  }
}

class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final UiModelLocation rule;
  final RuleContext context;

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    if (isGenerated(context)) return;
    final element = node.declaredFragment?.element;
    if (element == null) return;
    final isData = node.metadata.any(
      (annotation) => const {
        'freezed',
        'Freezed',
        'unfreezed',
        'immutable',
      }.contains(annotation.name.name.split('.').last),
    );
    final isWidget = element.allSupertypes.any(
      (type) => type.element.name == 'Widget',
    );
    if (!isData || isWidget) return;
    rule.reportAtOffset(
      element.firstFragment.nameOffset!,
      element.name!.length,
      arguments: [element.name!],
    );
  }
}
