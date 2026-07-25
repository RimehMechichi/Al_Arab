import '../entities/auth_user.dart';

abstract interface class AuthRepository {
  Future<void> sendEmailSignInLink(String email);
  Future<AuthUser> signInWithEmailLink(String emailLink);
  Future<AuthUser> signInWithGoogle();
  Future<AuthUser> signInWithFacebook();
  Future<AuthUser?> restoreSession();
  Future<void> signOut();
}
