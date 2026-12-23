import 'package:my_manga_editor_data/model/app_user.dart';
import 'package:my_manga_editor_data/repository/auth_repository.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_providers.g.dart';

/// 認証状態。未ログインなら null を流す。
@riverpod
Stream<AppUser?> authStateStream(Ref ref) {
  return ref.watch(authRepositoryProvider).authStateChanges;
}

/// ログイン中の利用者。未ログイン・読み込み中・エラーのあいだは null。
@riverpod
AppUser? currentUser(Ref ref) {
  return ref.watch(authStateStreamProvider).when(
        data: (user) => user,
        loading: () => null,
        error: (_, __) => null,
      );
}

/// ログインとログアウト。状態は持たない。
///
/// 画面は listen せずに notifier を読んで呼ぶので、待つ間に破棄されないよう
/// keepAlive にする。失敗すると AuthException を投げる。
@Riverpod(keepAlive: true)
class AuthActions extends _$AuthActions {
  @override
  void build() {}

  /// 利用者がキャンセルしたら null を返す。
  Future<AppUser?> signInWithGoogle() =>
      ref.read(authRepositoryProvider).signInWithGoogle();

  Future<AppUser?> signInAnonymously() =>
      ref.read(authRepositoryProvider).signInAnonymously();

  Future<void> signOut() => ref.read(authRepositoryProvider).signOut();
}
