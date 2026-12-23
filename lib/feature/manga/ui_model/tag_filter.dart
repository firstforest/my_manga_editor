import 'package:freezed_annotation/freezed_annotation.dart';

part 'tag_filter.freezed.dart';

/// 作品一覧の絞り込み条件。
///
/// 「すべて」と「タグなし」という 2 種類の "無い" を `String?` の
/// null / 空文字に押し込むと分岐を読み違えるため union で持つ。
/// 複数タグの同時選択が必要になったら `tags(List<String>)` を足す。
@freezed
sealed class TagFilter with _$TagFilter {
  const factory TagFilter.all() = TagFilterAll;
  const factory TagFilter.untagged() = TagFilterUntagged;
  const factory TagFilter.tag(String name) = TagFilterTag;
}
