import 'dart:math';

import '../../core/api/api_exception.dart';
import '../../core/storage/secure_store.dart';
import 'auth_repository.dart';

class LocalAuthRepository implements AuthRepository {
  LocalAuthRepository(this._secureStore);

  final SecureStore _secureStore;

  @override
  Future<bool> hasSession() {
    return _secureStore.hasToken();
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (email.trim().toLowerCase() != 'demo@vinylstack.com' ||
        password != 'vinyl123') {
      throw const UnauthorizedException('Invalid email or password.');
    }

    final random = Random.secure();

    final token = List.generate(
      32,
      (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ).join();

    await _secureStore.saveToken(token);
  }

  @override
  Future<void> signOut() {
    return _secureStore.deleteToken();
  }
}
