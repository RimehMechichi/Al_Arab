import 'package:equatable/equatable.dart';

import '../../domain/entities/auth_user.dart';

sealed class AuthState extends Equatable {
  const AuthState();

  @override
  List<Object?> get props => [];
}

final class AuthInitial extends AuthState {
  const AuthInitial();
}

final class AuthUnauthenticated extends AuthState {
  const AuthUnauthenticated();
}

final class AuthLoading extends AuthState {
  const AuthLoading({required this.provider});

  final AuthProviderType provider;

  @override
  List<Object?> get props => [provider];
}

final class AuthAuthenticated extends AuthState {
  const AuthAuthenticated(this.user);
  final AuthUser user;

  @override
  List<Object?> get props => [user];
}

final class AuthEmailLinkSent extends AuthState {
  const AuthEmailLinkSent(this.email);
  final String email;

  @override
  List<Object?> get props => [email];
}

final class AuthFailure extends AuthState {
  const AuthFailure(this.message, {this.code});
  final String message;
  final String? code;

  @override
  List<Object?> get props => [message, code];
}
