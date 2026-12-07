import 'dart:convert';
import 'dart:io';

/// Response snapshot from `GET /api/health` on the CSE HUB Express backend.
class BackendHealthInfo {
  const BackendHealthInfo({
    required this.isOnline,
    required this.databaseMode,
    required this.firebaseAuthEnabled,
    required this.authMode,
    required this.clubsCount,
    required this.message,
  });

  final bool isOnline;
  final String databaseMode;
  final bool firebaseAuthEnabled;
  final String authMode;
  final int clubsCount;
  final String message;
}

/// Lightweight HTTP client connecting CSE HUB Flutter Android directly to the
/// Node.js + Express + Supabase + Firebase Auth backend (zero external packages).
class CseHubApiClient {
  CseHubApiClient({this.baseUrl = defaultAndroidEmulatorUrl});

  /// Android Emulator routes host `localhost:4000` through `10.0.2.2:4000`.
  static const String defaultAndroidEmulatorUrl = 'http://10.0.2.2:4000';

  String baseUrl;
  String? _bearerToken;

  String? get bearerToken => _bearerToken;

  void setBaseUrl(String url) {
    baseUrl = url.trim().replaceAll(RegExp(r'/+$'), '');
  }

  /// Attach either a Firebase Auth ID Token or a dev JWT returned by `/api/auth/login`.
  void setBearerToken(String? token) {
    _bearerToken = token;
  }

  Future<BackendHealthInfo> checkHealth() async {
    try {
      final data = await _request('GET', '/api/health');
      return BackendHealthInfo(
        isOnline: data['status'] == 'ok',
        databaseMode: (data['databaseMode'] as String?) ?? 'unknown',
        firebaseAuthEnabled: (data['firebaseAuthEnabled'] as bool?) ?? false,
        authMode: (data['authMode'] as String?) ?? 'hybrid',
        clubsCount: (data['clubsCount'] as int?) ?? 7,
        message: 'Connected to CSE HUB Backend API',
      );
    } catch (err) {
      return BackendHealthInfo(
        isOnline: false,
        databaseMode: 'offline_local_demo',
        firebaseAuthEnabled: false,
        authMode: 'offline',
        clubsCount: 7,
        message: 'Backend unreachable ($err). Using built-in offline demo data.',
      );
    }
  }

  /// Authenticates against `/api/auth/login` (dev/hybrid mode) and caches token.
  Future<Map<String, dynamic>> loginByAccountId(String accountId) async {
    final data = await _request(
      'POST',
      '/api/auth/login',
      body: {'accountId': accountId},
    );
    final token = data['token'] as String?;
    if (token != null) _bearerToken = token;
    return data;
  }

  /// Syncs an authenticated Firebase Auth ID Token with Supabase user profile.
  Future<Map<String, dynamic>> syncFirebaseToken(String firebaseIdToken) async {
    _bearerToken = firebaseIdToken;
    return _request('POST', '/api/auth/firebase-sync');
  }

  Future<Map<String, dynamic>> fetchClubs() => _request('GET', '/api/clubs');

  Future<Map<String, dynamic>> fetchEvents() => _request('GET', '/api/events');

  Future<Map<String, dynamic>> fetchSuperAdminDashboard() =>
      _request('GET', '/api/admin/dashboard');

  Future<Map<String, dynamic>> _request(
    String method,
    String path, {
    Map<String, dynamic>? body,
  }) async {
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 4);
    try {
      final uri = Uri.parse('$baseUrl$path');
      final request = await client.openUrl(method, uri);
      request.headers.set(HttpHeaders.contentTypeHeader, 'application/json');
      if (_bearerToken != null && _bearerToken!.isNotEmpty) {
        request.headers.set(
          HttpHeaders.authorizationHeader,
          'Bearer $_bearerToken',
        );
      }
      if (body != null) {
        request.write(jsonEncode(body));
      }
      final response = await request.close();
      final raw = await response.transform(utf8.decoder).join();
      final decoded = raw.isEmpty
          ? <String, dynamic>{}
          : jsonDecode(raw) as Map<String, dynamic>;
      if (response.statusCode >= 400) {
        throw HttpException(
          (decoded['error'] as String?) ?? 'HTTP ${response.statusCode}',
          uri: uri,
        );
      }
      return decoded;
    } finally {
      client.close(force: true);
    }
  }
}
