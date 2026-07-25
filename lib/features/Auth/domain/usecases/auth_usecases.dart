import '../entities/auth_user.dart';
import '../repositories/auth_repository.dart';

class SendEmailSignInLink {
  const SendEmailSignInLink(this._repository);
  final AuthRepository _repository;

  Future<void> call(String email) => _repository.sendEmailSignInLink(email);
}

class CompleteEmailLinkSignIn {
  const CompleteEmailLinkSignIn(this._repository);
  final AuthRepository _repository;

  Future<AuthUser> call(String emailLink) =>
      _repository.signInWithEmailLink(emailLink);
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
