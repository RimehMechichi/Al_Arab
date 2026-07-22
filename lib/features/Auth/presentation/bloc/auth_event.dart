import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

final class EmailSignInRequested extends AuthEvent {
  const EmailSignInRequested({required this.email, required this.password});
  final String email;
  final String password;

  @override
  List<Object?> get props => [email, password];
}

final class GoogleSignInRequested extends AuthEvent {
  const GoogleSignInRequested();
}

final class FacebookSignInRequested extends AuthEvent {
  const FacebookSignInRequested();
}

final class SignOutRequested extends AuthEvent {
  const SignOutRequested();
}
