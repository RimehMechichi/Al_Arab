import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exceptions.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required this.sendEmailSignInLink,
    required this.completeEmailLinkSignIn,
    required this.signInWithGoogle,
    required this.signInWithFacebook,
    required this.signOutUser,
    AuthUser? initialUser,
  }) : super(
         initialUser == null
             ? const AuthInitial()
             : AuthAuthenticated(initialUser),
       ) {
    on<EmailLinkRequested>(_onEmailLinkRequested);
    on<EmailLinkOpened>(_onEmailLinkOpened);
    on<GoogleSignInRequested>(_onGoogleSignIn);
    on<FacebookSignInRequested>(_onFacebookSignIn);
    on<SignOutRequested>(_onSignOut);
  }

  final SendEmailSignInLink sendEmailSignInLink;
  final CompleteEmailLinkSignIn completeEmailLinkSignIn;
  final SignInWithGoogle signInWithGoogle;
  final SignInWithFacebook signInWithFacebook;
  final SignOutUser signOutUser;

  Future<void> _onGoogleSignIn(
    GoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) => _authenticate(signInWithGoogle.call, emit, AuthProviderType.google);

  Future<void> _onFacebookSignIn(
    FacebookSignInRequested event,
    Emitter<AuthState> emit,
  ) => _authenticate(signInWithFacebook.call, emit, AuthProviderType.facebook);

  Future<void> _onEmailLinkRequested(
    EmailLinkRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading(provider: AuthProviderType.email));
    try {
      await sendEmailSignInLink(event.email);
      emit(AuthEmailLinkSent(event.email));
    } on AuthException catch (error) {
      emit(AuthFailure(error.message, code: error.code));
    } catch (_) {
      emit(
        const AuthFailure(
          'تعذر إرسال رابط تسجيل الدخول. يرجى المحاولة مرة أخرى.',
        ),
      );
    }
  }

  Future<void> _onEmailLinkOpened(
    EmailLinkOpened event,
    Emitter<AuthState> emit,
  ) => _authenticate(
    () => completeEmailLinkSignIn(event.emailLink),
    emit,
    AuthProviderType.email,
  );

  Future<void> _authenticate(
    Future<AuthUser> Function() action,
    Emitter<AuthState> emit,
    AuthProviderType provider,
  ) async {
    emit(AuthLoading(provider: provider));
    try {
      emit(AuthAuthenticated(await action()));
    } on AuthException catch (error) {
      emit(AuthFailure(error.message, code: error.code));
    } catch (_) {
      emit(const AuthFailure('تعذر تسجيل الدخول. يرجى المحاولة مرة أخرى.'));
    }
  }

  Future<void> _onSignOut(
    SignOutRequested event,
    Emitter<AuthState> emit,
  ) async {
    try {
      await signOutUser();
      emit(const AuthUnauthenticated());
    } on AuthException catch (error) {
      emit(AuthFailure(error.message, code: error.code));
    }
  }
}
