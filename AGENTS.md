# AGENTS.md

This file provides guidance to coding agents when working with code in this repository.

## Project Overview

**My Manga Editor** — Flutter desktop / Web app for manga plot editing.
Pages have 3 editing areas: memo, dialogue (セリフ), stage direction (ト書き). Exports dialogue text for ClipStudio Paint integration.

## Development Commands

```bash
# Setup (requires mise: https://mise.jdx.dev/)
mise i

# Run
flutter run
flutter run --dart-define=ENV=prod                 # switch Firebase project (default: dev)

# Code generation (REQUIRED after model/provider changes)
dart run build_runner build -d                                # root package
cd local_package/my_manga_editor_data && dart run build_runner build -d && cd -  # data package

# Quality
mise run analyze                                   # flutter analyze は設計規約の違反を見逃すので使わない
flutter test
flutter test test/feature/manga/provider/manga_providers_test.dart  # single test
mise run test-rules                                # firestore.rules (要 npm ci)
```

## Architecture (Summary)

```
UI (lib/feature/) → Riverpod Notifier → Repository → Service → Firestore
```

- **Root package** (`lib/`) — UI 層。`feature/` 配下を機能別に分割（中心は `manga`。ほかに `auth`・`splash`・`update_gate`・`app_config`・`app_info`・`app_notice`）
- **`my_manga_editor_data`** (`local_package/`) — データ層。`repository/ service/ model/` の3層
- **`my_manga_editor_common`** (`local_package/`) — 共有ユーティリティ（logger）
- **`my_lints`** (`local_package/`) — 設計規約を検査する analyzer plugin

詳細は **[docs/design/architecture.md](docs/design/architecture.md)** を参照（全体俯瞰・レイヤー構造・技術スタック）。

## 検証とレビュー

- コミット・PR の前に `verify` スキル ([.claude/skills/verify/SKILL.md](.claude/skills/verify/SKILL.md)) で format・analyze・test・コード生成の漏れを確認する。コマンドの出力を見ずに「通った」と報告しない
- テストを削除する・skip する・期待値を実装に合わせて書き換える、で通さない。テストのほうが間違っていると判断したら、直さずに根拠を添えて報告する
- PR を作る前に `/code-review high` を実行し、指摘に対応する。スキーマ移行・`firestore.rules`・認証に触れる変更では、加えて `/code-review ultra` の実行をユーザーに提案する（有料で、起動できるのはユーザーだけ）
- PR を開くと `claude-review.yml` が 1 回だけ AI レビューを付ける。手元のレビューの代わりにはしない
- レビューで必ず見る観点 (詳細は [.claude/rules/data-layer.md](.claude/rules/data-layer.md)):
  - Firestore のスキーマ変更は expand-contract。旧フィールドを消さない、過去の移行ステップを編集しない、変更前の fixture を足す
  - `FieldValue` など `cloud_firestore` の型を Service の外に出さない
  - 順序を持たない配列フィールド (`tags` など) は read-modify-write せず `arrayUnion` / `arrayRemove` で更新する
  - `firestore.rules` と認証まわりは、他人のデータに触れられる経路ができていないか
- `.dart` の整形は PostToolUse hook ([.claude/hooks/dart-format.sh](.claude/hooks/dart-format.sh)) が Edit / Write での編集のたびに行う。シェルで書き換えた分は `verify` の format 確認で拾う
- 作業を終えるときに Stop hook ([.claude/hooks/stop-analyze.sh](.claude/hooks/stop-analyze.sh)) が、未コミットの `.dart` の変更があるパッケージを `scripts/analyze.sh` で解析し、失敗していれば差し戻す。test は走らないので `verify` の代わりにはならない
- 層の依存・Firebase SDK の置き場所・モデルの境界・色の直書きは `my_lints` が検査する ([ルール一覧](docs/design/architecture.md#設計規約の検査))。`// ignore:` で黙らせず、設計に合わせて直す。ルールのほうが誤りだと判断したら、直さずに根拠を添えて報告する
- 本番に触れるコマンドは [.claude/settings.json](.claude/settings.json) の `permissions.ask` で確認が出る (文字列の照合なので、載っていない書き方では出ない)。本番を触る `mise` タスクは名前を `-prod` で終わらせるか、`ask` に足す
- この仕組みの全体像と今後の導入計画は [docs/notes/ai-dev-flow.md](docs/notes/ai-dev-flow.md)

## Reference Documentation

作業対象に応じて以下を必ず参照する。

| 作業対象 | 参照ドキュメント |
|---|---|
| リリース・バックアップ・ロールバック | [docs/release.md](docs/release.md) |
| **利用者から見て何かが変わる変更を入れたとき** | [CHANGELOG.md](CHANGELOG.md) の `## [Unreleased]` に利用者の言葉で追記する（[書き方](docs/release.md#リリースノートを書く)）|
| 機能 spec の作成・更新時 | [docs/spec/README.md](docs/spec/README.md) |
| 全体アーキテクチャ・レイヤー構造 | [docs/design/architecture.md](docs/design/architecture.md) |
| ドメインモデル / Firestore スキーマ | [docs/design/data-model.md](docs/design/data-model.md) |
| `@freezed` / `@riverpod` を含む `.dart` 編集時 | [.claude/rules/code-generation.md](.claude/rules/code-generation.md) |
| `local_package/my_manga_editor_data/**` 編集時 | [.claude/rules/data-layer.md](.claude/rules/data-layer.md) |
| Riverpod Provider 追加時 | [.claude/rules/providers.md](.claude/rules/providers.md) |
| テストの追加・変更時、`firestore.rules` 編集時 | [.claude/rules/testing.md](.claude/rules/testing.md) |
| `lib/router.dart` / 画面追加時 | [.claude/rules/routing.md](.claude/rules/routing.md) |
| 画面の見た目（余白・色・紙の描き方）に触れるとき | [.claude/rules/ui-design.md](.claude/rules/ui-design.md) |
| `.github/workflows/**` 編集時 | [.claude/rules/ci.md](.claude/rules/ci.md) |
