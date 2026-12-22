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

## Testing Providers
- テストの書き方（モックの方針・`ProviderContainer` の扱い）は [testing.md](./testing.md) に従う
