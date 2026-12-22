---
paths:
  - "test/**"
  - "local_package/**/test/**"
  - "test_rules/**"
  - "firestore.rules"
---

# Testing

## モックの方針

- モックは最小限にする。まず本物のオブジェクトで書き、差し替えるのは外部 (Firestore・Auth・通信) との境界か、本物を組み立てるとテストの狙いがぼやける依存だけにする
- 値を流し込むだけで足りるなら、モックを作らず `xxxProvider.overrideWith` で渡す。Firestore は `FakeFirebaseFirestore` を使う
- モックが必要なら mockito の `@GenerateNiceMocks` で生成する。`extends Fake` などの手書きのモックは新しく作らない
- `MangaId` / `DeltaId` などの extension type を返すメソッドは、mockito が既定値を作れず生成で詰まる。`MockSpec` の `fallbackGenerators` に既定値を返す関数を渡す ([manga_providers_test.dart](../../test/feature/manga/provider/manga_providers_test.dart))
- `test/feature/` に残る手書きの Fake (`_FakeMangaRepository` など) は手本にしない

## 何を差し替えるか (レイヤーごと)

| テスト対象 | 差し替えるもの | 例 |
|---|---|---|
| Widget / Notifier / Provider (`test/feature/`) | Provider の入力だけなら `xxxProvider.overrideWith`。Repository の呼び出しが絡むときは、生成した `MockMangaRepository` を `mangaRepositoryProvider.overrideWithValue` で渡す | [tag_providers_test.dart](../../test/feature/manga/provider/tag_providers_test.dart), [manga_providers_test.dart](../../test/feature/manga/provider/manga_providers_test.dart) |
| Repository (`my_manga_editor_data/test/repository/`) | `FirebaseService` / `AuthService` / `ConnectivityService` を mockito の `@GenerateNiceMocks` で | [manga_repository_tags_test.dart](../../local_package/my_manga_editor_data/test/repository/manga_repository_tags_test.dart) |
| Service (`my_manga_editor_data/test/service/`) | Firestore は `FakeFirebaseFirestore`、`FirebaseAuth` / `User` は mockito。書き込み結果は実際のドキュメントを読んで確かめる | [firebase_service_tags_test.dart](../../local_package/my_manga_editor_data/test/service/firebase_service_tags_test.dart) |
| スキーマ移行 (`test/data_migration/`) | `FakeFirebaseFirestore` に fixture の生ドキュメントを書いて読み戻す | [schema_version_fixture_test.dart](../../test/data_migration/schema_version_fixture_test.dart) |

- スタブするのはテストが使うメソッドだけにする。失敗系は同じモックに `thenThrow` や `Stream.error` を返させて再現する
- mockito の生成ファイル (`*.mocks.dart`) は `@GenerateNiceMocks` を変えたら `build_runner` で再生成する ([code-generation.md](./code-generation.md))

## ProviderContainer

- テスト (または `setUp`) ごとに新しく作り、`addTearDown(container.dispose)` で破棄する
- テスト内で作った `StreamController` も `addTearDown` で閉じる

## Widget テスト

- Quill エディタを含む Widget (`MangaPageWidget` など) は重いので、検証したい導線 (ボタン → SnackBar など) だけを持つ最小の画面を `_host(...)` として組み、`ProviderScope` の overrides で依存を渡す。何を検証していないかをコメントに書く
- Quill を含む画面をそのまま pump するときは `FlutterQuillLocalizations.localizationsDelegates` を `MaterialApp` に渡す

## スキーマ変更

- 変更**前**の版の生ドキュメントを `test/data_migration/fixtures/<model>/` に JSON で足す (`v<N>_<状態>.json`)。手順の全体は [data-layer.md](./data-layer.md) の「Schema Migration」

## `firestore.rules`

- [test_rules/firestore_rules.test.mjs](../../test_rules/firestore_rules.test.mjs) を `mise run test-rules` で流す (Java と `npm ci` が要る)。`FakeFirebaseFirestore` はルールを評価しないので、権限はここでだけ確かめられる
- ルールを変えたら、許可される操作と拒否される操作 (他人・未ログイン) の両方を足す
