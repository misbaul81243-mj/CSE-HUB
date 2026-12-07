import 'dart:convert';
import 'dart:io';

import '../../core/config/app_env.dart';

/// Response snapshot from `GET /api/health` on the CSE HUB Express backend.
class BackendHealthInfo {
  const BackendHealthInfo({
    required this.isOnline,
    required this.databaseMode,
    required this.firebaseAuthEnabled,
    required this.authMode,
    required this.clubsCount,
    required this.message,
    this.firebaseProjectId,
  });

  final bool isOnline;
  final String databaseMode;
  final bool firebaseAuthEnabled;
  final String authMode;
  final int clubsCount;
  final String message;
  final String? firebaseProjectId;
}

/// Complete HTTP client connecting CSE HUB Flutter Android directly to the
/// Node.js + Express + Supabase + Firebase Auth backend (zero external packages).
class CseHubApiClient {
  CseHubApiClient({this.baseUrl = defaultAndroidEmulatorUrl});

  /// Android Emulator routes host `localhost:4000` through `10.0.2.2:4000`.
  static const String defaultAndroidEmulatorUrl = AppEnv.apiBaseUrl;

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

  // ---------------------------------------------------------------------------
  // HEALTH & AUTH
  // ---------------------------------------------------------------------------
  Future<BackendHealthInfo> checkHealth() async {
    try {
      final data = await _request('GET', '/api/health');
      return BackendHealthInfo(
        isOnline: data['status'] == 'ok',
        databaseMode: (data['databaseMode'] as String?) ?? 'unknown',
        firebaseAuthEnabled: (data['firebaseAuthEnabled'] as bool?) ?? false,
        authMode: (data['authMode'] as String?) ?? 'hybrid',
        clubsCount: (data['clubsCount'] as int?) ?? 7,
        firebaseProjectId: data['firebaseProjectId'] as String?,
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

  Future<Map<String, dynamic>> syncFirebaseToken(String firebaseIdToken) async {
    _bearerToken = firebaseIdToken;
    return _request('POST', '/api/auth/firebase-sync');
  }

  Future<Map<String, dynamic>> registerStudent({
    required String name,
    required String studentId,
    required String email,
    required String batch,
    required String session,
    required List<String> interestedClubIds,
  }) async {
    final data = await _request(
      'POST',
      '/api/auth/register',
      body: {
        'name': name,
        'studentId': studentId,
        'email': email,
        'batch': batch,
        'session': session,
        'interestedClubIds': interestedClubIds,
      },
    );
    final token = data['token'] as String?;
    if (token != null) _bearerToken = token;
    return data;
  }

  // ---------------------------------------------------------------------------
  // LEVEL 1: SUPER ADMIN ENDPOINTS
  // ---------------------------------------------------------------------------
  Future<Map<String, dynamic>> fetchSuperAdminDashboard() =>
      _request('GET', '/api/admin/dashboard');

  Future<Map<String, dynamic>> publishDepartmentAnnouncement({
    required String title,
    required String summary,
    required String details,
    required String category,
    required bool isUrgent,
  }) =>
      _request(
        'POST',
        '/api/admin/announcements',
        body: {
          'title': title,
          'summary': summary,
          'details': details,
          'category': category,
          'isUrgent': isUrgent,
        },
      );

  Future<Map<String, dynamic>> reviewCentralApproval({
    required String requestId,
    required String decision,
    required String comment,
  }) =>
      _request(
        'PATCH',
        '/api/admin/approvals/$requestId',
        body: {'decision': decision, 'comment': comment},
      );

  Future<Map<String, dynamic>> handoverClubLeader({
    required String clubId,
    required String roleType,
    required String newLeaderName,
    required String newLeaderStudentId,
    required String tenure,
    required String reason,
  }) =>
      _request(
        'POST',
        '/api/admin/clubs/$clubId/handover',
        body: {
          'roleType': roleType,
          'newLeaderName': newLeaderName,
          'newLeaderStudentId': newLeaderStudentId,
          'tenure': tenure,
          'reason': reason,
        },
      );

  Future<Map<String, dynamic>> toggleClubLeaderStatus({
    required String clubId,
    required String roleType,
    required bool isActive,
  }) =>
      _request(
        'PATCH',
        '/api/admin/clubs/$clubId/leader-status',
        body: {'roleType': roleType, 'isActive': isActive},
      );

  // ---------------------------------------------------------------------------
  // LEVEL 2 & 3: CLUBS & GS / AGS / EXECUTIVE ENDPOINTS
  // ---------------------------------------------------------------------------
  Future<Map<String, dynamic>> fetchClubs() => _request('GET', '/api/clubs');

  Future<Map<String, dynamic>> applyToClub(String clubId, {String? note}) =>
      _request(
        'POST',
        '/api/clubs/$clubId/apply',
        body: {'note': note ?? 'Applied via CSE HUB Android App'},
      );

  Future<Map<String, dynamic>> publishClubNotice({
    required String clubId,
    required String title,
    required String message,
    required bool isPinned,
  }) =>
      _request(
        'POST',
        '/api/clubs/$clubId/notices',
        body: {'title': title, 'message': message, 'isPinned': isPinned},
      );

  Future<Map<String, dynamic>> deleteClubNotice({
    required String clubId,
    required String noticeId,
  }) =>
      _request('DELETE', '/api/clubs/$clubId/notices/$noticeId');

  Future<Map<String, dynamic>> addClubMember({
    required String clubId,
    required String studentName,
    required String studentId,
    required String batch,
    required String roleTitle,
  }) =>
      _request(
        'POST',
        '/api/clubs/$clubId/members',
        body: {
          'studentName': studentName,
          'studentId': studentId,
          'batch': batch,
          'roleTitle': roleTitle,
        },
      );

  Future<Map<String, dynamic>> updateMembershipStatus({
    required String clubId,
    required String recordId,
    required String status,
  }) =>
      _request(
        'PATCH',
        '/api/clubs/$clubId/members/$recordId/status',
        body: {'status': status},
      );

  Future<Map<String, dynamic>> configureExecutivePermissions({
    required String clubId,
    required String recordId,
    required bool isExecutive,
    required List<String> permissions,
  }) =>
      _request(
        'PATCH',
        '/api/clubs/$clubId/members/$recordId/executive',
        body: {'isExecutive': isExecutive, 'permissions': permissions},
      );

  Future<Map<String, dynamic>> createClubClass({
    required String clubId,
    required String title,
    required String instructor,
    required String schedule,
    required String venue,
    required String materialNote,
  }) =>
      _request(
        'POST',
        '/api/clubs/$clubId/classes',
        body: {
          'title': title,
          'instructor': instructor,
          'schedule': schedule,
          'venue': venue,
          'materialNote': materialNote,
        },
      );

  Future<Map<String, dynamic>> toggleClassAttendance({
    required String clubId,
    required String classId,
    required String studentName,
    required bool present,
  }) =>
      _request(
        'PATCH',
        '/api/clubs/$clubId/classes/$classId/attendance',
        body: {'studentName': studentName, 'present': present},
      );

  Future<Map<String, dynamic>> submitCentralProposal({
    required String clubId,
    required String category,
    required String title,
    required String summary,
  }) =>
      _request(
        'POST',
        '/api/clubs/$clubId/proposals',
        body: {'category': category, 'title': title, 'summary': summary},
      );

  // ---------------------------------------------------------------------------
  // EVENTS, DYNAMIC TEAMS & COMMUNITY
  // ---------------------------------------------------------------------------
  Future<Map<String, dynamic>> fetchEvents() => _request('GET', '/api/events');

  Future<Map<String, dynamic>> createClubEvent({
    required String clubId,
    required String title,
    required String category,
    required String description,
    required String date,
    required String time,
    required String venue,
    required String deadline,
    required int limit,
    required bool isWorkshop,
    required List<String> highlights,
  }) =>
      _request(
        'POST',
        '/api/events',
        body: {
          'clubId': clubId,
          'title': title,
          'category': category,
          'description': description,
          'date': date,
          'time': time,
          'venue': venue,
          'registrationDeadline': deadline,
          'participantLimit': limit,
          'isWorkshop': isWorkshop,
          'highlights': highlights,
        },
      );

  Future<Map<String, dynamic>> registerForEvent(
    String eventId, {
    String? teamOrNote,
  }) =>
      _request(
        'POST',
        '/api/events/$eventId/register',
        body: {'teamOrNote': teamOrNote ?? ''},
      );

  Future<Map<String, dynamic>> cancelEventRegistration(String eventId) =>
      _request('DELETE', '/api/events/$eventId/register');

  Future<Map<String, dynamic>> createTeamCompetition({
    required String clubId,
    required String title,
    required String preset,
    required String description,
    required int minTeamSize,
    required int maxTeamSize,
    required String formationDeadline,
    required String registrationDeadline,
    required String eligibility,
    required List<String> suggestedRoles,
  }) =>
      _request(
        'POST',
        '/api/teams/competitions',
        body: {
          'clubId': clubId,
          'title': title,
          'preset': preset,
          'description': description,
          'minTeamSize': minTeamSize,
          'maxTeamSize': maxTeamSize,
          'teamFormationDeadline': formationDeadline,
          'registrationDeadline': registrationDeadline,
          'eligibility': eligibility,
          'suggestedRoles': suggestedRoles,
        },
      );

  Future<Map<String, dynamic>> createDynamicTeam({
    required String competitionId,
    required String teamName,
    required String leaderRoleTag,
    required bool isOpenForRequests,
    required List<String> lookingForRoles,
  }) =>
      _request(
        'POST',
        '/api/teams',
        body: {
          'competitionId': competitionId,
          'teamName': teamName,
          'leaderRoleTag': leaderRoleTag,
          'isOpenForRequests': isOpenForRequests,
          'lookingForRoles': lookingForRoles,
        },
      );

  Future<Map<String, dynamic>> inviteToTeam({
    required String teamId,
    required String invitedStudentId,
    required String invitedStudentName,
    required String roleTag,
  }) =>
      _request(
        'POST',
        '/api/teams/$teamId/invite',
        body: {
          'invitedStudentId': invitedStudentId,
          'invitedStudentName': invitedStudentName,
          'roleTag': roleTag,
        },
      );

  Future<Map<String, dynamic>> requestJoinOpenTeam({
    required String teamId,
    required String roleTag,
  }) =>
      _request(
        'POST',
        '/api/teams/$teamId/join-request',
        body: {'roleTag': roleTag},
      );

  Future<Map<String, dynamic>> respondToTeamInvitation({
    required String invitationId,
    required bool accept,
  }) =>
      _request(
        'POST',
        '/api/teams/invitations/$invitationId/respond',
        body: {'accept': accept},
      );

  Future<Map<String, dynamic>> submitTeamForApproval(String teamId) =>
      _request('POST', '/api/teams/$teamId/submit');

  Future<Map<String, dynamic>> transferTeamLeader({
    required String teamId,
    required String newLeaderStudentId,
  }) =>
      _request(
        'PATCH',
        '/api/teams/$teamId/transfer-leader',
        body: {'newLeaderStudentId': newLeaderStudentId},
      );

  Future<Map<String, dynamic>> removeTeamMember({
    required String teamId,
    required String studentId,
  }) =>
      _request('DELETE', '/api/teams/$teamId/members/$studentId');

  Future<Map<String, dynamic>> cancelTeam({
    required String teamId,
    required String reason,
  }) =>
      _request(
        'PATCH',
        '/api/teams/$teamId/cancel',
        body: {'reason': reason},
      );

  Future<Map<String, dynamic>> reviewTeam({
    required String teamId,
    required String decision,
    required bool lockTeam,
    required String comment,
  }) =>
      _request(
        'PATCH',
        '/api/teams/$teamId/review',
        body: {
          'decision': decision,
          'lockTeam': lockTeam,
          'comment': comment,
        },
      );

  Future<Map<String, dynamic>> createCommunityPost({
    required String type,
    required String title,
    required String content,
    required List<String> tags,
    required List<String> lookingForRoles,
  }) =>
      _request(
        'POST',
        '/api/community/posts',
        body: {
          'type': type,
          'title': title,
          'content': content,
          'tags': tags,
          'lookingForRoles': lookingForRoles,
        },
      );

  Future<Map<String, dynamic>> togglePostLike(String postId) =>
      _request('POST', '/api/community/posts/$postId/like');

  Future<Map<String, dynamic>> addPostComment(String postId, String content) =>
      _request(
        'POST',
        '/api/community/posts/$postId/comments',
        body: {'content': content},
      );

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
