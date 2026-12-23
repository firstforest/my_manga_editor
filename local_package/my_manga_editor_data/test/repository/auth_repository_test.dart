import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:my_manga_editor_data/model/app_user.dart';
import 'package:my_manga_editor_data/repository/auth_repository.dart';
import 'package:my_manga_editor_data/repository/exceptions.dart';
import 'package:my_manga_editor_data/service/firebase/auth_service.dart';
import 'package:my_manga_editor_data/service/firebase/model/cloud_user.dart';

@GenerateNiceMocks([MockSpec<AuthService>()])
import 'auth_repository_test.mocks.dart';

void main() {
  late MockAuthService service;
  late AuthRepository repository;

  setUp(() {
    service = MockAuthService();
    repository = AuthRepository(authService: service);
  });

  const cloudUser = CloudUser(
    uid: 'uid',
    isAnonymous: false,
    displayName: '名前',
    email: 'a@example.com',
    photoUrl: 'https://example.com/a.png',
  );
  const appUser = AppUser(
    id: 'uid',
    isAnonymous: false,
    displayName: '名前',
    email: 'a@example.com',
    photoUrl: 'https://example.com/a.png',
  );

  test('認証状態を AppUser に変換し、未ログインは null のまま流す', () {
    when(service.authStateChanges)
        .thenAnswer((_) => Stream.fromIterable([null, cloudUser]));

    expect(repository.authStateChanges, emitsInOrder([null, appUser]));
  });

  test('ログインをキャンセルしたら null を返す', () async {
    when(service.signInWithGoogle()).thenAnswer((_) async => null);

    expect(await repository.signInWithGoogle(), isNull);
  });

  group('Service の失敗は、文言を保って Repository の AuthException に変換する', () {
    final failure = AuthServiceException('失敗の理由', code: 'some-code');
    final throwsAuthException = throwsA(
        isA<AuthException>().having((e) => e.message, 'message', '失敗の理由'));

    test('signInWithGoogle', () async {
      when(service.signInWithGoogle()).thenAnswer((_) async => throw failure);
      await expectLater(repository.signInWithGoogle(), throwsAuthException);
    });

    test('signInAnonymously', () async {
      when(service.signInAnonymously()).thenAnswer((_) async => throw failure);
      await expectLater(repository.signInAnonymously(), throwsAuthException);
    });

    test('signOut', () async {
      when(service.signOut()).thenAnswer((_) async => throw failure);
      await expectLater(repository.signOut(), throwsAuthException);
    });
  });
}
