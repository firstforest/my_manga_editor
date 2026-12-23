import 'package:freezed_annotation/freezed_annotation.dart';

part 'app_user.freezed.dart';

/// ログイン中の利用者。
@freezed
abstract class AppUser with _$AppUser {
  const factory AppUser({
    required String id,
    required bool isAnonymous,
    String? displayName,
    String? email,
    String? photoUrl,
  }) = _AppUser;
}
