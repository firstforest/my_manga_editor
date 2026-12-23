import 'package:my_manga_editor_data/model/manga.dart';
import 'package:my_manga_editor_data/service/firebase/model/cloud_manga.dart';
import 'package:my_manga_editor_data/service/firebase/model/cloud_manga_page.dart';

/// Extension for converting CloudManga to Manga
extension CloudMangaConversion on CloudManga {
  Manga toManga() {
    return Manga(
      id: MangaId(id),
      name: name,
      startPage: MangaStartPageExt.fromString(startPageDirection),
      ideaMemoDeltaId: DeltaId(ideaMemoDeltaId ?? ''),
      status: MangaStatusExt.fromString(status),
      tags: tags ?? const [],
    );
  }
}

/// Extension for converting Manga to CloudManga
extension MangaToCloudConversion on Manga {
  CloudManga toCloudManga(String userId) {
    return CloudManga(
      id: id.id,
      userId: userId,
      name: name,
      startPageDirection: startPage.name,
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      ideaMemoDeltaId: ideaMemoDeltaId.id,
      editLock: null,
      status: status.name,
      tags: tags,
    );
  }
}

/// Extension for converting CloudMangaPage to MangaPage
extension CloudMangaPageConversion on CloudMangaPage {
  MangaPage toMangaPage() {
    final units = (sceneUnits ?? []).map((map) {
      return SceneUnit(
        dialoguesDeltaId: DeltaId(map['dialoguesDeltaId'] as String? ?? ''),
        stageDirectionDeltaId:
            DeltaId(map['stageDirectionDeltaId'] as String? ?? ''),
      );
    }).toList();

    return MangaPage(
      id: MangaPageId(id),
      mangaId: MangaId(mangaId),
      memoDeltaId: DeltaId(memoDeltaId ?? ''),
      sceneUnits: units,
    );
  }
}

/// Extension for converting MangaPage to CloudMangaPage
extension MangaPageToCloudConversion on MangaPage {
  CloudMangaPage toCloudMangaPage(int pageIndex) {
    return CloudMangaPage(
      id: id.id,
      mangaId: mangaId.id,
      pageIndex: pageIndex,
      memoDeltaId: memoDeltaId.id,
      sceneUnits: sceneUnits
          .map((unit) => {
                'dialoguesDeltaId': unit.dialoguesDeltaId.id,
                'stageDirectionDeltaId': unit.stageDirectionDeltaId.id,
              })
          .toList(),
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
  }
}
