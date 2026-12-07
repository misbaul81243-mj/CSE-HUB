import 'dart:convert';
import 'dart:io';

import '../../core/config/app_env.dart';

/// Authenticated Firebase user session returned by Firebase Identity Toolkit.
class FirebaseAuthSession {
  const FirebaseAuthSession({
    required this.uid,
    required this.email,
    required this.idToken,
    required this.refreshToken,
    this.displayName,
  });

  final String uid;
  final String email;
  final String idToken;
  final String refreshToken;
  final String? displayName;
}

/// Clean exception with beginner-friendly Firebase Authentication error messages.
class FirebaseAuthException implements Exception {
  const FirebaseAuthException(this.message, {this.code});

  final String message;
  final String? code;

  @override
  String toString() => message;
}

/// Direct Firebase Authentication REST API client configured from
/// `google-services.json` (`cse-hub-4509e`) via [AppEnv].
///
/// Uses Dart's built-in `HttpClient` so it requires zero extra plugins and
/// produces genuine Firebase Auth ID Tokens accepted by the Express backend.
class FirebaseAuthService {
  const FirebaseAuthService();

  Future<FirebaseAuthSession> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final data = await _post(
      'accounts:signInWithPassword',
      {
        'email': email.trim(),
        'password': password,
        'returnSecureToken': true,
      },
    );

    return FirebaseAuthSession(
      uid: (data['localId'] as String?) ?? '',
      email: (data['email'] as String?) ?? email.trim(),
      idToken: (data['idToken'] as String?) ?? '',
      refreshToken: (data['refreshToken'] as String?) ?? '',
      displayName: data['displayName'] as String?,
    );
  }

  Future<FirebaseAuthSession> registerWithEmailAndPassword({
    required String email,
    required String password,
    required String displayName,
  }) async {
    final data = await _post(
      'accounts:signUp',
      {
        'email': email.trim(),
        'password': password,
        'returnSecureToken': true,
      },
    );

    final idToken = (data['idToken'] as String?) ?? '';
    if (displayName.trim().isNotEmpty && idToken.isNotEmpty) {
      try {
        await _post(
          'accounts:update',
          {
            'idToken': idToken,
            'displayName': displayName.trim(),
            'returnSecureToken': false,
          },
        );
      } catch (_) {
        // Non-fatal profile name sync
      }
    }

    return FirebaseAuthSession(
      uid: (data['localId'] as String?) ?? '',
      email: (data['email'] as String?) ?? email.trim(),
      idToken: idToken,
      refreshToken: (data['refreshToken'] as String?) ?? '',
      displayName: displayName.trim(),
    );
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _post(
      'accounts:sendOobCode',
      {
        'requestType': 'PASSWORD_RESET',
        'email': email.trim(),
      },
    );
  }

  Future<Map<String, dynamic>> _post(
    String endpoint,
    Map<String, dynamic> payload,
  ) async {
    if (!AppEnv.isFirebaseConfigured) {
      throw const FirebaseAuthException(
        'Firebase API key is missing in AppEnv configuration.',
      );
    }

    final uri = Uri.parse(
      '${AppEnv.firebaseAuthBaseUrl}/$endpoint?key=${Uri.encodeQueryComponent(AppEnv.firebaseApiKey)}',
    );
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 8);

    try {
      final request = await client.postUrl(uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      request.write(jsonEncode(payload));

      final response = await request.close();
      final raw = await response.transform(utf8.decoder).join();
      final decoded = raw.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(raw) as Map<String, dynamic>;

      if (response.statusCode >= 400) {
        final errorObj = decoded['error'] as Map<String, dynamic>?;
        final rawCode = (errorObj?['message'] as String?) ??
            'HTTP_${response.statusCode}';
        throw FirebaseAuthException(
          _friendlyErrorMessage(rawCode),
          code: rawCode,
        );
      }
      return decoded;
    } on SocketException {
      throw const FirebaseAuthException(
        'No internet connection to reach Firebase Authentication.',
        code: 'NETWORK_ERROR',
      );
    } finally {
      client.close(force: true);
    }
  }

  String _friendlyErrorMessage(String rawCode) {
    final code = rawCode.split(':').first.trim();
    return switch (code) {
      'EMAIL_EXISTS' => 'This email is already registered. Try signing in instead.',
      'EMAIL_NOT_FOUND' => 'No account found with this email in Firebase Auth.',
      'INVALID_PASSWORD' ||
      'INVALID_LOGIN_CREDENTIALS' =>
        'Incorrect email or password.',
      'USER_DISABLED' => 'This Firebase account has been disabled.',
      'WEAK_PASSWORD' => 'Password must be at least 6 characters long.',
      'TOO_MANY_ATTEMPTS_TRY_LATER' =>
        'Too many attempts. Please wait a moment and try again.',
      'OPERATION_NOT_ALLOWED' =>
        'Enable Email/Password sign-in in Firebase Console → Authentication → Sign-in method.',
      _ => 'Firebase Auth failed: $rawCode',
    };
  }
}
