import 'package:my_manga_editor_data/model/app_user.dart';
import 'package:my_manga_editor_data/repository/exceptions.dart';
import 'package:my_manga_editor_data/repository/mapper/user_mapper.dart';
import 'package:my_manga_editor_data/service/firebase/auth_service.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'auth_repository.g.dart';

/// Repository for authentication operations
/// Provides a clean interface between the UI and AuthService
class AuthRepository {
  AuthRepository({required AuthService authService})
      : _authService = authService;

  final AuthService _authService;

  /// Get the current authenticated user
  AppUser? get currentUser => _authService.currentUser?.toAppUser();

  /// Stream of authentication state changes
  Stream<AppUser?> get authStateChanges =>
      _authService.authStateChanges.map((user) => user?.toAppUser());

  /// Check if user is currently signed in
  bool get isSignedIn => _authService.isSignedIn;

  /// Sign in anonymously
  /// Returns the authenticated user
  /// Throws AuthException if sign-in fails
  Future<AppUser?> signInAnonymously() => _convertException(
      () async => (await _authService.signInAnonymously())?.toAppUser());

  /// Sign in with Google account
  /// Returns the authenticated user or null if sign-in was cancelled
  /// Throws AuthException if sign-in fails
  Future<AppUser?> signInWithGoogle() => _convertException(
      () async => (await _authService.signInWithGoogle())?.toAppUser());

  /// Sign out from the current session
  /// Throws AuthException if sign-out fails
  Future<void> signOut() => _convertException(_authService.signOut);

  Future<T> _convertException<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AuthServiceException catch (e) {
      throw AuthException(e.message);
    }
  }
}

/// Provider for AuthRepository
@riverpod
AuthRepository authRepository(Ref ref) {
  return AuthRepository(
    authService: ref.watch(authServiceProvider),
  );
}
