import 'package:alarab/core/errors/app_exceptions.dart';
import 'package:alarab/features/Auth/auth.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthRepository implements AuthRepository {
  AuthUser? googleUser;
  AuthUser? facebookUser;
  Object? facebookError;

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async =>
      AuthUser(id: 'email-id', email: email, provider: AuthProviderType.email);

  @override
  Future<AuthUser> signInWithGoogle() async => googleUser!;

  @override
  Future<AuthUser> signInWithFacebook() async {
    if (facebookError case final error?) throw error;
    return facebookUser!;
  }

  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<void> signOut() async {}
}

AuthBloc _createBloc(AuthRepository repository) => AuthBloc(
  signInWithEmail: SignInWithEmail(repository),
  signInWithGoogle: SignInWithGoogle(repository),
  signInWithFacebook: SignInWithFacebook(repository),
  signOutUser: SignOutUser(repository),
);

void main() {
  test('starts authenticated when Firebase restores a user', () async {
    const user = AuthUser(
      id: 'remembered-user',
      email: 'remembered@gmail.com',
      provider: AuthProviderType.google,
    );
    final repository = _FakeAuthRepository();
    final bloc = AuthBloc(
      signInWithEmail: SignInWithEmail(repository),
      signInWithGoogle: SignInWithGoogle(repository),
      signInWithFacebook: SignInWithFacebook(repository),
      signOutUser: SignOutUser(repository),
      initialUser: user,
    );

    expect(bloc.state, const AuthAuthenticated(user));
    await bloc.close();
  });

  test('Google event emits loading then authenticated', () async {
    final repository = _FakeAuthRepository()
      ..googleUser = const AuthUser(
        id: 'google-id',
        email: 'reader@gmail.com',
        provider: AuthProviderType.google,
      );
    final bloc = _createBloc(repository);
    final states = <AuthState>[];
    final subscription = bloc.stream.listen(states.add);

    bloc.add(const GoogleSignInRequested());
    await bloc.stream.firstWhere((state) => state is AuthAuthenticated);

    expect(states, [
      const AuthLoading(provider: AuthProviderType.google),
      AuthAuthenticated(repository.googleUser!),
    ]);
    await subscription.cancel();
    await bloc.close();
  });

  test('Facebook failure exposes repository message and code', () async {
    final repository = _FakeAuthRepository()
      ..facebookError = const AuthException(
        'Facebook failed',
        code: 'facebook-error',
      );
    final bloc = _createBloc(repository);
    final states = <AuthState>[];
    final subscription = bloc.stream.listen(states.add);

    bloc.add(const FacebookSignInRequested());
    await bloc.stream.firstWhere((state) => state is AuthFailure);

    expect(states, [
      const AuthLoading(provider: AuthProviderType.facebook),
      const AuthFailure('Facebook failed', code: 'facebook-error'),
    ]);
    await subscription.cancel();
    await bloc.close();
  });
}
