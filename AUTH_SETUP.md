# Firebase authentication setup

The app code supports passwordless email links, Google, and Facebook through Firebase Authentication. It also supports continuing as a guest.

## Firebase

1. Create or select a Firebase project and register `com.alarab.news` as the Android app. Register the iOS bundle ID shown in Xcode if iOS is required.
2. In Firebase Authentication, enable **Email/Password**, **Email link (passwordless sign-in)**, **Google**, and **Facebook**. Firebase requires the Email/Password provider to be enabled for passwordless email links, but the app does not show or accept passwords.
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

- The Android Meta App ID is configured as `1419002236959446` in `android/app/src/main/res/values/auth_strings.xml`.
- Copy the Meta Client Token from **Meta for Developers > App settings > Advanced > Security > Client token**, add it as `facebook_client_token` in that XML file, and add `com.facebook.sdk.ClientToken` metadata in the Android manifest.
- In Meta for Developers, add Android package `com.alarab.news`, the launcher activity `com.alarab.news.MainActivity`, and the debug/release key hashes.
- In Firebase Authentication > Facebook, enable the provider and enter the same Meta App ID and the Meta App Secret. Add Firebase's OAuth redirect URI to the valid OAuth redirect URIs in Meta.

## Passwordless email-link configuration

- In Firebase Authentication > Settings > Authorized domains, confirm that `al-arab-21a55.firebaseapp.com` is listed.
- In Firebase Hosting, confirm the default `al-arab-21a55.firebaseapp.com` site is available. The app uses the current Firebase Hosting-based email action links, not the retired Firebase Dynamic Links service.
- Add the Android debug and release SHA-1 and SHA-256 fingerprints in Firebase Project Settings so Android App Links can be associated with `com.alarab.news`.
- The native incoming-link channel is currently implemented for Android. Add the equivalent Universal Links handler before enabling passwordless email login in an iOS release.

### Trigger Email SMTP delivery

The Flutter client calls the `requestEmailSignIn` callable function. That trusted function generates a real Firebase Authentication sign-in link with the Admin SDK and writes the final email to the protected Firestore `mail` collection. The Trigger Email extension then sends it through the configured SMTP provider.

1. Create a Cloud Firestore database for project `al-arab-21a55`.
2. In Firebase Authentication, enable **Email/Password** and **Email link (passwordless sign-in)**.
3. Install the official **Trigger Email from Firestore** extension (`firebase/firestore-send-email`).
4. Configure its email collection as `mail`, enter an SMTP URI/username and SMTP password from Brevo, Mailgun, SendGrid, Gmail, or another provider, and configure a verified default FROM address.
5. Install Firebase CLI, sign in, then deploy the backend and the rules:

```powershell
npm install -g firebase-tools
firebase login
firebase use al-arab-21a55
firebase deploy --only functions:requestEmailSignIn,firestore:rules
```

The mobile app is deliberately denied direct access to `mail`; this prevents anyone from using the APK to send arbitrary messages. The function also limits each email address to one request per minute.

The continuation URL is configured in `functions/index.js` as `https://al-arab-21a55.firebaseapp.com/email-sign-in`. The callable function and Flutter client currently use the `us-central1` region. If the function is deployed elsewhere, update `REGION` in the function and run Flutter with the matching region:

```powershell
flutter run `
  --dart-define=FIREBASE_FUNCTIONS_REGION=your-region
```
