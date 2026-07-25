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
  Future<void> sendEmailSignInLink(String email) async {
    try {
      await _dataSource.sendEmailSignInLink(email);
    } on AuthenticationConfigurationException {
      throw const AuthException(
        'خدمة تسجيل الدخول غير مهيأة بعد.',
        code: 'not-configured',
      );
    } on EmailLinkDeliveryException catch (error) {
      throw AuthException(_emailDeliveryMessage(error.code), code: error.code);
    } on FirebaseAuthException catch (error) {
      throw AuthException(_messageFor(error.code), code: error.code);
    } catch (_) {
      throw const AuthException(
        'تعذر إرسال رابط تسجيل الدخول. تحقق من اتصالك وحاول مرة أخرى.',
        code: 'unknown',
      );
    }
  }

  @override
  Future<AuthUser> signInWithEmailLink(String emailLink) => _execute(
    () => _dataSource.signInWithEmailLink(emailLink),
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
    } on AuthenticationConfigurationException {
      throw const AuthException(
        'خدمة تسجيل الدخول غير مهيأة بعد. تحقق من إعدادات Firebase.',
        code: 'not-configured',
      );
    } on AuthenticationCancelled {
      throw const AuthException('', code: 'cancelled');
    } on FacebookLoginException {
      throw const AuthException(
        'تعذر بدء تسجيل الدخول عبر Facebook. تحقق من App ID وClient Token وإعدادات Meta.',
        code: 'facebook-not-configured',
      );
    } on GoogleSignInException catch (error) {
      throw AuthException(
        error.description ?? 'تعذر تسجيل الدخول بواسطة Google.',
        code: error.code.name,
      );
    } on FirebaseAuthException catch (error) {
      throw AuthException(
        _messageFor(error.code, provider: provider),
        code: error.code,
      );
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

  String _messageFor(
    String code, {
    AuthProviderType provider = AuthProviderType.email,
  }) {
    if (code == 'operation-not-allowed' &&
        provider == AuthProviderType.facebook) {
      return 'فعّل Facebook من Firebase Authentication وأدخل App ID وApp Secret.';
    }
    if (code == 'invalid-credential' && provider == AuthProviderType.facebook) {
      return 'بيانات Facebook غير صالحة. تحقق من Client Token وApp Secret في Meta وFirebase.';
    }
    return switch (code) {
      'invalid-credential' => 'رابط تسجيل الدخول غير صالح أو انتهت صلاحيته.',
      'account-exists-with-different-credential' =>
        'يوجد حساب بهذا البريد باستخدام طريقة تسجيل دخول أخرى.',
      'network-request-failed' => 'تحقق من اتصالك بالإنترنت ثم حاول مرة أخرى.',
      'too-many-requests' => 'محاولات كثيرة. يرجى الانتظار ثم المحاولة مجدداً.',
      'operation-not-allowed' =>
        'فعّل Email link (passwordless sign-in) من إعدادات Firebase Authentication.',
      'unauthorized-continue-uri' ||
      'domain-not-whitelisted' ||
      'invalid-continue-uri' =>
        'أضف al-arab-21a55.firebaseapp.com إلى النطاقات المصرح بها في Firebase.',
      'quota-exceeded' =>
        'تم تجاوز حد رسائل تسجيل الدخول في Firebase. حاول لاحقاً.',
      'invalid-email' => 'أدخل بريداً إلكترونياً صحيحاً.',
      'invalid-email-link' || 'invalid-action-code' || 'expired-action-code' =>
        'رابط تسجيل الدخول غير صالح أو انتهت صلاحيته. اطلب رابطاً جديداً.',
      'missing-email-for-link' =>
        'افتح الرابط على الجهاز الذي طلبته منه، أو اطلب رابطاً جديداً.',
      _ => 'تعذر تسجيل الدخول. رمز الخطأ: $code',
    };
  }

  String _emailDeliveryMessage(String code) => switch (code) {
    'invalid-argument' => 'أدخل بريداً إلكترونياً صحيحاً.',
    'resource-exhausted' => 'تم طلب رابط مؤخراً. انتظر دقيقة ثم حاول مرة أخرى.',
    'not-found' ||
    'unimplemented' => 'خدمة إرسال البريد غير منشورة بعد على Firebase.',
    'unavailable' || 'deadline-exceeded' =>
      'خدمة البريد غير متاحة حالياً. حاول مرة أخرى بعد قليل.',
    _ => 'تعذر إرسال رابط تسجيل الدخول. حاول مرة أخرى.',
  };

  @override
  Future<void> signOut() => _dataSource.signOut();
}
