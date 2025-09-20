abstract class AuthRepository {
  Future<void> signUpWithEmail(String email, String password);
  Future<void> loginWithEmail(String email, String password);
}