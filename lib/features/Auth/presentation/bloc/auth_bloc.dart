import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/errors/app_exceptions.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/usecases/auth_usecases.dart';
import 'auth_event.dart';
import 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc({
    required this.signInWithEmail,
    required this.signInWithGoogle,
    required this.signInWithFacebook,
    required this.signOutUser,
    AuthUser? initialUser,
  }) : super(
         initialUser == null
             ? const AuthInitial()
             : AuthAuthenticated(initialUser),
       ) {
    on<EmailSignInRequested>(_onEmailSignIn);
    on<GoogleSignInRequested>(_onGoogleSignIn);
    on<FacebookSignInRequested>(_onFacebookSignIn);
    on<SignOutRequested>(_onSignOut);
  }

  final SignInWithEmail signInWithEmail;
  final SignInWithGoogle signInWithGoogle;
  final SignInWithFacebook signInWithFacebook;
  final SignOutUser signOutUser;

  Future<void> _onEmailSignIn(
    EmailSignInRequested event,
    Emitter<AuthState> emit,
  ) => _authenticate(
    () => signInWithEmail(email: event.email, password: event.password),
    emit,
    AuthProviderType.email,
  );

  Future<void> _onGoogleSignIn(
    GoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) => _authenticate(signInWithGoogle.call, emit, AuthProviderType.google);

  Future<void> _onFacebookSignIn(
    FacebookSignInRequested event,
    Emitter<AuthState> emit,
  ) => _authenticate(signInWithFacebook.call, emit, AuthProviderType.facebook);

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
