import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/error/error.dart';
import 'package:my_lints/src/ast_utils.dart';
import 'package:my_lints/src/layer.dart';

class FirebaseOnlyInService extends AnalysisRule {
  FirebaseOnlyInService()
    : super(
        name: code.lowerCaseName,
        description: 'Firebase / Google サインインの SDK を Service の中に閉じ込める。',
      );

  static const code = LintCode(
    'firebase_only_in_service',
    'Firebase / Google サインインの SDK を Service の外で使っています。',
    correctionMessage: 'Service でラップし、SDK の型や例外を外に出さないでください。',
    severity: DiagnosticSeverity.ERROR,
  );

  /// 起動時の初期化だけは Service の外で SDK に触れる。
  static final _bootstrap = RegExp(
    '^package:$appPackage/'
    r'(main|env_config|firebase_options\w*)\.dart$',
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
    if (!const {appPackage, dataPackage}.contains(uri.pathSegments.first)) {
      return;
    }
    final layer = layerOf(uri);
    if (layer == Layer.service ||
        layer == Layer.serviceModel ||
        _bootstrap.hasMatch('$uri')) {
      return;
    }
    final visitor = ReferenceVisitor(context, (node, uri) {
      if (isFirebaseSdk(uri)) reportAtOffset(node.offset, node.length);
    });
    registry
      ..addSimpleIdentifier(this, visitor)
      ..addNamedType(this, visitor)
      ..addImportDirective(this, visitor)
      ..addExportDirective(this, visitor);
  }
}
