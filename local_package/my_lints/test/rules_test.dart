// test_reflective_loader は test_ で始まるメソッドだけを実行する
// ignore_for_file: non_constant_identifier_names

import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/utilities/package_config_file_builder.dart';
import 'package:analyzer_testing/analysis_rule/analysis_rule.dart';
import 'package:my_lints/src/rules/firebase_only_in_service.dart';
import 'package:my_lints/src/rules/layer_dependency.dart';
import 'package:my_lints/src/rules/model_boundary.dart';
import 'package:my_lints/src/rules/no_raw_color.dart';
import 'package:my_lints/src/rules/ui_model_location.dart';
import 'package:test_reflective_loader/test_reflective_loader.dart';

void main() {
  defineReflectiveSuite(() {
    defineReflectiveTests(LayerDependencyTest);
    defineReflectiveTests(FirebaseOnlyInServiceTest);
    defineReflectiveTests(ModelBoundaryTest);
    defineReflectiveTests(NoRawColorTest);
    defineReflectiveTests(UiModelLocationTest);
  });
}

/// 検査対象のファイルを、実際のパッケージ名と層のパスで置いて解析する。
abstract class _RuleTest extends AnalysisRuleTest {
  AbstractAnalysisRule get ruleUnderTest;

  static const _app = 'my_manga_editor';
  static const _data = 'my_manga_editor_data';

  @override
  void setUp() {
    rule = ruleUnderTest;
    newPackage('firebase_auth').addFile('lib/firebase_auth.dart', '''
class User { String get uid => ''; }
class FirebaseException implements Exception {}
''');
    super.setUp();
    writeTestPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: _app, rootPath: '$testPackageRootPath/app')
        ..add(name: _data, rootPath: '$testPackageRootPath/data'),
    );
    data('model/manga.dart', 'class Manga {}');
    data('service/firebase/model/cloud_manga.dart', 'class CloudManga {}');
    data('service/firebase/firebase_service.dart', 'class FirebaseService {}');
    data('repository/exceptions.dart', 'class AuthException {}');
    data('repository/manga_repository.dart', '''
class MangaRepository { void save() {} }
final mangaRepositoryProvider = MangaRepository();
''');
    data('my_manga_editor_data.dart', '''
export 'model/manga.dart';
export 'repository/manga_repository.dart';
''');
  }

  String app(String path, String content) =>
      newFile('$testPackageRootPath/app/lib/$path', content).path;

  String data(String path, String content) =>
      newFile('$testPackageRootPath/data/lib/$path', content).path;

  /// [path] で報告された箇所の文字列が [expected] と一致することを確かめる。
  Future<void> expectReported(String path, List<String> expected) async {
    final result = await resolveFile(path);
    final reported = [
      for (final d in result.diagnostics)
        if (d.diagnosticCode.lowerCaseName == ruleUnderTest.name)
          result.content.substring(d.offset, d.offset + d.length)
        else if (d.diagnosticCode.severity.name == 'ERROR')
          throw StateError('テストのコードが不正: ${d.message}'),
    ];
    if ('$reported' != '$expected') {
      throw StateError('期待: $expected\n実際: $reported');
    }
  }
}

@reflectiveTest
class LayerDependencyTest extends _RuleTest {
  @override
  AbstractAnalysisRule get ruleUnderTest => LayerDependency();

  void test_viewUsesRepository() async {
    final path = app('feature/manga/view/a.dart', '''
import 'package:my_manga_editor_data/repository/manga_repository.dart';
void f() => mangaRepositoryProvider.save();
''');
    await expectReported(path, [
      "'package:my_manga_editor_data/repository/manga_repository.dart'",
      'mangaRepositoryProvider',
      'save',
    ]);
  }

  void test_viewUsesRepositoryThroughBarrel() async {
    final path = app('feature/manga/page/a.dart', '''
import 'package:my_manga_editor_data/my_manga_editor_data.dart';
MangaRepository? r;
Manga? m;
''');
    await expectReported(path, ['MangaRepository']);
  }

  void test_viewUsesRepositoryReturnedByProvider() async {
    app('feature/manga/provider/p.dart', '''
import 'package:my_manga_editor_data/repository/manga_repository.dart';
final p = mangaRepositoryProvider;
''');
    final path = app('feature/manga/view/a.dart', '''
import 'package:my_manga_editor/feature/manga/provider/p.dart';
void f() => p.save();
''');
    await expectReported(path, ['save']);
  }

  void test_viewUsesAllowedLayers() async {
    app('feature/manga/provider/p.dart', 'final p = 1;');
    app('feature/manga/ui_model/u.dart', 'class U {}');
    final path = app('feature/manga/view/a.dart', '''
import 'package:my_manga_editor/feature/manga/provider/p.dart';
import 'package:my_manga_editor/feature/manga/ui_model/u.dart';
import 'package:my_manga_editor_data/model/manga.dart';
import 'package:my_manga_editor_data/repository/exceptions.dart';
Object f(Manga m, U u, AuthException e) => p;
''');
    await expectReported(path, []);
  }

  void test_docCommentIsNotReference() async {
    final path = app('feature/manga/view/a.dart', '''
import 'package:my_manga_editor_data/my_manga_editor_data.dart';
/// [MangaRepository] を参照。
Manga? m;
''');
    await expectReported(path, []);
  }

  void test_providerUsesView() async {
    app('feature/manga/view/v.dart', 'class V {}');
    final path = app('feature/manga/provider/p.dart', '''
import 'package:my_manga_editor/feature/manga/view/v.dart';
V? v;
''');
    await expectReported(path, [
      "'package:my_manga_editor/feature/manga/view/v.dart'",
      'V',
    ]);
  }

  void test_serviceUsesDomainModel() async {
    final path = data('service/a_service.dart', '''
import 'package:my_manga_editor_data/model/manga.dart';
Manga? m;
''');
    await expectReported(path, [
      "'package:my_manga_editor_data/model/manga.dart'",
      'Manga',
    ]);
  }

  void test_barrelExportsService() async {
    final path = data('my_manga_editor_data.dart', '''
export 'model/manga.dart';
export 'service/firebase/firebase_service.dart';
''');
    await expectReported(path, ["'service/firebase/firebase_service.dart'"]);
  }

  void test_compositionRootIsFree() async {
    final path = app('main.dart', '''
import 'package:my_manga_editor_data/service/firebase/firebase_service.dart';
FirebaseService? s;
''');
    await expectReported(path, []);
  }
}

@reflectiveTest
class FirebaseOnlyInServiceTest extends _RuleTest {
  @override
  AbstractAnalysisRule get ruleUnderTest => FirebaseOnlyInService();

  static const _source = '''
import 'package:firebase_auth/firebase_auth.dart';
User? u;
''';

  void test_repository() async {
    await expectReported(data('repository/a_repository.dart', _source), [
      "'package:firebase_auth/firebase_auth.dart'",
      'User',
    ]);
  }

  void test_leakedTypeWithoutImport() async {
    data('service/a_service.dart', _source);
    final path = data('repository/a_repository.dart', '''
import 'package:my_manga_editor_data/service/a_service.dart';
String? f() => u?.uid;
''');
    await expectReported(path, ['uid']);
  }

  void test_service() async {
    await expectReported(data('service/a_service.dart', _source), []);
  }

  void test_bootstrap() async {
    await expectReported(app('env_config.dart', _source), []);
    await expectReported(app('firebase_options_dev.dart', _source), []);
  }

  void test_router() async {
    await expectReported(app('router.dart', _source), [
      "'package:firebase_auth/firebase_auth.dart'",
      'User',
    ]);
  }
}

@reflectiveTest
class ModelBoundaryTest extends _RuleTest {
  @override
  AbstractAnalysisRule get ruleUnderTest => ModelBoundary();

  void test_publicApiLeaksServiceModel() async {
    final path = data('repository/a_repository.dart', '''
import 'package:my_manga_editor_data/model/manga.dart';
import 'package:my_manga_editor_data/service/firebase/firebase_service.dart';
import 'package:my_manga_editor_data/service/firebase/model/cloud_manga.dart';
class ARepository {
  ARepository(this._service);
  final FirebaseService _service;
  Stream<List<CloudManga>> leaked() => throw '';
  void leakedParameter(CloudManga m) {}
  CloudManga? get leakedGetter => null;
  Manga ok() => throw _service;
  CloudManga _private() => throw '';
  void use() => _private();
}
extension Leaked on CloudManga {}
''');
    await expectReported(path, [
      'leaked',
      'leakedParameter',
      'leakedGetter',
      'Leaked',
    ]);
  }

  void test_mapperMayExposeServiceModel() async {
    final path = data('repository/mapper/m.dart', '''
import 'package:my_manga_editor_data/service/firebase/model/cloud_manga.dart';
extension Conversion on CloudManga {}
''');
    await expectReported(path, []);
  }

  void test_serviceModelNaming() async {
    final path = data('service/firebase/model/a.dart', '''
class CloudOk {}
class EditLock {}
class _Private {}
Object f() => _Private();
''');
    await expectReported(path, ['EditLock']);
  }
}

@reflectiveTest
class NoRawColorTest extends _RuleTest {
  @override
  AbstractAnalysisRule get ruleUnderTest => NoRawColor();

  static const _source = '''
import 'package:flutter/material.dart';
final a = Colors.red;
const b = Color(0xFF000000);
''';

  @override
  void setUp() {
    super.setUp();
    newFile('$testPackageRootPath/flutter/lib/material.dart', '''
class Color { const Color(int value); }
class Colors { static const red = Color(1); }
''');
    writeTestPackageConfig(
      PackageConfigFileBuilder()
        ..add(name: _RuleTest._app, rootPath: '$testPackageRootPath/app')
        ..add(name: 'flutter', rootPath: '$testPackageRootPath/flutter'),
    );
  }

  void test_view() async {
    await expectReported(app('feature/manga/view/a.dart', _source), [
      'Colors',
      'Color(0xFF000000)',
    ]);
  }

  void test_theme() async {
    await expectReported(app('theme/a.dart', _source), []);
  }
}

@reflectiveTest
class UiModelLocationTest extends _RuleTest {
  @override
  AbstractAnalysisRule get ruleUnderTest => UiModelLocation();

  static const _source = '''
const freezed = 1;
const immutable = 1;
class Widget {}
@freezed
class Filter {}
@immutable
class DragData {}
@immutable
class Label extends Widget {}
class Helper {}
enum Action { a }
''';

  void test_view() async {
    await expectReported(app('feature/manga/view/a.dart', _source), [
      'Filter',
      'DragData',
    ]);
  }

  void test_uiModel() async {
    await expectReported(app('feature/manga/ui_model/a.dart', _source), []);
  }
}
