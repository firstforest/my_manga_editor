---
name: verify
description: 変更したパッケージの format・analyze・test・コード生成の漏れをまとめて確認し、PR を作る前ならそのまま /code-review までつなぐ。コミットする前、PR を作る前、「確認して」「テスト通る？」「CI 通りそう？」と聞かれたときに使う。
---

# verify

コミット・PR の前に、CI (`.github/workflows/ci.yml`) で落ちる変更を手元で止める。

## 1. 変更範囲を把握する

```bash
git diff --name-only origin/develop...HEAD
git diff --name-only HEAD
git ls-files --others --exclude-standard
```

3 つの出力を合わせたファイル一覧から、確認するパッケージを決める。

| 変更ファイルのパス | パッケージ |
|---|---|
| `lib/`, `test/`, `pubspec.yaml` | ルート (`.`) |
| `local_package/my_manga_editor_data/` | データ層 |
| `local_package/my_manga_editor_common/` | 共通 |
| `local_package/my_lints/` | 設計規約の lint |

データ層・共通はルートから import されているので、そのどちらかを変えたらルートも確認する。
`my_lints` を変えたら、ルートとデータ層の解析もやり直す。
`firestore.rules` / `test_rules/` / `package.json` / `package-lock.json` を変えたら、手順 3 の rules のテストを流す。
`.dart`・`pubspec.yaml`・上の 4 つのどれも変えていなければ、何もせず「確認不要」と報告して終わる。

## 2. コード生成の漏れを直す

変更した `.dart` に `@freezed` / `@riverpod` / `@Riverpod(` / `@JsonSerializable` / `@GenerateNiceMocks`
が含まれるか、`part '*.g.dart'` / `part '*.freezed.dart'` を持つなら、そのパッケージで

```bash
dart run build_runner build -d
```

を実行する ([.claude/rules/code-generation.md](../../rules/code-generation.md))。
実行後に生成ファイルの差分が出たら、生成し忘れていたということ。差分をコミット対象に含め、報告に書く。

## 3. format・analyze・test

対象パッケージごとに、そのディレクトリで実行する (`flutter test` はカレントパッケージしか見ない。`my_lints` では `dart test`)。

```bash
dart format --output=none --set-exit-if-changed lib test
flutter test
```

解析はリポジトリのルートで、対象パッケージのパスを渡して実行する (省略すると全パッケージ)。
`flutter analyze` は設計規約の違反を見逃すので使わない。

```bash
scripts/analyze.sh . local_package/my_manga_editor_data
```

`my_lints`・`scripts/analyze.sh`・Dart SDK の版を変えたら `scripts/analyze.sh --self-test` も実行する。

rules のテスト (対象のときだけ、リポジトリのルートで。先に `npm ci` で lock ファイルどおりに入れ直す。
mise の Node と違う版の npm で lock ファイルを作ると CI の `npm ci` が落ちるので、npm は `mise exec --` を付けて呼ぶ):

```bash
mise exec -- npm ci
mise run test-rules
```

format で差分が出たら `dart format lib test` で整形し、差分をコミット対象に含める。

失敗したら原因を直して再実行する。直すときの禁止事項:

- テストを削除する・skip する・期待値を実装に合わせて書き換える、で通さない
- テストのほうが間違っていると判断したら、直さずにその根拠を報告してユーザーに判断を仰ぐ

## 4. 利用者向けの記録

`lib/` の変更が利用者から見える振る舞いを変えているのに、`CHANGELOG.md` の `## [Unreleased]` が
更新されていなければ指摘する ([書き方](../../../docs/release.md#リリースノートを書く))。
失敗扱いにはしない。

## 5. 報告

次の形で報告する。**コマンドの出力を見ずに「通った」と書かない**。

```
| 確認 | パッケージ | 結果 |
|---|---|---|
| build_runner | data | 差分なし |
| format | root | 差分なし |
| analyze | root | No issues found |
| test | root | All tests passed (114) |
| rules | - | pass 18 / fail 0 |
| CHANGELOG | - | 追記済み |
```

失敗が残っている場合は、失敗したコマンドとエラー出力の要点を添える。

## 6. レビュー (PR を作る前だけ)

PR を作る前に呼ばれたときは、1〜5 がすべて通ってから続けて `/code-review high` を実行する。
スキーマ移行・`firestore.rules`・認証に触れる変更では、報告の中で `/code-review ultra` の実行をユーザーに提案する (AGENTS.md の「検証とレビュー」)。

- 指摘に対応したらコードが変わるので、1〜5 をやり直してから PR を作る
- 対応しない指摘は、理由を PR 本文の「リスクと戻し方」に書く
- 報告には、指摘の件数と、対応した・しなかったの内訳を添える
