import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_facebook_auth/flutter_facebook_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthenticationCancelled implements Exception {
  const AuthenticationCancelled();
}

class AuthenticationConfigurationException implements Exception {
  const AuthenticationConfigurationException();
}

abstract interface class AuthRemoteDataSource {
  Future<UserCredential> signInWithEmail(String email, String password);
  Future<UserCredential> signInWithGoogle();
  Future<UserCredential> signInWithFacebook();
  Future<User?> currentUser();
  Future<void> signOut();
}

class FirebaseAuthDataSource implements AuthRemoteDataSource {
  FirebaseAuthDataSource({FirebaseAuth? firebaseAuth})
    : _injectedAuth = firebaseAuth;

  final FirebaseAuth? _injectedAuth;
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
  Future<UserCredential> signInWithEmail(String email, String password) async {
    final auth = await _auth();
    return auth.signInWithEmailAndPassword(email: email, password: password);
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
    if (kIsWeb) return auth.signInWithPopup(FacebookAuthProvider());
    final result = await _facebookAuth.login(permissions: const ['email']);
    if (result.status == LoginStatus.cancelled) {
      throw const AuthenticationCancelled();
    }
    final token = result.accessToken;
    if (result.status != LoginStatus.success || token == null) {
      throw FirebaseAuthException(
        code: 'facebook-sign-in-failed',
        message: result.message,
      );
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
