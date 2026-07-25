import 'package:equatable/equatable.dart';

sealed class AuthEvent extends Equatable {
  const AuthEvent();

  @override
  List<Object?> get props => [];
}

final class EmailLinkRequested extends AuthEvent {
  const EmailLinkRequested({required this.email});
  final String email;

  @override
  List<Object?> get props => [email];
}

final class EmailLinkOpened extends AuthEvent {
  const EmailLinkOpened({required this.emailLink});
  final String emailLink;

  @override
  List<Object?> get props => [emailLink];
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
