import 'package:freezed_annotation/freezed_annotation.dart';

part 'cloud_user.freezed.dart';

/// Firebase Auth のユーザーのうち、アプリが使う項目。
@freezed
abstract class CloudUser with _$CloudUser {
  const factory CloudUser({
    required String uid,
    required bool isAnonymous,
    String? displayName,
    String? email,
    String? photoUrl,
  }) = _CloudUser;
}
