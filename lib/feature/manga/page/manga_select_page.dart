import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:my_manga_editor_data/model/manga.dart';
import 'package:my_manga_editor/feature/app_info/view/app_info_dialog.dart';
import 'package:my_manga_editor/feature/manga/provider/manga_creator.dart';
import 'package:my_manga_editor/feature/manga/provider/tag_providers.dart';
import 'package:my_manga_editor/feature/manga/ui_model/tag_filter.dart';
import 'package:my_manga_editor/feature/manga/view/kanban_column.dart';
import 'package:my_manga_editor/feature/manga/view/kanban_card.dart';
import 'package:my_manga_editor/feature/manga/view/tag_filter_bar.dart';
import 'package:my_manga_editor/router.dart';
import 'package:my_manga_editor/theme/breakpoints.dart';

class MangaSelectPage extends ConsumerWidget {
  const MangaSelectPage({super.key});

  static const _columns = [
    (status: MangaStatus.idea, title: 'アイデア'),
    (status: MangaStatus.inProgress, title: '制作中'),
    (status: MangaStatus.complete, title: '完成'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mangaList = ref.watch(filteredMangaListProvider);

    final mangaByStatus = <MangaStatus, List<Manga>>{
      for (final status in MangaStatus.values)
        status: mangaList.where((m) => m.status == status).toList(),
    };

    return Scaffold(
      appBar: AppBar(
        title: const Text('漫画を選択'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: '新規作成',
            onPressed: () async {
              // タグで絞り込んでいる最中の新規作成は、そのタグを付けて作る。
              // 作った直後に一覧から消えて見えなくなるのを避けるため。
              final filter = ref.read(tagFilterProvider);
              final mangaId =
                  await ref.read(mangaCreatorProvider.notifier).create(
                        tags: filter is TagFilterTag ? [filter.name] : const [],
                      );
              if (context.mounted) {
                ref.read(routerProvider).go('/manga/${mangaId.id}');
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'このアプリについて',
            onPressed: () => showAppInfoDialog(context),
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const TagFilterBar(),
          Expanded(
            child: isCompactWidth(context)
                ? _CompactBoard(columns: _columns, mangaByStatus: mangaByStatus)
                : _WideBoard(columns: _columns, mangaByStatus: mangaByStatus),
          ),
        ],
      ),
    );
  }
}

typedef _Column = ({MangaStatus status, String title});

/// 状態ごとの列を横に並べ、カードをドラッグして列の間を動かす
class _WideBoard extends StatelessWidget {
  const _WideBoard({required this.columns, required this.mangaByStatus});

  final List<_Column> columns;
  final Map<MangaStatus, List<Manga>> mangaByStatus;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final column in columns)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: KanbanColumn(
                  status: column.status,
                  title: column.title,
                  mangaList: mangaByStatus[column.status] ?? [],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// スマホ幅では列を横に並べる幅が無いので、状態をタブで切り替えて 1 列ずつ見せる。
/// 状態の変更はドラッグではなくカードのメニューから行う
class _CompactBoard extends StatelessWidget {
  const _CompactBoard({required this.columns, required this.mangaByStatus});

  final List<_Column> columns;
  final Map<MangaStatus, List<Manga>> mangaByStatus;

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: columns.length,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TabBar(
            tabs: [
              for (final column in columns)
                Tab(
                  text:
                      '${column.title} ${mangaByStatus[column.status]?.length ?? 0}',
                ),
            ],
          ),
          Expanded(
            child: TabBarView(
              children: [
                for (final column in columns)
                  _CompactColumn(
                    title: column.title,
                    mangaList: mangaByStatus[column.status] ?? [],
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CompactColumn extends StatelessWidget {
  const _CompactColumn({required this.title, required this.mangaList});

  final String title;
  final List<Manga> mangaList;

  @override
  Widget build(BuildContext context) {
    if (mangaList.isEmpty) {
      final theme = Theme.of(context);
      return Center(
        child: Text(
          '「$title」の作品はありません',
          style: theme.textTheme.bodyMedium
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.symmetric(vertical: 8),
      itemCount: mangaList.length,
      // メニューを開いている間に一覧が並び替わっても、開いたカードの作品を操作するよう作品で区別する
      itemBuilder: (context, index) => KanbanCard(
        key: ValueKey(mangaList[index].id),
        manga: mangaList[index],
        compact: true,
      ),
    );
  }
}
