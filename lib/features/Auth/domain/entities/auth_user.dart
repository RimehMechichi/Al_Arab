import 'package:equatable/equatable.dart';

enum AuthProviderType { email, google, facebook }

class AuthUser extends Equatable {
  const AuthUser({
    required this.id,
    required this.provider,
    this.email,
    this.displayName,
    this.photoUrl,
    this.isNewUser = false,
  });

  final String id;
  final String? email;
  final String? displayName;
  final String? photoUrl;
  final AuthProviderType provider;
  final bool isNewUser;

  @override
  List<Object?> get props => [
    id,
    email,
    displayName,
    photoUrl,
    provider,
    isNewUser,
  ];
}
