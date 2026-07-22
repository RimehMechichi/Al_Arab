import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class SignInWithEmail {
  const SignInWithEmail(this._repository);
  final AuthRepository _repository;

  Future<AuthUser> call({required String email, required String password}) =>
      _repository.signInWithEmail(email: email, password: password);
}

class SignInWithGoogle {
  const SignInWithGoogle(this._repository);
  final AuthRepository _repository;

  Future<AuthUser> call() => _repository.signInWithGoogle();
}

class SignInWithFacebook {
  const SignInWithFacebook(this._repository);
  final AuthRepository _repository;

  Future<AuthUser> call() => _repository.signInWithFacebook();
}

class RestoreAuthSession {
  const RestoreAuthSession(this._repository);
  final AuthRepository _repository;

  Future<AuthUser?> call() => _repository.restoreSession();
}

class SignOutUser {
  const SignOutUser(this._repository);
  final AuthRepository _repository;

  Future<void> call() => _repository.signOut();
}
