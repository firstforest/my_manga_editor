---
paths:
  - "lib/feature/**"
  - "local_package/my_manga_editor_data/lib/repository/**"
  - "local_package/my_manga_editor_data/lib/service/**"
---

# Riverpod Provider Patterns

- `@riverpod` (function-style) for streams/futures: `allMangaList`, `mangaPageIdList`, `onlineStatus`
- `@Riverpod(keepAlive: true)` for persistent state: `MangaRepository`, `ConnectivityService`
- `@riverpod` class notifiers for complex UI state: `TagFilterNotifier`
- View は Repository を直接読まない。状態を持たない操作も Notifier に置く: `AuthActions`, `MangaCreator`
- UI 用のデータクラス (`@freezed` / `@immutable`) は `lib/feature/<機能>/ui_model/` に置く: `TagFilter`

## Testing Providers
- テストの書き方（モックの方針・`ProviderContainer` の扱い）は [testing.md](./testing.md) に従う
