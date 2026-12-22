import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';
import 'package:analyzer/error/error.dart';
import 'package:my_lints/src/ast_utils.dart';
import 'package:my_lints/src/layer.dart';

class ModelBoundary extends MultiAnalysisRule {
  ModelBoundary()
    : super(name: 'model_boundary', description: 'ドメインモデルと Service 用モデルを混ぜない。');

  static const leak = LintCode(
    'model_boundary',
    "Repository の公開 API に Service 側の型 '{0}' が出ています。",
    correctionMessage: 'ドメインモデルに変換してから公開してください。',
    uniqueName: 'model_boundary_leak',
    severity: DiagnosticSeverity.ERROR,
  );

  static const naming = LintCode(
    'model_boundary',
    "Service 用モデル '{0}' の名前が Cloud で始まっていません。",
    correctionMessage: 'ドメインモデルと区別できるよう、名前を Cloud で始めてください。',
    uniqueName: 'model_boundary_naming',
    severity: DiagnosticSeverity.ERROR,
  );

  @override
  List<LintCode> get diagnosticCodes => const [leak, naming];

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    switch (layerOf(libraryUriOf(context))) {
      case Layer.repository:
        registry.addCompilationUnit(this, _LeakVisitor(this, context));
      case Layer.serviceModel:
        registry.addCompilationUnit(this, _NamingVisitor(this, context));
      default:
    }
  }
}

class _LeakVisitor extends SimpleAstVisitor<void> {
  _LeakVisitor(this.rule, this.context);

  final ModelBoundary rule;
  final RuleContext context;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    if (isGenerated(context)) return;
    for (final fragment in topLevelFragmentsOf(node.declaredFragment!)) {
      final element = fragment.element;
      if (!element.isPublic) continue;
      if (element is ExtensionElement) {
        _check(fragment.nameOffset, element.name, [element.extendedType]);
      }
      if (element is ExecutableElement) _checkExecutable(element);
      if (element is TopLevelVariableElement) {
        _check(element.firstFragment.nameOffset, element.name, [element.type]);
      }
      if (element is InstanceElement) {
        for (final method in element.methods) {
          _checkExecutable(method);
        }
        for (final field in element.fields) {
          if (field.isPublic && field.isOriginDeclaration) {
            _check(field.firstFragment.nameOffset, field.name, [field.type]);
          }
        }
        for (final accessor in [...element.getters, ...element.setters]) {
          if (accessor.isOriginDeclaration) _checkExecutable(accessor);
        }
      }
    }
  }

  void _checkExecutable(ExecutableElement element) {
    if (!element.isPublic) return;
    _check(element.firstFragment.nameOffset, element.name, [
      element.returnType,
      for (final parameter in element.formalParameters) parameter.type,
    ]);
  }

  void _check(int? offset, String? name, List<DartType> types) {
    if (offset == null || name == null) return;
    for (final element in types.expand(elementsIn)) {
      final uri = element.library?.uri;
      final layer = layerOf(uri);
      if (layer == Layer.service ||
          layer == Layer.serviceModel ||
          isFirebaseSdk(uri)) {
        rule.reportAtOffset(
          offset,
          name.length,
          diagnosticCode: ModelBoundary.leak,
          arguments: [element.name ?? ''],
        );
        return;
      }
    }
  }
}

class _NamingVisitor extends SimpleAstVisitor<void> {
  _NamingVisitor(this.rule, this.context);

  final ModelBoundary rule;
  final RuleContext context;

  @override
  void visitCompilationUnit(CompilationUnit node) {
    if (isGenerated(context)) return;
    for (final fragment in topLevelFragmentsOf(node.declaredFragment!)) {
      final element = fragment.element;
      final name = element.name;
      if (name == null || !element.isPublic) continue;
      if (element is! InterfaceElement && element is! TypeAliasElement) {
        continue;
      }
      if (!name.startsWith('Cloud')) {
        rule.reportAtOffset(
          fragment.nameOffset!,
          name.length,
          diagnosticCode: ModelBoundary.naming,
          arguments: [name],
        );
      }
    }
  }
}
