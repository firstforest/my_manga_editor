import 'package:flutter/foundation.dart';
import 'package:my_manga_editor_data/model/manga.dart';

/// ドラッグで運ぶカットの情報
@immutable
class SceneUnitDragData {
  const SceneUnitDragData({
    required this.mangaId,
    required this.pageId,
    required this.pageNumber,
    required this.index,
    required this.unitCount,
    required this.memoDeltaId,
    required this.dialoguesDeltaId,
  });

  final MangaId mangaId;
  final MangaPageId pageId;

  /// 確認ダイアログに出す元ページの番号
  final int pageNumber;
  final int index;

  /// 元ページのカット数。1 なら別ページへ移すと元ページが削除される
  final int unitCount;
  final DeltaId memoDeltaId;
  final DeltaId dialoguesDeltaId;

  bool removesSourcePageWhenMovedTo(MangaPageId toPageId) =>
      unitCount == 1 && toPageId != pageId;
}
