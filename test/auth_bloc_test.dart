import 'package:alarab/features/Auth/auth.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeAuthRepository implements AuthRepository {
  AuthUser? googleUser;
  AuthUser? facebookUser;
  AuthUser? emailLinkUser;
  String? sentLinkEmail;

  @override
  Future<void> sendEmailSignInLink(String email) async {
    sentLinkEmail = email;
  }

  @override
  Future<AuthUser> signInWithEmailLink(String emailLink) async =>
      emailLinkUser!;

  @override
  Future<AuthUser> signInWithGoogle() async => googleUser!;

  @override
  Future<AuthUser> signInWithFacebook() async => facebookUser!;

  @override
  Future<AuthUser?> restoreSession() async => null;

  @override
  Future<void> signOut() async {}
}

AuthBloc _createBloc(AuthRepository repository) => AuthBloc(
  sendEmailSignInLink: SendEmailSignInLink(repository),
  completeEmailLinkSignIn: CompleteEmailLinkSignIn(repository),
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
      sendEmailSignInLink: SendEmailSignInLink(repository),
      completeEmailLinkSignIn: CompleteEmailLinkSignIn(repository),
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

  test('email link request emits loading then sent confirmation', () async {
    final repository = _FakeAuthRepository();
    final bloc = _createBloc(repository);
    final states = <AuthState>[];
    final subscription = bloc.stream.listen(states.add);

    bloc.add(const EmailLinkRequested(email: 'reader@example.com'));
    await bloc.stream.firstWhere((state) => state is AuthEmailLinkSent);

    expect(repository.sentLinkEmail, 'reader@example.com');
    expect(states, const [
      AuthLoading(provider: AuthProviderType.email),
      AuthEmailLinkSent('reader@example.com'),
    ]);
    await subscription.cancel();
    await bloc.close();
  });

  test('Facebook event emits loading then authenticated', () async {
    final repository = _FakeAuthRepository()
      ..facebookUser = const AuthUser(
        id: 'facebook-id',
        email: 'reader@example.com',
        provider: AuthProviderType.facebook,
      );
    final bloc = _createBloc(repository);
    final states = <AuthState>[];
    final subscription = bloc.stream.listen(states.add);

    bloc.add(const FacebookSignInRequested());
    await bloc.stream.firstWhere((state) => state is AuthAuthenticated);

    expect(states, [
      const AuthLoading(provider: AuthProviderType.facebook),
      AuthAuthenticated(repository.facebookUser!),
    ]);
    await subscription.cancel();
    await bloc.close();
  });

  test('opening an email link completes authentication', () async {
    const user = AuthUser(
      id: 'email-link-id',
      email: 'reader@example.com',
      provider: AuthProviderType.email,
    );
    final repository = _FakeAuthRepository()..emailLinkUser = user;
    final bloc = _createBloc(repository);
    final states = <AuthState>[];
    final subscription = bloc.stream.listen(states.add);

    bloc.add(const EmailLinkOpened(emailLink: 'https://example.com/link'));
    await bloc.stream.firstWhere((state) => state is AuthAuthenticated);

    expect(states, const [
      AuthLoading(provider: AuthProviderType.email),
      AuthAuthenticated(user),
    ]);
    await subscription.cancel();
    await bloc.close();
  });
}
