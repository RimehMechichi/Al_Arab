import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/errors/app_exceptions.dart';
import '../../domain/entities/auth_user.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/firebase_auth_data_source.dart';

class FirebaseAuthRepository implements AuthRepository {
  const FirebaseAuthRepository(this._dataSource);
  final AuthRemoteDataSource _dataSource;

  @override
  Future<AuthUser> signInWithEmail({
    required String email,
    required String password,
  }) => _execute(
    () => _dataSource.signInWithEmail(email, password),
    AuthProviderType.email,
  );

  @override
  Future<AuthUser> signInWithGoogle() =>
      _execute(_dataSource.signInWithGoogle, AuthProviderType.google);

  @override
  Future<AuthUser> signInWithFacebook() =>
      _execute(_dataSource.signInWithFacebook, AuthProviderType.facebook);

  Future<AuthUser> _execute(
    Future<UserCredential> Function() operation,
    AuthProviderType provider,
  ) async {
    try {
      final credential = await operation();
      final user = credential.user;
      if (user == null) {
        throw const AuthException(
          'لم يتم إرجاع حساب صالح.',
          code: 'missing-user',
        );
      }
      return _mapUser(
        user,
        provider: provider,
        isNewUser: credential.additionalUserInfo?.isNewUser ?? false,
      );
    } on AuthenticationCancelled {
      throw const AuthException('تم إلغاء تسجيل الدخول.', code: 'cancelled');
    } on AuthenticationConfigurationException {
      throw const AuthException(
        'خدمة تسجيل الدخول غير مهيأة بعد. أضف إعدادات Firebase ومزودي Google وFacebook.',
        code: 'not-configured',
      );
    } on GoogleSignInException catch (error) {
      throw AuthException(
        error.description ?? 'تعذر تسجيل الدخول بواسطة Google.',
        code: error.code.name,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException(_messageFor(error.code), code: error.code);
    } on AuthException {
      rethrow;
    } catch (_) {
      throw const AuthException(
        'تعذر تسجيل الدخول. تحقق من اتصالك وحاول مرة أخرى.',
        code: 'unknown',
      );
    }
  }

  @override
  Future<AuthUser?> restoreSession() async {
    final user = await _dataSource.currentUser();
    if (user == null) return null;
    return _mapUser(user, provider: _providerFor(user));
  }

  AuthUser _mapUser(
    User user, {
    required AuthProviderType provider,
    bool isNewUser = false,
  }) => AuthUser(
    id: user.uid,
    email: user.email,
    displayName: user.displayName,
    photoUrl: user.photoURL,
    provider: provider,
    isNewUser: isNewUser,
  );

  AuthProviderType _providerFor(User user) {
    final providerIds = user.providerData.map((data) => data.providerId);
    if (providerIds.contains('google.com')) return AuthProviderType.google;
    if (providerIds.contains('facebook.com')) return AuthProviderType.facebook;
    return AuthProviderType.email;
  }

  String _messageFor(String code) => switch (code) {
    'invalid-credential' ||
    'wrong-password' ||
    'user-not-found' => 'البريد الإلكتروني أو كلمة المرور غير صحيحة.',
    'account-exists-with-different-credential' =>
      'يوجد حساب بهذا البريد باستخدام طريقة تسجيل دخول أخرى.',
    'network-request-failed' => 'تحقق من اتصالك بالإنترنت ثم حاول مرة أخرى.',
    'too-many-requests' => 'محاولات كثيرة. يرجى الانتظار ثم المحاولة مجدداً.',
    _ => 'تعذر تسجيل الدخول. يرجى المحاولة مرة أخرى.',
  };

  @override
  Future<void> signOut() => _dataSource.signOut();
}
