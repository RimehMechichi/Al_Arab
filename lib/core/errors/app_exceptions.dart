import 'package:equatable/equatable.dart';

abstract class AppException extends Equatable implements Exception {
  final String message;
  final String? code;

  const AppException(this.message, {this.code});

  @override
  List<Object?> get props => [message, code];

  @override
  String toString() => '[$runtimeType] $message';
}

// Network Exceptions
class NetworkException extends AppException {
  const NetworkException(String message, {String? code})
      : super(message, code: code);
}

class TimeoutException extends NetworkException {
  const TimeoutException([String? message])
      : super(message ?? 'Request timed out', code: 'TIMEOUT');
}

class NoInternetConnectionException extends NetworkException {
  const NoInternetConnectionException([String? message])
      : super(message ?? 'No internet connection', code: 'NO_INTERNET');
}

// API Exceptions
class ApiException extends AppException {
  final int? statusCode;

  const ApiException(String message, {this.statusCode, String? code})
      : super(message, code: code);
}

class BadRequestException extends ApiException {
  const BadRequestException(String message, {String? code})
      : super(message, statusCode: 400, code: code);
}

class UnauthorizedException extends ApiException {
  const UnauthorizedException([String? message])
      : super(message ?? 'Unauthorized', statusCode: 401, code: 'UNAUTHORIZED');
}

class ForbiddenException extends ApiException {
  const ForbiddenException([String? message])
      : super(message ?? 'Forbidden', statusCode: 403, code: 'FORBIDDEN');
}

class NotFoundException extends ApiException {
  const NotFoundException([String? message])
      : super(message ?? 'Not found', statusCode: 404, code: 'NOT_FOUND');
}

class ServerException extends ApiException {
  const ServerException(String message, {String? code})
      : super(message, statusCode: 500, code: code);
}

// Local Exceptions
class CacheException extends AppException {
  const CacheException(String message, {String? code})
      : super(message, code: code);
}

class DatabaseException extends AppException {
  const DatabaseException(String message, {String? code})
      : super(message, code: code);
}

// Auth Exceptions
class AuthException extends AppException {
  const AuthException(String message, {String? code})
      : super(message, code: code);
}

class InvalidCredentialsException extends AuthException {
  const InvalidCredentialsException([String? message])
      : super(message ?? 'Invalid credentials', code: 'INVALID_CREDENTIALS');
}
