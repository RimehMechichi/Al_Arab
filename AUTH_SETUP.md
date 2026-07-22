# Firebase authentication setup

The app code supports email/password, Google, and Facebook through Firebase Authentication. Provider credentials are intentionally not stored in source control.

## Firebase

1. Create or select a Firebase project and register `com.alarab.news` as the Android app. Register the iOS bundle ID shown in Xcode if iOS is required.
2. In Firebase Authentication, enable **Email/Password**, **Google**, and **Facebook**. Add the Facebook App ID and App Secret to the Facebook provider.
3. Android now reads `android/app/google-services.json` through the Google Services Gradle plug-in. iOS reads `ios/Runner/GoogleService-Info.plist`. The `--dart-define` values below are only needed for web/desktop builds or as an explicit override:

```powershell
flutter run `
  --dart-define=FIREBASE_API_KEY=... `
  --dart-define=FIREBASE_APP_ID=... `
  --dart-define=FIREBASE_MESSAGING_SENDER_ID=... `
  --dart-define=FIREBASE_PROJECT_ID=... `
  --dart-define=FIREBASE_AUTH_DOMAIN=your-project.firebaseapp.com `
  --dart-define=GOOGLE_SERVER_CLIENT_ID=your-web-oauth-client.apps.googleusercontent.com
```

For iOS/macOS, also pass `--dart-define=GOOGLE_CLIENT_ID=your-ios-oauth-client.apps.googleusercontent.com`.

## Google native configuration

- Add the debug and release SHA-1/SHA-256 fingerprints to the Firebase Android app, then download the updated Firebase configuration.
- On iOS, add the reversed iOS OAuth client ID as a URL scheme in `ios/Runner/Info.plist`.

## Facebook native configuration

- Android: replace the placeholders in `android/app/src/main/res/values/auth_strings.xml` with the Meta App ID and Client Token. Add package `com.alarab.news` and every signing key hash in Meta for Developers.
- iOS: add `FacebookAppID`, `FacebookClientToken`, `FacebookDisplayName`, the `fb<APP_ID>` URL scheme, and Facebook query schemes to `ios/Runner/Info.plist`.
- Add Firebase's Facebook OAuth redirect URI to the valid OAuth redirect URIs in Meta for Developers.

Do not commit the Facebook App Secret. It belongs only in the Firebase/Meta consoles.
