const appPackage = 'my_manga_editor';
const dataPackage = 'my_manga_editor_data';

/// 設計上の層。依存の向きは docs/design/architecture.md の「レイヤー構造」と揃える。
enum Layer {
  view('View'),
  provider('Provider'),
  uiModel('UI モデル'),
  repository('Repository'),
  repositoryMapper('Repository 内部の変換処理'),
  repositoryException('Repository の例外'),
  service('Service'),
  serviceModel('Service 用モデル'),
  domainModel('ドメインモデル'),
  dataApi('データ層の公開ファイル');

  const Layer(this.label);

  final String label;

  bool canUse(Layer other) => _allowed[this]!.contains(other);

  static const _allowed = <Layer, Set<Layer>>{
    view: {view, provider, uiModel, domainModel, repositoryException, dataApi},
    provider: {
      provider,
      uiModel,
      repository,
      repositoryException,
      domainModel,
      dataApi,
    },
    uiModel: {uiModel, domainModel},
    repository: {
      repository,
      repositoryMapper,
      repositoryException,
      service,
      serviceModel,
      domainModel,
    },
    repositoryMapper: {
      repositoryMapper,
      repositoryException,
      service,
      serviceModel,
      domainModel,
    },
    repositoryException: {repositoryException, domainModel},
    service: {service, serviceModel},
    serviceModel: {serviceModel},
    domainModel: {domainModel},
    dataApi: {repository, repositoryException, domainModel},
  };
}

/// 層に属さないライブラリ (main.dart・router.dart・共通 Widget・外部パッケージなど) は null。
Layer? layerOf(Uri? uri) {
  if (uri == null || !uri.isScheme('package')) return null;
  final [package, ...path] = uri.pathSegments;
  return switch ((package, path)) {
    (appPackage, ['feature', _, 'page' || 'view', ...]) => Layer.view,
    (appPackage, ['feature', _, 'provider', ...]) => Layer.provider,
    (appPackage, ['feature', _, 'ui_model', ...]) => Layer.uiModel,
    (dataPackage, ['my_manga_editor_data.dart']) => Layer.dataApi,
    (dataPackage, ['repository', 'exceptions.dart']) =>
      Layer.repositoryException,
    (dataPackage, ['repository', 'mapper', ...]) => Layer.repositoryMapper,
    (dataPackage, ['repository', ...]) => Layer.repository,
    (dataPackage, ['service', 'model', ...]) ||
    (dataPackage, ['service', _, 'model', ...]) => Layer.serviceModel,
    (dataPackage, ['service', ...]) => Layer.service,
    (dataPackage, ['model', ...]) => Layer.domainModel,
    _ => null,
  };
}

/// Firebase / Google サインインの SDK (platform interface などの関連パッケージを含む) か。
bool isFirebaseSdk(Uri? uri) {
  if (uri == null || !uri.isScheme('package')) return false;
  final package = uri.pathSegments.first;
  return package.startsWith('cloud_firestore') ||
      package.startsWith('firebase_') ||
      package.startsWith('google_sign_in') ||
      package == '_flutterfire_internals';
}
