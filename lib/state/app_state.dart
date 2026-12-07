import 'package:material_ui/material_ui.dart';

import '../data/api/cse_hub_api_client.dart';
import '../data/api/firebase_auth_service.dart';
import '../data/repositories/cse_hub_repository.dart';
import '../data/repositories/local_cse_hub_repository.dart';
import '../models/achievement_model.dart';
import '../models/announcement_model.dart';
import '../models/club_model.dart';
import '../models/community_post_model.dart';
import '../models/event_model.dart';
import '../models/governance_models.dart';
import '../models/notification_model.dart';
import '../models/resource_model.dart';
import '../models/student_model.dart';
import '../models/team_formation_models.dart';

/// Central reactive state controller for CSE HUB.
///
/// Enforces 4-level Role-Based Access Control (RBAC), strict club-scoped data
/// isolation, two-tier central approvals, audit logging, and the universal
/// dynamic team formation engine. Backed by [CseHubRepository] for future
/// Firebase Auth, Firestore, Storage, and FCM integration.
class AppState extends ChangeNotifier {
  AppState({this.repository = const LocalCseHubRepository()}) {
    _student = repository.getDefaultStudent();
    _clubs = repository.getClubs();
    _events = repository.getEvents();
    _announcements = repository.getDepartmentAnnouncements();
    _recentActivities = repository.getRecentActivities();
    _communityPosts = repository.getCommunityPosts();
    _resources = repository.getResources();
    _notifications = repository.getNotifications();
    _achievements = repository.getAchievements();
    _certificates = repository.getCertificates();
    _bookmarkedResourceIds = {'res_prog_1', 'res_ai_2'};

    // Governance & Dynamic Team data
    _governanceAccounts = repository.getGovernanceAccounts();
    _clubLeaderships = repository.getClubLeaderships();
    _studentDirectory = repository.getStudentDirectory();
    _membershipRecords = repository.getMembershipRecords();
    _clubClasses = repository.getClubClasses();
    _approvalRequests = repository.getApprovalRequests();
    _auditLogs = repository.getAuditLogs();
    _teamCompetitions = repository.getTeamCompetitions();
    _dynamicTeams = repository.getDynamicTeams();
    _teamInvitations = repository.getTeamInvitations();

    // Default active account matches the default student (Arafat Rahman)
    _activeAccount = _governanceAccounts.firstWhere(
      (a) => a.role == UserRole.student,
      orElse: () => _governanceAccounts.first,
    );
  }

  final CseHubRepository repository;

  late StudentModel _student;
  late List<ClubModel> _clubs;
  late List<EventModel> _events;
  late List<DepartmentAnnouncement> _announcements;
  late List<RecentActivityModel> _recentActivities;
  late List<CommunityPost> _communityPosts;
  late List<ResourceModel> _resources;
  late List<AppNotification> _notifications;
  late List<AchievementModel> _achievements;
  late List<CertificateModel> _certificates;
  late Set<String> _bookmarkedResourceIds;

  // Governance & Team Formation collections
  late List<GovernanceAccount> _governanceAccounts;
  late List<ClubLeadership> _clubLeaderships;
  late List<TeamMemberEntry> _studentDirectory;
  late List<ClubMembershipRecord> _membershipRecords;
  late List<ClubClassSession> _clubClasses;
  late List<CentralApprovalRequest> _approvalRequests;
  late List<AuditLogEntry> _auditLogs;
  late List<TeamCompetition> _teamCompetitions;
  late List<DynamicTeam> _dynamicTeams;
  late List<TeamInvitation> _teamInvitations;
  late GovernanceAccount _activeAccount;
  final FirebaseAuthService _firebaseAuth = const FirebaseAuthService();
  final CseHubApiClient _apiClient = CseHubApiClient();
  FirebaseAuthSession? _firebaseSession;
  BackendHealthInfo? _backendHealth;
  bool _backendSyncEnabled = true;

  bool _isLoggedIn = false;
  bool _isDarkMode = true;
  int _selectedTabIndex = 0;

  // Settings preferences
  bool _pushNotificationsEnabled = true;
  bool _eventRemindersEnabled = true;
  bool _clubUpdatesEnabled = true;
  bool _communityAlertsEnabled = true;

  // Core Getters
  StudentModel get student => _student;
  GovernanceAccount get activeAccount => _activeAccount;
  UserRole get currentRole => _activeAccount.role;
  bool get isSuperAdmin => _activeAccount.role.isSuperAdmin;
  bool get isClubAdminOrExec =>
      _activeAccount.role.isClubAdmin ||
      _activeAccount.role == UserRole.clubExecutive;

  List<ClubModel> get clubs => List.unmodifiable(_clubs);
  List<EventModel> get events => List.unmodifiable(_events);
  List<DepartmentAnnouncement> get announcements =>
      List.unmodifiable(_announcements);
  List<RecentActivityModel> get recentActivities =>
      List.unmodifiable(_recentActivities);
  List<CommunityPost> get communityPosts => List.unmodifiable(_communityPosts);
  List<ResourceModel> get resources => List.unmodifiable(_resources);
  List<AppNotification> get notifications => List.unmodifiable(_notifications);
  List<AchievementModel> get achievements => List.unmodifiable(_achievements);
  List<CertificateModel> get certificates => List.unmodifiable(_certificates);
  Set<String> get bookmarkedResourceIds =>
      Set.unmodifiable(_bookmarkedResourceIds);

  List<GovernanceAccount> get governanceAccounts =>
      List.unmodifiable(_governanceAccounts);
  List<ClubLeadership> get clubLeaderships =>
      List.unmodifiable(_clubLeaderships);
  List<TeamMemberEntry> get studentDirectory =>
      List.unmodifiable(_studentDirectory);
  List<ClubMembershipRecord> get membershipRecords =>
      List.unmodifiable(_membershipRecords);
  List<ClubClassSession> get clubClasses => List.unmodifiable(_clubClasses);
  List<CentralApprovalRequest> get approvalRequests =>
      List.unmodifiable(_approvalRequests);
  List<AuditLogEntry> get auditLogs => List.unmodifiable(_auditLogs);
  List<TeamCompetition> get teamCompetitions =>
      List.unmodifiable(_teamCompetitions);
  List<DynamicTeam> get dynamicTeams => List.unmodifiable(_dynamicTeams);
  List<TeamInvitation> get teamInvitations =>
      List.unmodifiable(_teamInvitations);

  bool get isLoggedIn => _isLoggedIn;
  bool get isFirebaseAuthenticated => _firebaseSession != null;
  FirebaseAuthSession? get firebaseSession => _firebaseSession;
  CseHubApiClient get apiClient => _apiClient;
  BackendHealthInfo? get backendHealth => _backendHealth;
  bool get isBackendOnline => _backendHealth?.isOnline ?? false;
  bool get backendSyncEnabled => _backendSyncEnabled;
  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  int get selectedTabIndex => _selectedTabIndex;

  bool get pushNotificationsEnabled => _pushNotificationsEnabled;
  bool get eventRemindersEnabled => _eventRemindersEnabled;
  bool get clubUpdatesEnabled => _clubUpdatesEnabled;
  bool get communityAlertsEnabled => _communityAlertsEnabled;

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  int get pendingApprovalCount =>
      _approvalRequests.where((r) => r.status == ApprovalStatus.pending).length;

  int get totalExecutivesCount =>
      _membershipRecords.where((m) => m.isExecutive && m.status == MembershipStatus.approved).length;

  int get activeTeamsCount => _dynamicTeams
      .where((t) => t.approvalStatus != TeamApprovalStatus.cancelled)
      .length;

  int get totalAchievementPoints =>
      _achievements.fold<int>(0, (sum, item) => sum + item.points);

  List<EventModel> get upcomingEvents =>
      _events.where((e) => !e.isPast).toList();

  List<EventModel> get pastEvents => _events.where((e) => e.isPast).toList();

  List<EventModel> get featuredWorkshops =>
      _events.where((e) => !e.isPast && e.isWorkshop).toList();

  // Permission Helpers (Enforced in Business Logic, NOT UI-only!)
  bool canManageClub(String clubId) => _activeAccount.canManageClub(clubId);

  bool hasPermission(String clubId, ClubPermission permission) =>
      _activeAccount.hasClubPermission(clubId, permission);

  ClubLeadership getLeadershipForClub(String clubId) {
    return _clubLeaderships.firstWhere(
      (l) => l.clubId == clubId,
      orElse: () => ClubLeadership(
        clubId: clubId,
        tenure: '2026–2027 Committee',
        gsName: 'Unassigned',
        gsStudentId: '-',
        gsActive: false,
        agsName: 'Unassigned',
        agsStudentId: '-',
        agsActive: false,
      ),
    );
  }

  List<ClubMembershipRecord> membershipsForClub(String clubId) =>
      _membershipRecords.where((m) => m.clubId == clubId).toList();

  List<ClubClassSession> classesForClub(String clubId) =>
      _clubClasses.where((c) => c.clubId == clubId).toList();

  List<CentralApprovalRequest> approvalsForClub(String clubId) =>
      _approvalRequests.where((a) => a.clubId == clubId).toList();

  List<TeamCompetition> competitionsForClub(String clubId) =>
      _teamCompetitions.where((c) => c.clubId == clubId).toList();

  List<DynamicTeam> teamsForCompetition(String competitionId) =>
      _dynamicTeams.where((t) => t.competitionId == competitionId).toList();

  List<DynamicTeam> teamsForClub(String clubId) =>
      _dynamicTeams.where((t) => t.clubId == clubId).toList();

  List<TeamInvitation> pendingInvitationsForCurrentUser() => _teamInvitations
      .where(
        (inv) =>
            !inv.isJoinRequest &&
            inv.invitedStudentId == _student.studentId &&
            inv.status == InvitationStatus.pending,
      )
      .toList();

  List<TeamInvitation> pendingJoinRequestsForTeam(String teamId) =>
      _teamInvitations
          .where(
            (inv) =>
                inv.isJoinRequest &&
                inv.teamId == teamId &&
                inv.status == InvitationStatus.pending,
          )
          .toList();

  ClubModel? getClubById(String id) {
    for (final club in _clubs) {
      if (club.id == id) return club;
    }
    return null;
  }

  EventModel? getEventById(String id) {
    for (final event in _events) {
      if (event.id == id) return event;
    }
    return null;
  }

  TeamCompetition? getCompetitionById(String id) {
    for (final comp in _teamCompetitions) {
      if (comp.id == id) return comp;
    }
    return null;
  }

  List<EventModel> upcomingEventsForClub(String clubId) =>
      _events.where((e) => e.clubId == clubId && !e.isPast).toList();

  List<EventModel> pastEventsForClub(String clubId) =>
      _events.where((e) => e.clubId == clubId && e.isPast).toList();

  List<ResourceModel> resourcesForClub(ClubModel club) {
    final direct = _resources.where((r) => r.clubId == club.id).toList();
    if (direct.isNotEmpty) return direct;
    return _resources
        .where((r) => r.category == club.resourceCategory)
        .toList();
  }

  bool isClubJoined(String clubId) => _student.joinedClubIds.contains(clubId);

  bool hasPendingClubApplication(String clubId) => _membershipRecords.any(
        (m) =>
            m.clubId == clubId &&
            m.studentId == _student.studentId &&
            m.status == MembershipStatus.pending,
      );

  bool isEventRegistered(String eventId) =>
      _student.registeredEventIds.contains(eventId);

  bool isResourceBookmarked(String resourceId) =>
      _bookmarkedResourceIds.contains(resourceId);

  // Navigation tab
  void setTabIndex(int index) {
    if (_selectedTabIndex == index) return;
    _selectedTabIndex = index;
    notifyListeners();
  }

  // ===========================================================================
  // AUTH & ROLE SWITCHING
  // ===========================================================================

  /// Checks connectivity with the Express backend and authenticates the active
  /// session so all subsequent mutations sync live to Express + Supabase.
  Future<BackendHealthInfo> connectToBackend({String? customBaseUrl}) async {
    if (customBaseUrl != null && customBaseUrl.trim().isNotEmpty) {
      _apiClient.setBaseUrl(customBaseUrl);
    }
    final info = await _apiClient.checkHealth();
    _backendHealth = info;
    if (info.isOnline) {
      await _authenticateBackendForActiveRole();
    }
    notifyListeners();
    return info;
  }

  void setBackendSyncEnabled(bool enabled) {
    _backendSyncEnabled = enabled;
    notifyListeners();
  }

  Future<void> _authenticateBackendForActiveRole() async {
    if (!_backendSyncEnabled) return;
    try {
      if (_firebaseSession != null) {
        await _apiClient.syncFirebaseToken(_firebaseSession!.idToken);
      } else {
        await _apiClient.loginByAccountId(_activeAccount.id);
      }
    } catch (_) {
      // Backend may be offline during local-only testing
    }
  }

  void _syncBackend(Future<dynamic> Function() action) {
    if (!_backendSyncEnabled || !isBackendOnline) return;
    Future<void>(() async {
      try {
        if (_apiClient.bearerToken == null) {
          await _authenticateBackendForActiveRole();
        }
        await action();
      } catch (_) {
        // Keep UI responsive even if local network drops momentarily
      }
    });
  }

  void switchActiveAccount(String accountId) {
    final found = _governanceAccounts.firstWhere(
      (a) => a.id == accountId,
      orElse: () => _activeAccount,
    );
    _activeAccount = found;
    _syncStudentProfileFromAccount(found);
    _isLoggedIn = true;
    if (isBackendOnline) {
      _authenticateBackendForActiveRole();
    }
    notifyListeners();
  }

  void _syncStudentProfileFromAccount(GovernanceAccount account) {
    final joined = List<String>.from(_student.joinedClubIds);
    if (account.managedClubId != null &&
        !joined.contains(account.managedClubId)) {
      joined.add(account.managedClubId!);
    }
    _student = _student.copyWith(
      id: account.id,
      name: account.name,
      studentId: account.studentId,
      email: account.email,
      batch: account.batch,
      session: account.session,
      avatarInitials: account.initials,
      joinedClubIds: joined,
    );
  }

  void loginWithCredentials({required String email}) {
    final normalizedEmail = email.trim().toLowerCase();
    final matched = _governanceAccounts.where(
      (a) => a.email.toLowerCase() == normalizedEmail,
    );
    if (matched.isNotEmpty) {
      switchActiveAccount(matched.first.id);
      _selectedTabIndex = 0;
      return;
    }

    if (normalizedEmail.isNotEmpty &&
        normalizedEmail != _student.email.toLowerCase()) {
      final rawName = normalizedEmail.split('@').first.replaceAll('.', ' ');
      final displayName = rawName
          .split(' ')
          .where((part) => part.isNotEmpty)
          .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
          .join(' ');
      final studentAcc = GovernanceAccount(
        id: 'acc_custom_${DateTime.now().millisecondsSinceEpoch}',
        name: displayName.isNotEmpty ? displayName : _student.name,
        studentId: _student.studentId,
        email: email.trim(),
        batch: _student.batch,
        session: _student.session,
        role: UserRole.student,
      );
      _activeAccount = studentAcc;
      _syncStudentProfileFromAccount(studentAcc);
    }
    _isLoggedIn = true;
    _selectedTabIndex = 0;
    notifyListeners();
  }

  void loginAsDemoStudent() {
    _student = repository.getDefaultStudent();
    _activeAccount = _governanceAccounts.firstWhere(
      (a) => a.role == UserRole.student,
      orElse: () => _governanceAccounts.last,
    );
    _isLoggedIn = true;
    _selectedTabIndex = 0;
    notifyListeners();
  }

  void registerStudent({
    required String fullName,
    required String studentId,
    required String email,
    required String batch,
    required String session,
    required List<String> interestedClubIds,
  }) {
    final cleanName = fullName.trim();
    final cleanId = studentId.trim().toUpperCase();
    final clubsToJoin = interestedClubIds.isNotEmpty
        ? interestedClubIds.take(2).toList()
        : ['club_programming'];

    final newAccount = GovernanceAccount(
      id: 'acc_stu_${DateTime.now().millisecondsSinceEpoch}',
      name: cleanName,
      studentId: cleanId,
      email: email.trim(),
      batch: batch.trim(),
      session: session.trim(),
      role: UserRole.student,
    );
    _governanceAccounts.add(newAccount);
    _activeAccount = newAccount;

    _student = _student.copyWith(
      id: newAccount.id,
      name: cleanName,
      studentId: cleanId,
      email: email.trim(),
      batch: batch.trim(),
      session: session.trim(),
      avatarInitials: _deriveInitials(cleanName),
      interestedClubIds: interestedClubIds.isEmpty
          ? ['club_programming', 'club_ai']
          : interestedClubIds,
      joinedClubIds: clubsToJoin,
    );
    _isLoggedIn = true;
    _selectedTabIndex = 0;

    _notifications.insert(
      0,
      AppNotification(
        id: 'notif_welcome_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Welcome to CSE HUB, ${_student.firstName}!',
        body:
            'Your student profile (${_student.studentId}) is active. Explore clubs, workshops, and team competitions.',
        timeAgo: 'Just now',
        kind: NotificationKind.announcement,
        isRead: false,
        icon: Icons.waving_hand_rounded,
        accentColor: const Color(0xFF06B6D4),
      ),
    );
    notifyListeners();
  }

  void logout() {
    _firebaseSession = null;
    _apiClient.setBearerToken(null);
    _isLoggedIn = false;
    _selectedTabIndex = 0;
    notifyListeners();
  }

  /// Authenticates with real Firebase Authentication (`cse-hub-4509e`) and
  /// attaches the verified Firebase ID Token to the Express backend API client.
  Future<String?> signInWithFirebase({
    required String email,
    required String password,
  }) async {
    try {
      final session = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _firebaseSession = session;
      _apiClient.setBearerToken(session.idToken);

      // Sync role profile with Express + Supabase backend if server is reachable
      try {
        await _apiClient.syncFirebaseToken(session.idToken);
      } catch (_) {
        // Offline/local backend is optional — Firebase sign-in already succeeded
      }

      loginWithCredentials(email: session.email);
      return null;
    } on FirebaseAuthException catch (err) {
      return err.message;
    } catch (err) {
      return 'Sign-in failed: $err';
    }
  }

  /// Registers a real account in Firebase Authentication (`cse-hub-4509e`),
  /// attaches the Firebase ID Token, and creates the student's CSE HUB profile.
  Future<String?> registerWithFirebase({
    required String fullName,
    required String studentId,
    required String email,
    required String password,
    required String batch,
    required String sessionTerm,
    required List<String> interestedClubIds,
  }) async {
    try {
      final session = await _firebaseAuth.registerWithEmailAndPassword(
        email: email,
        password: password,
        displayName: fullName,
      );
      _firebaseSession = session;
      _apiClient.setBearerToken(session.idToken);

      try {
        await _apiClient.syncFirebaseToken(session.idToken);
      } catch (_) {
        // Backend sync is non-blocking when backend server isn't running yet
      }

      registerStudent(
        fullName: fullName,
        studentId: studentId,
        email: email,
        batch: batch,
        session: sessionTerm,
        interestedClubIds: interestedClubIds,
      );
      return null;
    } on FirebaseAuthException catch (err) {
      return err.message;
    } catch (err) {
      return 'Registration failed: $err';
    }
  }

  /// Sends a real Firebase password reset email via Identity Toolkit.
  Future<String?> sendFirebasePasswordReset(String email) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email);
      return null;
    } on FirebaseAuthException catch (err) {
      return err.message;
    } catch (err) {
      return 'Reset failed: $err';
    }
  }

  // ===========================================================================
  // LEVEL 1: SUPER ADMIN ACTIONS (PROTECTED TO APP CREATOR & DEPT. CHAIRMAN)
  // ===========================================================================

  String? publishDepartmentAnnouncement({
    required String title,
    required String summary,
    required String details,
    required String category,
    required bool isUrgent,
  }) {
    if (!isSuperAdmin) {
      return 'Only Central Super Admins can publish department-wide notices directly.';
    }
    final notice = DepartmentAnnouncement(
      id: 'ann_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      summary: summary.trim(),
      details: details.trim(),
      category: category,
      date: 'Just now',
      author: '${_activeAccount.name} (${_activeAccount.role.label})',
      accentColor: isUrgent ? const Color(0xFFEF4444) : const Color(0xFF2563EB),
      isUrgent: isUrgent,
    );
    _announcements.insert(0, notice);
    _notifications.insert(
      0,
      AppNotification(
        id: 'notif_dept_${DateTime.now().millisecondsSinceEpoch}',
        title: isUrgent ? 'URGENT: ${notice.title}' : notice.title,
        body: notice.summary,
        timeAgo: 'Just now',
        kind: NotificationKind.announcement,
        isRead: false,
        icon: Icons.campaign_rounded,
        accentColor: notice.accentColor,
      ),
    );
    _recordAudit(
      action: 'Published Department-Wide Announcement',
      clubId: 'department',
      clubName: 'Dept. of CSE',
      newValue: notice.title,
    );
    _syncBackend(
      () => _apiClient.publishDepartmentAnnouncement(
        title: notice.title,
        summary: notice.summary,
        details: notice.details,
        category: notice.category,
        isUrgent: notice.isUrgent,
      ),
    );
    notifyListeners();
    return null;
  }

  String? reviewCentralApproval({
    required String requestId,
    required ApprovalStatus decision,
    required String comment,
  }) {
    if (!isSuperAdmin) {
      return 'Unauthorized: Only Super Admins can decide central approvals.';
    }
    final idx = _approvalRequests.indexWhere((r) => r.id == requestId);
    if (idx == -1) return 'Approval request not found.';
    final current = _approvalRequests[idx];
    _approvalRequests[idx] = current.copyWith(
      status: decision,
      reviewerName: '${_activeAccount.name} (${_activeAccount.role.label})',
      reviewComment: comment.trim(),
    );

    _notifications.insert(
      0,
      AppNotification(
        id: 'notif_apr_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Proposal ${decision.label}: ${current.title}',
        body: comment.trim().isEmpty
            ? 'Reviewed by ${_activeAccount.name}.'
            : comment.trim(),
        timeAgo: 'Just now',
        kind: NotificationKind.club,
        isRead: false,
        icon: decision == ApprovalStatus.approved
            ? Icons.verified_rounded
            : Icons.feedback_rounded,
        accentColor: decision == ApprovalStatus.approved
            ? const Color(0xFF10B981)
            : const Color(0xFFF59E0B),
        targetClubId: current.clubId,
      ),
    );

    _recordAudit(
      action: 'Central Approval: ${current.title}',
      clubId: current.clubId,
      clubName: current.clubName,
      previousValue: current.status.label,
      newValue: decision.label,
      reason: comment.trim().isEmpty ? null : comment.trim(),
    );
    _syncBackend(
      () => _apiClient.reviewCentralApproval(
        requestId: requestId,
        decision: decision.name,
        comment: comment.trim(),
      ),
    );
    notifyListeners();
    return null;
  }

  String? handoverClubLeader({
    required String clubId,
    required bool isGS,
    required String newLeaderName,
    required String newLeaderStudentId,
    required String tenure,
    required String reason,
  }) {
    if (!isSuperAdmin) {
      return 'Unauthorized: Only Super Admins can appoint or hand over GS/AGS.';
    }
    final idx = _clubLeaderships.indexWhere((l) => l.clubId == clubId);
    if (idx == -1) return 'Club leadership record not found.';
    final current = _clubLeaderships[idx];
    final outgoingLabel = isGS
        ? '${current.gsName} (GS · ${current.tenure})'
        : '${current.agsName} (AGS · ${current.tenure})';
    final updatedAlumni = [outgoingLabel, ...current.formerLeaders];

    _clubLeaderships[idx] = isGS
        ? current.copyWith(
            tenure: tenure.trim().isEmpty ? current.tenure : tenure.trim(),
            gsName: newLeaderName.trim(),
            gsStudentId: newLeaderStudentId.trim().toUpperCase(),
            gsActive: true,
            formerLeaders: updatedAlumni,
          )
        : current.copyWith(
            tenure: tenure.trim().isEmpty ? current.tenure : tenure.trim(),
            agsName: newLeaderName.trim(),
            agsStudentId: newLeaderStudentId.trim().toUpperCase(),
            agsActive: true,
            formerLeaders: updatedAlumni,
          );

    // Sync corresponding governance login account so role switcher stays accurate
    final targetRole = isGS ? UserRole.clubGS : UserRole.clubAGS;
    final accIdx = _governanceAccounts.indexWhere(
      (a) => a.managedClubId == clubId && a.role == targetRole,
    );
    if (accIdx != -1) {
      _governanceAccounts[accIdx] = _governanceAccounts[accIdx].copyWith(
        name: newLeaderName.trim(),
        isActive: true,
      );
    }

    final clubName = getClubById(clubId)?.name ?? clubId;
    _recordAudit(
      action: isGS ? 'GS Committee Handover' : 'AGS Committee Handover',
      clubId: clubId,
      clubName: clubName,
      previousValue: isGS ? current.gsName : current.agsName,
      newValue: '${newLeaderName.trim()} (${newLeaderStudentId.trim()})',
      reason: reason.trim().isEmpty ? 'Annual committee handover' : reason.trim(),
    );
    _syncBackend(
      () => _apiClient.handoverClubLeader(
        clubId: clubId,
        roleType: isGS ? 'GS' : 'AGS',
        newLeaderName: newLeaderName.trim(),
        newLeaderStudentId: newLeaderStudentId.trim(),
        tenure: tenure.trim(),
        reason: reason.trim(),
      ),
    );
    notifyListeners();
    return null;
  }

  String? toggleClubAdminStatus({
    required String clubId,
    required bool isGS,
  }) {
    if (!isSuperAdmin) {
      return 'Unauthorized: Only Super Admins can suspend or reactivate club admins.';
    }
    final idx = _clubLeaderships.indexWhere((l) => l.clubId == clubId);
    if (idx == -1) return 'Club not found.';
    final current = _clubLeaderships[idx];
    final nextActive = isGS ? !current.gsActive : !current.agsActive;
    _clubLeaderships[idx] = isGS
        ? current.copyWith(gsActive: nextActive)
        : current.copyWith(agsActive: nextActive);

    final targetRole = isGS ? UserRole.clubGS : UserRole.clubAGS;
    final accIdx = _governanceAccounts.indexWhere(
      (a) => a.managedClubId == clubId && a.role == targetRole,
    );
    if (accIdx != -1) {
      _governanceAccounts[accIdx] = _governanceAccounts[accIdx].copyWith(
        isActive: nextActive,
      );
    }

    final clubName = getClubById(clubId)?.name ?? clubId;
    _recordAudit(
      action: nextActive
          ? 'Reactivated Club ${isGS ? 'GS' : 'AGS'}'
          : 'Suspended Club ${isGS ? 'GS' : 'AGS'}',
      clubId: clubId,
      clubName: clubName,
      previousValue: nextActive ? 'Suspended' : 'Active',
      newValue: nextActive ? 'Active' : 'Suspended',
    );
    notifyListeners();
    return null;
  }

  // ===========================================================================
  // LEVEL 2 & 3: CLUB GS / AGS / EXECUTIVE MANAGEMENT (CLUB-SCOPED SECURITY!)
  // ===========================================================================

  String? publishClubNotice({
    required String clubId,
    required String title,
    required String message,
    required bool isPinned,
  }) {
    if (!hasPermission(clubId, ClubPermission.noticeManagement)) {
      return 'Access Denied: You lack Notice Management permission for this club.';
    }
    final clubIdx = _clubs.indexWhere((c) => c.id == clubId);
    if (clubIdx == -1) return 'Club not found.';
    final club = _clubs[clubIdx];
    final notice = ClubAnnouncement(
      id: 'ca_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      message: message.trim(),
      date: 'Just now',
      postedBy: '${_activeAccount.name} · ${_activeAccount.role.label}',
      isPinned: isPinned,
    );
    _clubs[clubIdx] = club.copyWith(
      announcements: [notice, ...club.announcements],
    );
    _notifications.insert(
      0,
      AppNotification(
        id: 'notif_ca_${DateTime.now().millisecondsSinceEpoch}',
        title: '${club.shortName}: ${notice.title}',
        body: notice.message,
        timeAgo: 'Just now',
        kind: NotificationKind.club,
        isRead: false,
        icon: club.icon,
        accentColor: club.primaryColor,
        targetClubId: club.id,
      ),
    );
    _recordAudit(
      action: isPinned ? 'Published Pinned Club Notice' : 'Published Club Notice',
      clubId: club.id,
      clubName: club.name,
      newValue: notice.title,
    );
    _syncBackend(
      () => _apiClient.publishClubNotice(
        clubId: club.id,
        title: notice.title,
        message: notice.message,
        isPinned: notice.isPinned,
      ),
    );
    notifyListeners();
    return null;
  }

  String? deleteClubNotice({
    required String clubId,
    required String noticeId,
  }) {
    if (!hasPermission(clubId, ClubPermission.noticeManagement)) {
      return 'Access Denied: Cannot delete notices outside your assigned club.';
    }
    final clubIdx = _clubs.indexWhere((c) => c.id == clubId);
    if (clubIdx == -1) return 'Club not found.';
    final club = _clubs[clubIdx];
    final target = club.announcements.where((n) => n.id == noticeId).toList();
    if (target.isEmpty) return 'Notice not found.';
    _clubs[clubIdx] = club.copyWith(
      announcements:
          club.announcements.where((n) => n.id != noticeId).toList(),
    );
    _recordAudit(
      action: 'Deleted Club Notice',
      clubId: club.id,
      clubName: club.name,
      previousValue: target.first.title,
    );
    notifyListeners();
    return null;
  }

  String? submitCentralProposal({
    required String clubId,
    required String category,
    required String title,
    required String summary,
  }) {
    if (!canManageClub(clubId)) {
      return 'Access Denied: Only authorized club admins can submit proposals.';
    }
    final club = getClubById(clubId);
    if (club == null) return 'Club not found.';
    final req = CentralApprovalRequest(
      id: 'apr_${DateTime.now().millisecondsSinceEpoch}',
      clubId: clubId,
      clubName: club.name,
      category: category,
      title: title.trim(),
      summary: summary.trim(),
      submittedBy: '${_activeAccount.name} (${_activeAccount.role.label})',
      submittedAt: 'Just now',
      status: ApprovalStatus.pending,
    );
    _approvalRequests.insert(0, req);
    _recordAudit(
      action: 'Submitted Central Approval Request',
      clubId: club.id,
      clubName: club.name,
      newValue: '${req.category}: ${req.title}',
    );
    _syncBackend(
      () => _apiClient.submitCentralProposal(
        clubId: club.id,
        category: req.category,
        title: req.title,
        summary: req.summary,
      ),
    );
    notifyListeners();
    return null;
  }

  String? addMemberDirectly({
    required String clubId,
    required String studentName,
    required String studentId,
    required String batch,
    required String roleTitle,
  }) {
    if (!hasPermission(clubId, ClubPermission.memberCoordination)) {
      return 'Access Denied: Missing Member Coordination permission.';
    }
    final clubIdx = _clubs.indexWhere((c) => c.id == clubId);
    if (clubIdx == -1) return 'Club not found.';
    final club = _clubs[clubIdx];

    final record = ClubMembershipRecord(
      id: 'mem_${DateTime.now().millisecondsSinceEpoch}',
      clubId: clubId,
      studentName: studentName.trim(),
      studentId: studentId.trim().toUpperCase(),
      batch: batch.trim(),
      roleTitle: roleTitle.trim().isEmpty ? 'Active Member' : roleTitle.trim(),
      status: MembershipStatus.approved,
      joinedDate: 'Just now',
    );
    _membershipRecords.insert(0, record);
    _clubs[clubIdx] = club.copyWith(
      memberCount: club.memberCount + 1,
      members: [
        ...club.members,
        ClubMember(
          id: record.id,
          name: record.studentName,
          role: record.roleTitle,
          batch: record.batch,
          specialty: record.studentId,
        ),
      ],
    );
    _recordAudit(
      action: 'Added Member to Club',
      clubId: club.id,
      clubName: club.name,
      newValue: '${record.studentName} (${record.studentId})',
    );
    notifyListeners();
    return null;
  }

  String? updateMembershipStatus({
    required String recordId,
    required MembershipStatus status,
  }) {
    final idx = _membershipRecords.indexWhere((m) => m.id == recordId);
    if (idx == -1) return 'Membership record not found.';
    final record = _membershipRecords[idx];
    if (!hasPermission(record.clubId, ClubPermission.memberCoordination)) {
      return 'Access Denied: Missing Member Coordination permission for this club.';
    }
    final previous = record.status;
    _membershipRecords[idx] = record.copyWith(
      status: status,
      roleTitle: status == MembershipStatus.approved && record.roleTitle == 'Applicant'
          ? 'Active Member'
          : record.roleTitle,
    );

    if (status == MembershipStatus.approved &&
        previous != MembershipStatus.approved) {
      final clubIdx = _clubs.indexWhere((c) => c.id == record.clubId);
      if (clubIdx != -1) {
        final club = _clubs[clubIdx];
        _clubs[clubIdx] = club.copyWith(
          memberCount: club.memberCount + 1,
          members: [
            ...club.members,
            ClubMember(
              id: record.id,
              name: record.studentName,
              role: 'Active Member',
              batch: record.batch,
              specialty: record.studentId,
            ),
          ],
        );
      }
      if (record.studentId == _student.studentId &&
          !_student.joinedClubIds.contains(record.clubId)) {
        _student = _student.copyWith(
          joinedClubIds: [..._student.joinedClubIds, record.clubId],
        );
      }
    }

    final clubName = getClubById(record.clubId)?.name ?? record.clubId;
    _recordAudit(
      action: 'Updated Member Status (${record.studentName})',
      clubId: record.clubId,
      clubName: clubName,
      previousValue: previous.label,
      newValue: status.label,
    );
    notifyListeners();
    return null;
  }

  String? configureExecutivePermissions({
    required String recordId,
    required bool isExecutive,
    required Set<ClubPermission> permissions,
  }) {
    final idx = _membershipRecords.indexWhere((m) => m.id == recordId);
    if (idx == -1) return 'Member not found.';
    final record = _membershipRecords[idx];
    // Only Super Admin, GS, or AGS of this club can assign Executive permissions
    final allowed = isSuperAdmin ||
        (_activeAccount.role.isClubAdmin &&
            _activeAccount.managedClubId == record.clubId);
    if (!allowed) {
      return 'Only Club GS, AGS, or Super Admin can assign Executive permissions.';
    }
    _membershipRecords[idx] = record.copyWith(
      isExecutive: isExecutive,
      roleTitle: isExecutive ? 'Executive Member' : 'Active Member',
      executivePermissions: isExecutive ? permissions : {},
    );
    final clubName = getClubById(record.clubId)?.name ?? record.clubId;
    _recordAudit(
      action: isExecutive
          ? 'Configured Executive Permissions (${record.studentName})'
          : 'Revoked Executive Role (${record.studentName})',
      clubId: record.clubId,
      clubName: clubName,
      newValue: isExecutive
          ? permissions.map((p) => p.label).join(', ')
          : 'Active Member',
    );
    notifyListeners();
    return null;
  }

  String? createClubClass({
    required String clubId,
    required String title,
    required String instructor,
    required String schedule,
    required String venue,
    required String materialNote,
  }) {
    if (!hasPermission(clubId, ClubPermission.classWorkshopManagement)) {
      return 'Access Denied: Missing Classes & Workshops permission.';
    }
    final club = getClubById(clubId);
    if (club == null) return 'Club not found.';
    final session = ClubClassSession(
      id: 'cls_${DateTime.now().millisecondsSinceEpoch}',
      clubId: clubId,
      title: title.trim(),
      instructor: instructor.trim(),
      schedule: schedule.trim(),
      venue: venue.trim(),
      materialNote: materialNote.trim(),
      registeredStudents: ['Arafat Rahman', 'Farhan Kabir', 'Shreya Das'],
      attendedStudents: const {},
    );
    _clubClasses.insert(0, session);
    _recordAudit(
      action: 'Scheduled Class / Workshop',
      clubId: club.id,
      clubName: club.name,
      newValue: '${session.title} (${session.schedule})',
    );
    notifyListeners();
    return null;
  }

  String? toggleClassAttendance({
    required String classId,
    required String studentName,
  }) {
    final idx = _clubClasses.indexWhere((c) => c.id == classId);
    if (idx == -1) return 'Class not found.';
    final session = _clubClasses[idx];
    if (!hasPermission(session.clubId, ClubPermission.classWorkshopManagement)) {
      return 'Access Denied: Missing Classes & Workshops permission.';
    }
    final updated = Set<String>.from(session.attendedStudents);
    if (updated.contains(studentName)) {
      updated.remove(studentName);
    } else {
      updated.add(studentName);
    }
    _clubClasses[idx] = session.copyWith(attendedStudents: updated);
    notifyListeners();
    return null;
  }

  String? createClubEventOrContest({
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
    List<String> highlights = const [],
  }) {
    final requiredPerm = category == 'Competition' || category == 'Olympiad'
        ? ClubPermission.contestManagement
        : (isWorkshop
            ? ClubPermission.classWorkshopManagement
            : ClubPermission.eventManagement);
    if (!hasPermission(clubId, requiredPerm)) {
      return 'Access Denied: Missing ${requiredPerm.label} permission for this club.';
    }
    final club = getClubById(clubId);
    if (club == null) return 'Club not found.';

    final event = EventModel(
      id: 'evt_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      clubId: club.id,
      organizedBy: club.name,
      description: description.trim(),
      date: date.trim(),
      time: time.trim(),
      venue: venue.trim(),
      registrationDeadline: deadline.trim(),
      participantLimit: limit,
      registeredCount: 0,
      category: category,
      posterIcon: club.icon,
      gradientStart: club.primaryColor,
      gradientEnd: club.secondaryColor,
      isFeatured: true,
      isWorkshop: isWorkshop,
      highlights: highlights,
    );
    _events.insert(0, event);
    _notifications.insert(
      0,
      AppNotification(
        id: 'notif_new_evt_${DateTime.now().millisecondsSinceEpoch}',
        title: 'New ${event.category}: ${event.title}',
        body: '${club.name} scheduled this for ${event.date} at ${event.venue}.',
        timeAgo: 'Just now',
        kind: NotificationKind.event,
        isRead: false,
        icon: club.icon,
        accentColor: club.primaryColor,
        targetEventId: event.id,
      ),
    );
    _recordAudit(
      action: 'Created ${event.category}',
      clubId: club.id,
      clubName: club.name,
      newValue: event.title,
    );
    _syncBackend(
      () => _apiClient.createClubEvent(
        clubId: club.id,
        title: event.title,
        category: event.category,
        description: event.description,
        date: event.date,
        time: event.time,
        venue: event.venue,
        deadline: event.registrationDeadline,
        limit: event.participantLimit,
        isWorkshop: event.isWorkshop,
        highlights: event.highlights,
      ),
    );
    notifyListeners();
    return null;
  }

  // ===========================================================================
  // UNIVERSAL DYNAMIC TEAM & SQUAD FORMATION ENGINE
  // ===========================================================================

  String? createTeamCompetition({
    required String clubId,
    required String title,
    required TeamActivityPreset preset,
    required String description,
    required int minTeamSize,
    required int maxTeamSize,
    required String formationDeadline,
    required String registrationDeadline,
    required String eligibility,
    required List<String> suggestedRoles,
  }) {
    if (!hasPermission(clubId, ClubPermission.teamManagement)) {
      return 'Access Denied: Missing Team Formation permission for this club.';
    }
    if (minTeamSize < 1 || maxTeamSize < minTeamSize) {
      return 'Invalid team size range.';
    }
    final club = getClubById(clubId);
    if (club == null) return 'Club not found.';

    final comp = TeamCompetition(
      id: 'comp_${DateTime.now().millisecondsSinceEpoch}',
      clubId: club.id,
      clubName: club.name,
      title: title.trim(),
      preset: preset,
      description: description.trim(),
      minTeamSize: minTeamSize,
      maxTeamSize: maxTeamSize,
      teamFormationDeadline: formationDeadline.trim(),
      registrationDeadline: registrationDeadline.trim(),
      eligibility: eligibility.trim(),
      suggestedRoles: suggestedRoles.isEmpty
          ? ['Team Lead', 'Developer', 'Analyst']
          : suggestedRoles,
    );
    _teamCompetitions.insert(0, comp);
    _recordAudit(
      action: 'Created Dynamic Team Competition',
      clubId: club.id,
      clubName: club.name,
      newValue: '${comp.title} (${comp.sizeRangeLabel})',
    );
    notifyListeners();
    return null;
  }

  /// Checks whether a student already belongs to an active team in [competitionId].
  bool isStudentInCompetitionTeam(String competitionId, String studentId) {
    return _dynamicTeams.any(
      (t) =>
          t.competitionId == competitionId &&
          t.approvalStatus != TeamApprovalStatus.cancelled &&
          t.containsStudent(studentId),
    );
  }

  /// Student creates a new team and becomes Team Leader.
  String? createDynamicTeam({
    required String competitionId,
    required String teamName,
    required String leaderRoleTag,
    required bool openForRequests,
    required List<String> lookingForRoles,
  }) {
    final comp = getCompetitionById(competitionId);
    if (comp == null) return 'Competition not found.';
    if (comp.isLocked) return 'Team formation is locked for this competition.';
    if (isStudentInCompetitionTeam(competitionId, _student.studentId)) {
      return 'You are already part of a team in "${comp.title}". Students cannot join multiple teams in the same event.';
    }

    final codePrefix = switch (comp.preset) {
      TeamActivityPreset.hackathon => 'HACK',
      TeamActivityPreset.icpcContest => 'ICPC',
      TeamActivityPreset.ctfSquad => 'CTF',
      TeamActivityPreset.roboticsSquad => 'ROBO',
      TeamActivityPreset.sportsSquad => 'SPRT',
      TeamActivityPreset.studyCircle => 'STDY',
    };
    final uniqueNum = 100 + _dynamicTeams.length + 1;
    final teamId = 'TM-$codePrefix-$uniqueNum';

    final team = DynamicTeam(
      teamId: teamId,
      competitionId: comp.id,
      clubId: comp.clubId,
      teamName: teamName.trim(),
      leaderStudentId: _student.studentId,
      createdAt: 'Just now',
      isOpenForRequests: openForRequests,
      lookingForRoles: lookingForRoles,
      approvalStatus: TeamApprovalStatus.forming,
      members: [
        TeamMemberEntry(
          studentId: _student.studentId,
          name: _student.name,
          batch: _student.batch,
          roleTag:
              leaderRoleTag.trim().isEmpty ? 'Team Leader' : leaderRoleTag.trim(),
        ),
      ],
    );
    _dynamicTeams.insert(0, team);
    _recentActivities.insert(
      0,
      RecentActivityModel(
        id: 'act_tm_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Created Team "${team.teamName}" ($teamId)',
        subtitle: '${comp.title} · ${comp.sizeRangeLabel}',
        timestamp: 'Just now',
        icon: Icons.groups_3_rounded,
        color: const Color(0xFF7C3AED),
        targetClubId: comp.clubId,
      ),
    );
    _syncBackend(
      () => _apiClient.createDynamicTeam(
        competitionId: comp.id,
        teamName: team.teamName,
        leaderRoleTag: leaderRoleTag,
        isOpenForRequests: openForRequests,
        lookingForRoles: lookingForRoles,
      ),
    );
    notifyListeners();
    return null;
  }

  /// Team Leader invites a student from the CSE directory.
  String? inviteStudentToTeam({
    required String teamId,
    required TeamMemberEntry invitee,
    required String roleTag,
  }) {
    final team = _dynamicTeams.firstWhere(
      (t) => t.teamId == teamId,
      orElse: () => throw StateError('Team not found'),
    );
    final comp = getCompetitionById(team.competitionId);
    if (comp == null) return 'Competition not found.';
    if (team.isLocked || comp.isLocked) {
      return 'This team is locked and cannot invite new members.';
    }
    if (team.leaderStudentId != _student.studentId &&
        !hasPermission(team.clubId, ClubPermission.teamManagement)) {
      return 'Only the Team Leader or authorized Club Admin can send invitations.';
    }
    if (team.members.length >= comp.maxTeamSize) {
      return 'Team already reached the maximum size (${comp.maxTeamSize}).';
    }
    if (isStudentInCompetitionTeam(team.competitionId, invitee.studentId)) {
      return '${invitee.name} is already on another team in this competition.';
    }
    final alreadyInvited = _teamInvitations.any(
      (i) =>
          i.teamId == teamId &&
          i.invitedStudentId == invitee.studentId &&
          i.status == InvitationStatus.pending,
    );
    if (alreadyInvited) {
      return 'An invitation is already pending for ${invitee.name}.';
    }

    _teamInvitations.insert(
      0,
      TeamInvitation(
        id: 'inv_${DateTime.now().millisecondsSinceEpoch}',
        competitionId: team.competitionId,
        teamId: team.teamId,
        teamName: team.teamName,
        invitedStudentId: invitee.studentId,
        invitedStudentName: invitee.name,
        invitedByName: _student.name,
        roleTag: roleTag.trim().isEmpty ? invitee.roleTag : roleTag.trim(),
        status: InvitationStatus.pending,
        isJoinRequest: false,
      ),
    );
    notifyListeners();
    return null;
  }

  /// Solo student requests to join an open team ("Find Teammates").
  String? requestToJoinOpenTeam({
    required String teamId,
    required String roleTag,
  }) {
    final idx = _dynamicTeams.indexWhere((t) => t.teamId == teamId);
    if (idx == -1) return 'Team not found.';
    final team = _dynamicTeams[idx];
    final comp = getCompetitionById(team.competitionId);
    if (comp == null) return 'Competition not found.';
    if (team.isLocked || !team.isOpenForRequests) {
      return 'This team is not accepting join requests.';
    }
    if (isStudentInCompetitionTeam(team.competitionId, _student.studentId)) {
      return 'You are already on a team in this competition.';
    }
    if (team.members.length >= comp.maxTeamSize) {
      return 'Team is already full.';
    }
    _teamInvitations.insert(
      0,
      TeamInvitation(
        id: 'req_${DateTime.now().millisecondsSinceEpoch}',
        competitionId: team.competitionId,
        teamId: team.teamId,
        teamName: team.teamName,
        invitedStudentId: _student.studentId,
        invitedStudentName: _student.name,
        invitedByName: _student.name,
        roleTag: roleTag.trim().isEmpty ? 'Contributor' : roleTag.trim(),
        status: InvitationStatus.pending,
        isJoinRequest: true,
      ),
    );
    notifyListeners();
    return null;
  }

  /// Accept or Reject a team invitation (or Leader accepts a join request).
  String? respondToInvitation({
    required String invitationId,
    required bool accept,
  }) {
    final invIdx = _teamInvitations.indexWhere((i) => i.id == invitationId);
    if (invIdx == -1) return 'Invitation not found.';
    final inv = _teamInvitations[invIdx];
    final teamIdx = _dynamicTeams.indexWhere((t) => t.teamId == inv.teamId);
    if (teamIdx == -1) return 'Team no longer exists.';
    final team = _dynamicTeams[teamIdx];
    final comp = getCompetitionById(team.competitionId);
    if (comp == null) return 'Competition not found.';

    if (!accept) {
      _teamInvitations[invIdx] = inv.copyWith(status: InvitationStatus.rejected);
      notifyListeners();
      return null;
    }

    if (team.isLocked || comp.isLocked) {
      return 'This team is locked and cannot add members.';
    }
    if (team.members.length >= comp.maxTeamSize) {
      return 'Team has already reached max size (${comp.maxTeamSize}).';
    }
    if (isStudentInCompetitionTeam(inv.competitionId, inv.invitedStudentId)) {
      return '${inv.invitedStudentName} is already in another team for this competition.';
    }

    final dirMatch = _studentDirectory.where(
      (s) => s.studentId == inv.invitedStudentId,
    );
    final batch =
        dirMatch.isNotEmpty ? dirMatch.first.batch : _student.batch;

    _dynamicTeams[teamIdx] = team.copyWith(
      members: [
        ...team.members,
        TeamMemberEntry(
          studentId: inv.invitedStudentId,
          name: inv.invitedStudentName,
          batch: batch,
          roleTag: inv.roleTag,
        ),
      ],
    );
    _teamInvitations[invIdx] = inv.copyWith(status: InvitationStatus.accepted);
    notifyListeners();
    return null;
  }

  /// Team Leader submits team for Club GS/AGS Approval once min size is met.
  String? submitTeamForApproval(String teamId) {
    final idx = _dynamicTeams.indexWhere((t) => t.teamId == teamId);
    if (idx == -1) return 'Team not found.';
    final team = _dynamicTeams[idx];
    final comp = getCompetitionById(team.competitionId);
    if (comp == null) return 'Competition not found.';
    if (team.leaderStudentId != _student.studentId &&
        !hasPermission(team.clubId, ClubPermission.teamManagement)) {
      return 'Only the Team Leader can submit this team for approval.';
    }
    if (team.members.length < comp.minTeamSize) {
      return 'Need at least ${comp.minTeamSize} members before submitting (currently ${team.members.length}).';
    }
    _dynamicTeams[idx] = team.copyWith(
      approvalStatus: TeamApprovalStatus.pendingApproval,
    );
    notifyListeners();
    return null;
  }

  /// Transfer Team Leadership to another existing team member.
  String? transferTeamLeadership({
    required String teamId,
    required String newLeaderStudentId,
  }) {
    final idx = _dynamicTeams.indexWhere((t) => t.teamId == teamId);
    if (idx == -1) return 'Team not found.';
    final team = _dynamicTeams[idx];
    if (team.isLocked) return 'Locked teams cannot transfer leadership.';
    if (team.leaderStudentId != _student.studentId &&
        !hasPermission(team.clubId, ClubPermission.teamManagement)) {
      return 'Only the current Team Leader or authorized Club Admin can transfer leadership.';
    }
    if (!team.containsStudent(newLeaderStudentId)) {
      return 'Selected student is not a member of this team.';
    }
    _dynamicTeams[idx] = team.copyWith(leaderStudentId: newLeaderStudentId);
    notifyListeners();
    return null;
  }

  /// Remove a member from a team (Leader or Club Admin).
  String? removeMemberFromTeam({
    required String teamId,
    required String memberStudentId,
  }) {
    final idx = _dynamicTeams.indexWhere((t) => t.teamId == teamId);
    if (idx == -1) return 'Team not found.';
    final team = _dynamicTeams[idx];
    if (team.isLocked) return 'Locked teams cannot remove members.';
    if (memberStudentId == team.leaderStudentId) {
      return 'Transfer leadership first before removing the Team Leader.';
    }
    if (team.leaderStudentId != _student.studentId &&
        !hasPermission(team.clubId, ClubPermission.teamManagement)) {
      return 'Unauthorized to remove members from this team.';
    }
    _dynamicTeams[idx] = team.copyWith(
      members:
          team.members.where((m) => m.studentId != memberStudentId).toList(),
    );
    notifyListeners();
    return null;
  }

  /// Cancel a team with a required reason.
  String? cancelTeam({
    required String teamId,
    required String reason,
  }) {
    final idx = _dynamicTeams.indexWhere((t) => t.teamId == teamId);
    if (idx == -1) return 'Team not found.';
    final team = _dynamicTeams[idx];
    if (reason.trim().length < 5) {
      return 'Please provide a clear cancellation reason.';
    }
    if (team.leaderStudentId != _student.studentId &&
        !hasPermission(team.clubId, ClubPermission.teamManagement)) {
      return 'Only the Team Leader or Club Admin can cancel this team.';
    }
    _dynamicTeams[idx] = team.copyWith(
      approvalStatus: TeamApprovalStatus.cancelled,
      isLocked: true,
      cancelReason: reason.trim(),
    );
    notifyListeners();
    return null;
  }

  /// Club GS/AGS/Executive (or Super Admin) approves, requests changes, or rejects a team.
  String? reviewTeamByAdmin({
    required String teamId,
    required TeamApprovalStatus decision,
    required bool lockTeam,
    String comment = '',
  }) {
    final idx = _dynamicTeams.indexWhere((t) => t.teamId == teamId);
    if (idx == -1) return 'Team not found.';
    final team = _dynamicTeams[idx];
    if (!hasPermission(team.clubId, ClubPermission.teamManagement)) {
      return 'Access Denied: Missing Team Formation management permission for this club.';
    }
    _dynamicTeams[idx] = team.copyWith(
      approvalStatus: decision,
      isLocked: lockTeam || decision == TeamApprovalStatus.approved,
      adminComment: comment.trim().isEmpty ? null : comment.trim(),
    );
    final clubName = getClubById(team.clubId)?.name ?? team.clubId;
    _recordAudit(
      action: 'Reviewed Team ${team.teamName} (${team.teamId})',
      clubId: team.clubId,
      clubName: clubName,
      previousValue: team.approvalStatus.label,
      newValue: decision.label,
      reason: comment.trim().isEmpty ? null : comment.trim(),
    );
    notifyListeners();
    return null;
  }

  // ===========================================================================
  // STUDENT CLUB, EVENT, COMMUNITY & RESOURCE INTERACTIONS
  // ===========================================================================

  /// Student applies to join a club (or leaves if already joined).
  /// Super Admins & Club Admins join directly; general students submit a pending application
  /// that the club's GS/AGS can approve in the Club Admin Dashboard!
  String toggleClubMembershipOrApply(String clubId) {
    final club = getClubById(clubId);
    if (club == null) return 'Club not found.';

    final updatedJoined = List<String>.from(_student.joinedClubIds);
    if (updatedJoined.contains(clubId)) {
      updatedJoined.remove(clubId);
      _student = _student.copyWith(joinedClubIds: updatedJoined);
      notifyListeners();
      return 'Left ${club.name}.';
    }

    if (hasPendingClubApplication(clubId)) {
      return 'Your membership application for ${club.name} is already pending GS/AGS approval.';
    }

    if (currentRole == UserRole.student) {
      _membershipRecords.insert(
        0,
        ClubMembershipRecord(
          id: 'mem_app_${DateTime.now().millisecondsSinceEpoch}',
          clubId: clubId,
          studentName: _student.name,
          studentId: _student.studentId,
          batch: _student.batch,
          roleTitle: 'Applicant',
          status: MembershipStatus.pending,
          joinedDate: 'Just now',
          note: 'Applied via CSE HUB Student Portal.',
        ),
      );
      _notifications.insert(
        0,
        AppNotification(
          id: 'notif_app_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Application Sent: ${club.name}',
          body:
              'Your membership request is pending review by ${club.shortName} GS/AGS.',
          timeAgo: 'Just now',
          kind: NotificationKind.club,
          isRead: false,
          icon: club.icon,
          accentColor: club.primaryColor,
          targetClubId: club.id,
        ),
      );
      notifyListeners();
      return 'Application sent to ${club.name} GS/AGS for approval!';
    }

    // Admins join directly
    updatedJoined.add(clubId);
    _student = _student.copyWith(joinedClubIds: updatedJoined);
    notifyListeners();
    return 'Joined ${club.name}!';
  }

  // Kept for backwards compatibility with existing callers
  bool toggleClubMembership(String clubId) {
    final wasJoined = isClubJoined(clubId);
    toggleClubMembershipOrApply(clubId);
    return !wasJoined && isClubJoined(clubId);
  }

  // Event registration actions
  bool registerForEvent(String eventId, {String? teamOrNote}) {
    final index = _events.indexWhere((e) => e.id == eventId);
    if (index == -1) return false;
    final event = _events[index];
    if (event.isPast || event.isFull || isEventRegistered(eventId)) {
      return false;
    }

    _events[index] = event.copyWith(registeredCount: event.registeredCount + 1);
    final updatedReg = List<String>.from(_student.registeredEventIds)
      ..add(eventId);
    _student = _student.copyWith(registeredEventIds: updatedReg);

    _recentActivities.insert(
      0,
      RecentActivityModel(
        id: 'act_evt_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Registered for ${event.title}',
        subtitle: '${event.organizedBy} · ${event.date}',
        timestamp: 'Just now',
        icon: Icons.event_available_rounded,
        color: event.gradientStart,
        targetEventId: event.id,
      ),
    );

    final noteSuffix = (teamOrNote != null && teamOrNote.trim().isNotEmpty)
        ? ' Note saved: "${teamOrNote.trim()}".'
        : '';
    _notifications.insert(
      0,
      AppNotification(
        id: 'notif_evt_${DateTime.now().millisecondsSinceEpoch}',
        title: 'Seat Reserved: ${event.title}',
        body:
            'You are registered for ${event.date} at ${event.venue}.$noteSuffix',
        timeAgo: 'Just now',
        kind: NotificationKind.event,
        isRead: false,
        icon: Icons.confirmation_number_rounded,
        accentColor: event.gradientStart,
        targetEventId: event.id,
      ),
    );

    _syncBackend(
      () => _apiClient.registerForEvent(event.id, teamOrNote: teamOrNote),
    );
    notifyListeners();
    return true;
  }

  void cancelEventRegistration(String eventId) {
    final index = _events.indexWhere((e) => e.id == eventId);
    if (index == -1 || !isEventRegistered(eventId)) return;

    final event = _events[index];
    _events[index] = event.copyWith(
      registeredCount:
          (event.registeredCount - 1).clamp(0, event.participantLimit),
    );
    final updatedReg = List<String>.from(_student.registeredEventIds)
      ..remove(eventId);
    _student = _student.copyWith(registeredEventIds: updatedReg);
    notifyListeners();
  }

  // Community actions
  void togglePostLike(String postId) {
    final index = _communityPosts.indexWhere((p) => p.id == postId);
    if (index == -1) return;
    final post = _communityPosts[index];
    final nextLiked = !post.isLiked;
    _communityPosts[index] = post.copyWith(
      isLiked: nextLiked,
      likes: nextLiked ? post.likes + 1 : (post.likes - 1).clamp(0, 99999),
    );
    notifyListeners();
  }

  void addComment(String postId, String content) {
    final trimmed = content.trim();
    if (trimmed.isEmpty) return;
    final index = _communityPosts.indexWhere((p) => p.id == postId);
    if (index == -1) return;

    final post = _communityPosts[index];
    final updatedComments = List<PostComment>.from(post.comments)
      ..add(
        PostComment(
          id: 'cm_${DateTime.now().millisecondsSinceEpoch}',
          authorName: _student.name,
          authorBatch: _student.batch,
          content: trimmed,
          timeAgo: 'Just now',
        ),
      );

    _communityPosts[index] = post.copyWith(comments: updatedComments);
    notifyListeners();
  }

  void createCommunityPost({
    required CommunityPostType type,
    required String title,
    required String content,
    required List<String> tags,
    List<String> lookingForRoles = const [],
  }) {
    final post = CommunityPost(
      id: 'post_${DateTime.now().millisecondsSinceEpoch}',
      authorName: _student.name,
      authorBatch: _student.batch,
      authorRole: _activeAccount.role.label,
      type: type,
      title: title.trim(),
      content: content.trim(),
      tags: tags.isEmpty ? ['CSE HUB'] : tags,
      timeAgo: 'Just now',
      likes: 1,
      isLiked: true,
      comments: const [],
      lookingForRoles: lookingForRoles,
    );
    _communityPosts.insert(0, post);
    notifyListeners();
  }

  // Resource Library actions
  void toggleResourceBookmark(String resourceId) {
    if (_bookmarkedResourceIds.contains(resourceId)) {
      _bookmarkedResourceIds.remove(resourceId);
    } else {
      _bookmarkedResourceIds.add(resourceId);
    }
    notifyListeners();
  }

  // Notification actions
  void markNotificationRead(String id) {
    final index = _notifications.indexWhere((n) => n.id == id);
    if (index == -1 || _notifications[index].isRead) return;
    _notifications[index] = _notifications[index].copyWith(isRead: true);
    notifyListeners();
  }

  void markAllNotificationsRead() {
    _notifications =
        _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
  }

  // Profile actions
  void updateStudentProfile({
    required String name,
    required String bio,
    required String batch,
    required String session,
    required List<String> interestedClubIds,
  }) {
    final cleanName = name.trim();
    _student = _student.copyWith(
      name: cleanName.isNotEmpty ? cleanName : _student.name,
      avatarInitials:
          _deriveInitials(cleanName.isNotEmpty ? cleanName : _student.name),
      bio: bio.trim(),
      batch: batch.trim(),
      session: session.trim(),
      interestedClubIds: interestedClubIds,
    );
    notifyListeners();
  }

  // Settings actions
  void setDarkMode(bool value) {
    if (_isDarkMode == value) return;
    _isDarkMode = value;
    notifyListeners();
  }

  void setPushNotifications(bool value) {
    _pushNotificationsEnabled = value;
    notifyListeners();
  }

  void setEventReminders(bool value) {
    _eventRemindersEnabled = value;
    notifyListeners();
  }

  void setClubUpdates(bool value) {
    _clubUpdatesEnabled = value;
    notifyListeners();
  }

  void setCommunityAlerts(bool value) {
    _communityAlertsEnabled = value;
    notifyListeners();
  }

  void _recordAudit({
    required String action,
    required String clubId,
    required String clubName,
    String? previousValue,
    String? newValue,
    String? reason,
  }) {
    _auditLogs.insert(
      0,
      AuditLogEntry(
        id: 'log_${DateTime.now().millisecondsSinceEpoch}',
        actorName: _activeAccount.name,
        actorRole: _activeAccount.role.label,
        action: action,
        clubId: clubId,
        clubName: clubName,
        timestamp: 'Just now',
        previousValue: previousValue,
        newValue: newValue,
        reason: reason,
      ),
    );
  }

  String _deriveInitials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : 'CS';
  }
}
