import '../../core/api/api_exception.dart';
import 'auth_repository.dart';

class FakeAuthRepository implements AuthRepository {
  FakeAuthRepository({bool signedIn = false}) {
    _signedIn = signedIn;
  }

  bool _signedIn = false;

  ApiException? failure;

  void _checkFailure() {
    final error = failure;

    if (error != null) {
      throw error;
    }
  }

  @override
  Future<bool> hasSession() async {
    _checkFailure();

    return _signedIn;
  }

  @override
  Future<void> signIn(String email, String password) async {
    _checkFailure();

    if (email.trim().toLowerCase() != 'demo@vinylstack.com' ||
        password != 'vinyl123') {
      throw const UnauthorizedException('Invalid email or password.');
    }

    _signedIn = true;
  }

  @override
  Future<void> signOut() async {
    _checkFailure();

    _signedIn = false;
  }
}
