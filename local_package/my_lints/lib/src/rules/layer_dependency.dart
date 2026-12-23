import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:my_lints/src/ast_utils.dart';
import 'package:my_lints/src/layer.dart';

class LayerDependency extends AnalysisRule {
  LayerDependency()
    : super(name: code.lowerCaseName, description: '許可されていない層への参照を禁止する。');

  static const code = LintCode(
    'layer_dependency',
    '{0} から {1} を直接使っています。',
    correctionMessage: 'docs/design/architecture.md の「レイヤー構造」で許可された層を経由してください。',
    severity: DiagnosticSeverity.ERROR,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final from = layerOf(libraryUriOf(context));
    if (from == null) return;
    final visitor = ReferenceVisitor(context, (node, uri) {
      final to = layerOf(uri);
      if (to == null || from.canUse(to)) return;
      reportAtOffset(
        node.offset,
        node.length,
        arguments: [from.label, to.label],
      );
    });
    registry
      ..addSimpleIdentifier(this, visitor)
      ..addNamedType(this, visitor)
      ..addImportDirective(this, visitor)
      ..addExportDirective(this, visitor);
  }
}
