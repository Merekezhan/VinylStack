import 'package:flutter_test/flutter_test.dart';
import 'package:vinylstack/core/api/api_exception.dart';
import 'package:vinylstack/features/auth/auth_notifier.dart';
import 'package:vinylstack/features/auth/fake_auth_repository.dart';

void main() {
  late FakeAuthRepository repository;
  late AuthNotifier notifier;

  setUp(() {
    repository = FakeAuthRepository();
    notifier = AuthNotifier(repository);
  });

  tearDown(() {
    notifier.dispose();
  });

  test('starts without saved session', () async {
    await notifier.initialize();

    expect(notifier.signedIn, isFalse);
    expect(notifier.isInitializing, isFalse);
  });

  test('restores existing session', () async {
    final restored = AuthNotifier(FakeAuthRepository(signedIn: true));

    addTearDown(restored.dispose);

    await restored.initialize();

    expect(restored.signedIn, isTrue);
  });

  test('signs in with valid credentials', () async {
    final result = await notifier.signIn('demo@vinylstack.com', 'vinyl123');

    expect(result, isTrue);
    expect(notifier.signedIn, isTrue);
    expect(notifier.error, isNull);
  });

  test('rejects invalid credentials', () async {
    final result = await notifier.signIn(
      'demo@vinylstack.com',
      'wrongpassword',
    );

    expect(result, isFalse);
    expect(notifier.signedIn, isFalse);
    expect(notifier.error, isA<UnauthorizedException>());
  });

  test('handles repository failure', () async {
    repository.failure = const NoConnectionException();

    final result = await notifier.signIn('demo@vinylstack.com', 'vinyl123');

    expect(result, isFalse);
    expect(notifier.error, isA<NoConnectionException>());
  });

  test('signs out successfully', () async {
    await notifier.signIn('demo@vinylstack.com', 'vinyl123');

    await notifier.signOut();

    expect(notifier.signedIn, isFalse);
    expect(await repository.hasSession(), isFalse);
  });
}
