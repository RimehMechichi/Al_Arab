import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthenticationCancelled implements Exception {
  const AuthenticationCancelled();
}

class AuthenticationConfigurationException implements Exception {
  const AuthenticationConfigurationException();
}

class EmailLinkDeliveryException implements Exception {
  const EmailLinkDeliveryException(this.code, [this.message]);

  final String code;
  final String? message;
}

class FacebookLoginException implements Exception {
  const FacebookLoginException([this.message]);

  final String? message;
}

abstract interface class AuthRemoteDataSource {
  Future<void> sendEmailSignInLink(String email);
  Future<UserCredential> signInWithEmailLink(String emailLink);
  Future<UserCredential> signInWithGoogle();
  Future<UserCredential> signInWithFacebook();
  Future<User?> currentUser();
  Future<void> signOut();
}

class FirebaseAuthDataSource implements AuthRemoteDataSource {
  FirebaseAuthDataSource({
    FirebaseAuth? firebaseAuth,
    FirebaseFunctions? firebaseFunctions,
  }) : _injectedAuth = firebaseAuth,
       _injectedFunctions = firebaseFunctions;

  final FirebaseAuth? _injectedAuth;
  final FirebaseFunctions? _injectedFunctions;
  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;
  final FacebookAuth _facebookAuth = FacebookAuth.instance;
  bool _googleInitialized = false;

  static const _firebaseApiKey = String.fromEnvironment('FIREBASE_API_KEY');
  static const _firebaseAppId = String.fromEnvironment('FIREBASE_APP_ID');
  static const _firebaseMessagingSenderId = String.fromEnvironment(
    'FIREBASE_MESSAGING_SENDER_ID',
  );
  static const _firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
  );
  static const _firebaseAuthDomain = String.fromEnvironment(
    'FIREBASE_AUTH_DOMAIN',
  );
  static const _googleServerClientId = String.fromEnvironment(
    'GOOGLE_SERVER_CLIENT_ID',
  );
  static const _googleClientId = String.fromEnvironment('GOOGLE_CLIENT_ID');
  static const _firebaseFunctionsRegion = String.fromEnvironment(
    'FIREBASE_FUNCTIONS_REGION',
    defaultValue: 'us-central1',
  );
  static const _pendingEmailKey = 'pending_email_link_sign_in';

  Future<FirebaseAuth> _auth() async {
    if (_injectedAuth != null) return _injectedAuth;
    if (Firebase.apps.isEmpty) {
      final hasExplicitOptions =
          _firebaseApiKey.isNotEmpty &&
          _firebaseAppId.isNotEmpty &&
          _firebaseMessagingSenderId.isNotEmpty &&
          _firebaseProjectId.isNotEmpty;

      // Android reads google-services.json and Apple platforms read
      // GoogleService-Info.plist. Explicit options are mainly for web/desktop.
      if (kIsWeb && !hasExplicitOptions) {
        throw const AuthenticationConfigurationException();
      }

      try {
        await Firebase.initializeApp(
          options: hasExplicitOptions
              ? FirebaseOptions(
                  apiKey: _firebaseApiKey,
                  appId: _firebaseAppId,
                  messagingSenderId: _firebaseMessagingSenderId,
                  projectId: _firebaseProjectId,
                  authDomain: _firebaseAuthDomain.isEmpty
                      ? null
                      : _firebaseAuthDomain,
                )
              : null,
        );
      } on FirebaseException {
        throw const AuthenticationConfigurationException();
      }
    }
    return FirebaseAuth.instance;
  }

  @override
  Future<void> sendEmailSignInLink(String email) async {
    await _auth();
    final functions =
        _injectedFunctions ??
        FirebaseFunctions.instanceFor(region: _firebaseFunctionsRegion);
    try {
      await functions.httpsCallable('requestEmailSignIn').call<void>({
        'email': email,
      });
    } on FirebaseFunctionsException catch (error) {
      throw EmailLinkDeliveryException(error.code, error.message);
    }
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_pendingEmailKey, email);
  }

  @override
  Future<UserCredential> signInWithEmailLink(String emailLink) async {
    final auth = await _auth();
    if (!auth.isSignInWithEmailLink(emailLink)) {
      throw FirebaseAuthException(
        code: 'invalid-email-link',
        message: 'The supplied URL is not an email sign-in link.',
      );
    }

    final preferences = await SharedPreferences.getInstance();
    final email = preferences.getString(_pendingEmailKey);
    if (email == null || email.isEmpty) {
      throw FirebaseAuthException(
        code: 'missing-email-for-link',
        message: 'No email is stored for this sign-in link.',
      );
    }

    final credential = await auth.signInWithEmailLink(
      email: email,
      emailLink: emailLink,
    );
    await preferences.remove(_pendingEmailKey);
    return credential;
  }

  @override
  Future<UserCredential> signInWithGoogle() async {
    final auth = await _auth();
    if (kIsWeb) return auth.signInWithPopup(GoogleAuthProvider());
    if (!_googleInitialized) {
      await _googleSignIn.initialize(
        clientId: _googleClientId.isEmpty ? null : _googleClientId,
        serverClientId: _googleServerClientId.isEmpty
            ? null
            : _googleServerClientId,
      );
      _googleInitialized = true;
    }
    final account = await _googleSignIn.authenticate();
    final credential = GoogleAuthProvider.credential(
      idToken: account.authentication.idToken,
    );
    return auth.signInWithCredential(credential);
  }

  @override
  Future<UserCredential> signInWithFacebook() async {
    final auth = await _auth();
    late final LoginResult result;
    try {
      result = await _facebookAuth.login(permissions: const ['email']);
    } catch (error) {
      throw FacebookLoginException(error.toString());
    }
    if (result.status == LoginStatus.cancelled) {
      throw const AuthenticationCancelled();
    }
    final token = result.accessToken;
    if (result.status != LoginStatus.success || token == null) {
      throw FacebookLoginException(result.message);
    }
    return auth.signInWithCredential(
      FacebookAuthProvider.credential(token.tokenString),
    );
  }

  @override
  Future<User?> currentUser() async => (await _auth()).currentUser;

  @override
  Future<void> signOut() async {
    final auth = await _auth();
    await auth.signOut();
    try {
      if (!_googleInitialized) {
        await _googleSignIn.initialize(
          clientId: _googleClientId.isEmpty ? null : _googleClientId,
          serverClientId: _googleServerClientId.isEmpty
              ? null
              : _googleServerClientId,
        );
        _googleInitialized = true;
      }
      await _googleSignIn.signOut();
    } catch (_) {
      // Firebase is already signed out; provider cleanup is best effort.
    }
    try {
      await _facebookAuth.logOut();
    } catch (_) {
      // Firebase is already signed out; provider cleanup is best effort.
    }
  }
}
