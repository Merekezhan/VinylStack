abstract interface class AuthRepository {
  Future<bool> hasSession();

  Future<void> signIn(String email, String password);

  Future<void> signOut();
}
