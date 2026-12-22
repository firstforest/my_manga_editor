---
paths:
  - "local_package/my_manga_editor_data/**"
---

# Data Layer (my_manga_editor_data)

## Code Generation
このパッケージは独立した `build_runner` を持つ。コード生成全般のルールは [code-generation.md](./code-generation.md) を参照。

## Firestore Schema
```
users/{userId}/mangas/{mangaId}           → CloudManga (name, startPageDirection, editLock, tags)
users/{userId}/mangas/{mangaId}/pages/    → CloudMangaPage (pageIndex, memoDeltaId, sceneUnits)
users/{userId}/mangas/{mangaId}/deltas/   → CloudDelta (ops, fieldName, pageId?)
```

Deltas are stored in a **separate `deltas` subcollection** (not embedded in parent documents). Each CloudDelta has a `fieldName` ('ideaMemo', 'memoDelta', 'stageDirectionDelta', 'dialoguesDelta') and optional `pageId` for page-level deltas.

セリフとト書きの Delta は `sceneUnits` の各要素 (`{dialoguesDeltaId, stageDirectionDeltaId}`) から参照する。ページ直下の `dialoguesDeltaId` / `stageDirectionDeltaId` は v1 の旧フィールドで、読み取り専用。

## Schema Migration (スキーマ変更時の必須手順)

各 Cloud モデル (`CloudManga` / `CloudMangaPage` / `CloudDelta`) はドキュメントに `schemaVersion` を持つ（フィールドなし = v1）。読み込みは `fromFirestore` の**単方向アップグレードチェーン**で最新版へ lazy migration する。背景は [docs/notes/firestore-schema-migration.md](../../docs/notes/firestore-schema-migration.md) を参照。

スキーマを変更するときは以下を**すべて**行うこと:

1. 対象モデルの `schemaVersion` 定数をインクリメントする
2. `fromFirestore` に `if (version < N) data = _migrateVN-1ToVN(data);` ステップを**追記**する。**過去の移行ステップは絶対に編集しない**
3. expand-contract を守る: **旧フィールドは削除しない**（書き込みは `set(merge: true)` / `update()` で旧フィールドを物理削除しない。モデル上は `@JsonKey(includeToJson: false)` で読み取り専用として残す）。旧フィールドが参照するドキュメントの削除も避ける。旧フィールドの削除（contract）は旧クライアントの消滅を確認した後の別リリースで行う
4. 変更**前**の版の生ドキュメントを `test/data_migration/fixtures/<model>/` に fixture (JSON) として追加し、`test/data_migration/` のテストが全件パスすることを確認する
5. [docs/design/data-model.md](../../docs/design/data-model.md) の「スキーマバージョン履歴」表を更新する

## Domain Model ID Types (Extension Types)
Defined in `model/manga.dart`:
- `MangaId(String)`, `MangaPageId(String)`, `DeltaId(String)` — type-safe ID wrappers
- Domain models (`Manga`, `MangaPage`) reference Deltas by `DeltaId`, not by Delta objects

## Repository Pattern
- `MangaRepository` (keepAlive Riverpod provider) handles all data operations
- Maintains `_pageToMangaMap` for MangaPageId → MangaId reverse lookups
- Connectivity monitoring via `ConnectivityService` (`connectivity_plus`); it only publishes online status through `watchOnlineStatus`
- Converts between `CloudManga`/`CloudMangaPage`/`CloudDelta` (Firestore) and `Manga`/`MangaPage` (domain)

## モデルの境界

- ドメインモデルは `model/`、Service 用モデルは `service/firebase/model/` に置き、名前を `Cloud` で始める
- 変換は Repository だけが行い、`repository/mapper/` に置く。Repository の公開 API に Service 用モデルや Firebase の型を出さない
- Service は `FirebaseException` などの SDK の例外を自前の例外 (`FirebaseServiceException` / `AuthServiceException`) に包み、Repository が `repository/exceptions.dart` の例外に変換する
- `my_manga_editor_data.dart` から Service と Service 用モデルを export しない

## 配列フィールドの更新

`CloudManga.tags` のような順序を持たない配列フィールドは、**配列全体を read-modify-write しない**。
2 端末が別の要素を同時に足すと後勝ちで片方が消えるため、
`FieldValue.arrayUnion` / `arrayRemove` による差分操作を使う
(`FirebaseService.addMangaTag` / `removeMangaTag`)。

`FieldValue` は `cloud_firestore` の型なので Service の外へ出さない。
Repository は `updateManga` に `FieldValue` を詰めた Map を渡すのではなく、
Service の専用メソッドを呼ぶ。

`CloudMangaPage.sceneUnits` は並び順を持ち、`arrayUnion` / `arrayRemove` では挿入や並べ替えを表せないため、
Repository がページを読んで配列全体を書き戻す。同じページを 2 端末が同時に変えると後勝ちになるので、
書き戻す直前に最新のページを読み、読んでから書くまでの間に他の処理を挟まない。

## Edit Lock System
- `LockManager` implements a per-manga lock via Firestore transactions. アプリからは呼ばれていないので、同時編集が防がれている前提で書かない
- Lock duration: 60s, heartbeat: 30s, tracked by device ID
- `CloudEditLock` embedded in CloudManga document
