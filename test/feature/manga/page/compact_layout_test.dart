// スマホ幅 (600 未満) の配置を確かめる。
//
// - 作品一覧: 状態ごとの列をタブに切り替え、状態の変更と削除をカードのメニューから行える
// - 編集画面: 画面からはみ出さず (RenderFlex overflow が出ない)、カットの追加ボタンが出る
//
// ドラッグでの並べ替え・長押しの遅延は検証していない。

import 'package:flutter/material.dart';
import 'package:flutter_quill/flutter_quill.dart';
import 'package:flutter_quill/quill_delta.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:my_manga_editor/feature/manga/page/manga_edit_page.dart';
import 'package:my_manga_editor/feature/manga/page/manga_select_page.dart';
import 'package:my_manga_editor/feature/manga/provider/manga_providers.dart';
import 'package:my_manga_editor/feature/manga/view/kanban_column.dart';
import 'package:my_manga_editor_data/model/manga.dart';
import 'package:my_manga_editor_data/repository/manga_repository.dart';

/// 一覧と編集画面の表示 (get/watch 系)、状態の変更 (updateMangaStatus)、
/// 削除 (deleteManga)、欄の保存 (saveDelta) だけを受ける Fake
class _FakeMangaRepository extends Fake implements MangaRepository {
  _FakeMangaRepository(this.mangaList, {this.initialDeltas = const {}});

  final List<Manga> mangaList;

  /// 欄ごとの最初の中身。指定の無い欄は空
  final Map<String, Delta> initialDeltas;
  final statusUpdates = <(MangaId, MangaStatus)>[];
  final deleted = <MangaId>[];

  @override
  Stream<List<Manga>> watchAllMangaList() => Stream.value(mangaList);

  @override
  Stream<Manga?> getMangaStream(MangaId id) =>
      Stream.value(mangaList.firstWhere((m) => m.id == id));

  @override
  Stream<Delta?> getDeltaStream(MangaId mangaId, DeltaId deltaId) =>
      Stream.value(initialDeltas[deltaId.id] ?? Delta());

  @override
  Future<void> saveDelta(MangaId mangaId, DeltaId deltaId, Delta delta) async {}

  @override
  Stream<List<MangaPageId>> watchAllMangaPageIdList(MangaId mangaId) =>
      Stream.value([MangaPageId('p1')]);

  @override
  Stream<MangaPage?> getMangaPageStream(MangaPageId pageId) => Stream.value(
        MangaPage(
          id: pageId,
          mangaId: mangaList.first.id,
          memoDeltaId: DeltaId('memo-$pageId'),
          sceneUnits: [
            for (var i = 0; i < 2; i++)
              SceneUnit(
                dialoguesDeltaId: DeltaId('d-$pageId-$i'),
                stageDirectionDeltaId: DeltaId('s-$pageId-$i'),
              ),
          ],
        ),
      );

  @override
  Stream<bool> watchOnlineStatus() => Stream.value(true);

  @override
  Future<void> updateMangaStatus(MangaId id, MangaStatus status) async {
    statusUpdates.add((id, status));
  }

  @override
  Future<void> deleteManga(MangaId id) async {
    deleted.add(id);
  }
}

Manga _manga(String id, MangaStatus status, {List<String> tags = const []}) =>
    Manga(
      id: MangaId(id),
      name: '作品$id',
      startPage: MangaStartPage.left,
      ideaMemoDeltaId: DeltaId('idea-$id'),
      status: status,
      tags: tags,
    );

Future<void> _pump(
  WidgetTester tester,
  _FakeMangaRepository repository,
  Widget home, {
  Size size = const Size(390, 844),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [mangaRepositoryProvider.overrideWithValue(repository)],
      child: ScreenUtilInit(
        builder: (context, child) => MaterialApp(
          localizationsDelegates:
              FlutterQuillLocalizations.localizationsDelegates,
          home: home,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('作品一覧', () {
    final mangaList = [
      _manga('1', MangaStatus.idea, tags: ['連載:ヒーロー', '商業', '没ネタ']),
      _manga('2', MangaStatus.inProgress),
    ];

    testWidgets('スマホ幅では状態をタブで切り替えて 1 列ずつ見せる', (tester) async {
      await _pump(
          tester, _FakeMangaRepository(mangaList), const MangaSelectPage());

      expect(find.byType(KanbanColumn), findsNothing);
      expect(find.text('アイデア 1'), findsOneWidget);
      expect(find.text('作品1'), findsOneWidget);
      expect(find.text('作品2'), findsNothing);

      await tester.tap(find.text('制作中 1'));
      await tester.pumpAndSettle();
      expect(find.text('作品2'), findsOneWidget);
    });

    testWidgets('カードのメニューから状態を変えられる', (tester) async {
      final repository = _FakeMangaRepository(mangaList);
      await _pump(tester, repository, const MangaSelectPage());

      await tester.tap(find.byTooltip('作品の操作'));
      await tester.pumpAndSettle();
      // 今の状態へ移す項目は出さない
      expect(find.text('アイデアへ移す'), findsNothing);
      await tester.tap(find.text('制作中へ移す'));
      await tester.pumpAndSettle();

      expect(
          repository.statusUpdates, [(MangaId('1'), MangaStatus.inProgress)]);
    });

    testWidgets('メニューからの削除は確かめてから消す', (tester) async {
      final repository = _FakeMangaRepository(mangaList);
      await _pump(tester, repository, const MangaSelectPage());

      Future<void> openDelete() async {
        await tester.tap(find.byTooltip('作品の操作'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('作品を削除'));
        await tester.pumpAndSettle();
      }

      await openDelete();
      await tester.tap(find.text('キャンセル'));
      await tester.pumpAndSettle();
      expect(repository.deleted, isEmpty);

      await openDelete();
      await tester.tap(find.widgetWithText(TextButton, '削除'));
      await tester.pumpAndSettle();
      expect(repository.deleted, [MangaId('1')]);
    });

    testWidgets('広い画面では状態ごとの列を横に並べる', (tester) async {
      await _pump(
        tester,
        _FakeMangaRepository(mangaList),
        const MangaSelectPage(),
        size: const Size(1280, 800),
      );

      expect(find.byType(KanbanColumn), findsNWidgets(3));
      expect(find.byType(TabBar), findsNothing);
    });
  });

  group('編集画面', () {
    for (final width in [360.0, 390.0, 430.0]) {
      testWidgets('幅 $width で画面からはみ出さず、カットを追加できる', (tester) async {
        final repository = _FakeMangaRepository([
          _manga('1', MangaStatus.idea,
              tags: ['連載:ヒーロー', '商業', '没ネタ', 'あとで読む']),
        ]);
        await _pump(
          tester,
          repository,
          MangaEditPage(mangaId: MangaId('1')),
          size: Size(width, 844),
        );

        await tester.tap(find.text('ページリスト'));
        await tester.pumpAndSettle();

        expect(find.widgetWithText(TextButton, 'カットを追加'), findsOneWidget);
        // スマホ幅ではつまみを出さず、並べ替えと削除はカットのメニューにまとめる
        expect(find.byTooltip('カットの操作'), findsNWidgets(2));
        expect(find.byTooltip('ドラッグしてカットを移動'), findsNothing);
        expect(find.byTooltip('カットを削除'), findsNothing);
        // RenderFlex overflow は描画時に例外として残る
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('空のト書きはたたんでおき、押すと書く欄を開く', (tester) async {
      await _pump(
        tester,
        _FakeMangaRepository([_manga('1', MangaStatus.idea)]),
        MangaEditPage(mangaId: MangaId('1')),
      );
      await tester.tap(find.text('ページリスト'));
      await tester.pumpAndSettle();

      final openButton = find.widgetWithText(TextButton, 'ト書き');
      expect(openButton, findsNWidgets(2));

      await tester.tap(openButton.first);
      await tester.pumpAndSettle();
      expect(openButton, findsOneWidget);
      expect(find.byType(QuillEditor), findsNWidgets(4));
    });

    testWidgets('書いてあったト書きを消しても、入力中の欄はたたまない', (tester) async {
      await _pump(
        tester,
        _FakeMangaRepository(
          [_manga('1', MangaStatus.idea)],
          initialDeltas: {'s-p1-0': Delta()..insert('走る\n')},
        ),
        MangaEditPage(mangaId: MangaId('1')),
      );
      await tester.tap(find.text('ページリスト'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextButton, 'ト書き'), findsOneWidget);

      ProviderScope.containerOf(tester.element(find.byType(MangaEditPage)))
          .read(deltaProvider(MangaId('1'), DeltaId('s-p1-0')).notifier)
          .updateDelta(Delta()..insert('\n'));
      await tester.pumpAndSettle();

      expect(find.widgetWithText(TextButton, 'ト書き'), findsOneWidget);
    });
  });
}
