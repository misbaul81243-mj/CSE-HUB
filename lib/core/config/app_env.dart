/// Frontend environment configuration synced with `google-services.json`
/// and `.env.example`.
///
/// Values can be overridden at build time with `--dart-define-from-file=.env`
/// or `--dart-define=FIREBASE_API_KEY=...`, while defaulting cleanly to your
/// configured Firebase project (`cse-hub-4509e`) so Android Studio Run works
/// immediately with zero extra flags.
abstract final class AppEnv {
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:4000',
  );

  static const String firebaseProjectId = String.fromEnvironment(
    'FIREBASE_PROJECT_ID',
    defaultValue: 'cse-hub-4509e',
  );

  static const String firebaseProjectNumber = String.fromEnvironment(
    'FIREBASE_PROJECT_NUMBER',
    defaultValue: '468510867039',
  );

  static const String firebaseStorageBucket = String.fromEnvironment(
    'FIREBASE_STORAGE_BUCKET',
    defaultValue: 'cse-hub-4509e.firebasestorage.app',
  );

  static const String firebaseApiKey = String.fromEnvironment(
    'FIREBASE_API_KEY',
    defaultValue: 'AIzaSyBc9SRC5J2ddMxzsWHf5Xodo22hnHIrPyM',
  );

  static const String firebaseAppId = String.fromEnvironment(
    'FIREBASE_APP_ID',
    defaultValue: '1:468510867039:android:0225576cbab411c7a8a5ea',
  );

  static const String firebaseAndroidPackage = String.fromEnvironment(
    'FIREBASE_ANDROID_PACKAGE',
    defaultValue: 'com.csehub.app',
  );

  static const String firebaseAuthBaseUrl = String.fromEnvironment(
    'FIREBASE_AUTH_BASE_URL',
    defaultValue: 'https://identitytoolkit.googleapis.com/v1',
  );

  static bool get isFirebaseConfigured =>
      firebaseProjectId.isNotEmpty && firebaseApiKey.isNotEmpty;
}
