import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/syntactic_entity.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';

Uri? libraryUriOf(RuleContext context) => context.libraryElement?.uri;

bool isGenerated(RuleContext context) {
  final path = context.currentUnit?.file.path ?? '';
  return path.endsWith('.g.dart') ||
      path.endsWith('.freezed.dart') ||
      path.endsWith('.mocks.dart');
}

/// コード中の名前と import / export を、参照先のライブラリとともに通知する。
///
/// 参照先は定義元で判定するので、まとめ用ファイル経由の参照も拾う。
class ReferenceVisitor extends SimpleAstVisitor<void> {
  ReferenceVisitor(this.context, this.onReference);

  final RuleContext context;
  final void Function(SyntacticEntity node, Uri uri) onReference;

  void _check(SyntacticEntity node, Element? element) {
    final uri = element?.library?.uri;
    if (uri != null && !isGenerated(context)) onReference(node, uri);
  }

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (node.inDeclarationContext() ||
        node.thisOrAncestorOfType<Comment>() != null ||
        node.thisOrAncestorOfType<Directive>() != null) {
      return;
    }
    _check(node, node.element ?? _assignedElement(node));
  }

  @override
  void visitNamedType(NamedType node) {
    if (node.thisOrAncestorOfType<Comment>() != null) return;
    _check(node.name, node.element);
  }

  @override
  void visitImportDirective(ImportDirective node) =>
      _check(node.uri, node.libraryImport?.importedLibrary);

  @override
  void visitExportDirective(ExportDirective node) =>
      _check(node.uri, node.libraryExport?.exportedLibrary);

  static Element? _assignedElement(SimpleIdentifier node) {
    final parent = node.parent;
    final target = parent is PrefixedIdentifier || parent is PropertyAccess
        ? parent
        : node;
    final assignment = target?.parent;
    return assignment is AssignmentExpression &&
            assignment.leftHandSide == target
        ? assignment.writeElement
        : null;
  }
}

/// [type] とその型引数・関数の引数と戻り値に現れる、すべての宣言。
Iterable<Element> elementsIn(DartType? type) sync* {
  if (type?.alias case final alias?) {
    yield alias.element;
    for (final argument in alias.typeArguments) {
      yield* elementsIn(argument);
    }
  }
  switch (type) {
    case InterfaceType():
      yield type.element;
      for (final argument in type.typeArguments) {
        yield* elementsIn(argument);
      }
    case FunctionType():
      yield* elementsIn(type.returnType);
      for (final parameter in type.formalParameters) {
        yield* elementsIn(parameter.type);
      }
    case RecordType():
      for (final field in [...type.positionalFields, ...type.namedFields]) {
        yield* elementsIn(field.type);
      }
  }
}

Iterable<Fragment> topLevelFragmentsOf(LibraryFragment unit) => [
  ...unit.classes,
  ...unit.enums,
  ...unit.extensions,
  ...unit.extensionTypes,
  ...unit.functions,
  ...unit.getters,
  ...unit.mixins,
  ...unit.setters,
  ...unit.topLevelVariables,
  ...unit.typeAliases,
];
