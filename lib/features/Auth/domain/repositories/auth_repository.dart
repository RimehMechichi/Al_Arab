import '../entities/auth_user.dart';

abstract interface class AuthRepository {
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  });
  Future<AuthUser> signInWithGoogle();
  Future<AuthUser> signInWithFacebook();
  Future<AuthUser?> restoreSession();
  Future<void> signOut();
}
