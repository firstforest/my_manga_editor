// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'auth_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// 認証状態。未ログインなら null を流す。

@ProviderFor(authStateStream)
final authStateStreamProvider = AuthStateStreamProvider._();

/// 認証状態。未ログインなら null を流す。

final class AuthStateStreamProvider extends $FunctionalProvider<
        AsyncValue<AppUser?>, AppUser?, Stream<AppUser?>>
    with $FutureModifier<AppUser?>, $StreamProvider<AppUser?> {
  /// 認証状態。未ログインなら null を流す。
  AuthStateStreamProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'authStateStreamProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$authStateStreamHash();

  @$internal
  @override
  $StreamProviderElement<AppUser?> $createElement($ProviderPointer pointer) =>
      $StreamProviderElement(pointer);

  @override
  Stream<AppUser?> create(Ref ref) {
    return authStateStream(ref);
  }
}

String _$authStateStreamHash() => r'c4c62aabbe4cb215ae7cdc1b1f298eaa706c790f';

/// ログイン中の利用者。未ログイン・読み込み中・エラーのあいだは null。

@ProviderFor(currentUser)
final currentUserProvider = CurrentUserProvider._();

/// ログイン中の利用者。未ログイン・読み込み中・エラーのあいだは null。

final class CurrentUserProvider
    extends $FunctionalProvider<AppUser?, AppUser?, AppUser?>
    with $Provider<AppUser?> {
  /// ログイン中の利用者。未ログイン・読み込み中・エラーのあいだは null。
  CurrentUserProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'currentUserProvider',
          isAutoDispose: true,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$currentUserHash();

  @$internal
  @override
  $ProviderElement<AppUser?> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  AppUser? create(Ref ref) {
    return currentUser(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AppUser? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AppUser?>(value),
    );
  }
}

String _$currentUserHash() => r'7fe6e70ea63268097bbe3780e2522c8a2b3341d7';

/// ログインとログアウト。状態は持たない。
///
/// 画面は listen せずに notifier を読んで呼ぶので、待つ間に破棄されないよう
/// keepAlive にする。失敗すると AuthException を投げる。

@ProviderFor(AuthActions)
final authActionsProvider = AuthActionsProvider._();

/// ログインとログアウト。状態は持たない。
///
/// 画面は listen せずに notifier を読んで呼ぶので、待つ間に破棄されないよう
/// keepAlive にする。失敗すると AuthException を投げる。
final class AuthActionsProvider extends $NotifierProvider<AuthActions, void> {
  /// ログインとログアウト。状態は持たない。
  ///
  /// 画面は listen せずに notifier を読んで呼ぶので、待つ間に破棄されないよう
  /// keepAlive にする。失敗すると AuthException を投げる。
  AuthActionsProvider._()
      : super(
          from: null,
          argument: null,
          retry: null,
          name: r'authActionsProvider',
          isAutoDispose: false,
          dependencies: null,
          $allTransitiveDependencies: null,
        );

  @override
  String debugGetCreateSourceHash() => _$authActionsHash();

  @$internal
  @override
  AuthActions create() => AuthActions();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(void value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<void>(value),
    );
  }
}

String _$authActionsHash() => r'37aa39cff06f392b22e0704708b2451cf8bbd412';

/// ログインとログアウト。状態は持たない。
///
/// 画面は listen せずに notifier を読んで呼ぶので、待つ間に破棄されないよう
/// keepAlive にする。失敗すると AuthException を投げる。

abstract class _$AuthActions extends $Notifier<void> {
  void build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<void, void>;
    final element = ref.element as $ClassProviderElement<
        AnyNotifier<void, void>, void, Object?, Object?>;
    return element.handleCreate(ref, build);
  }
}
