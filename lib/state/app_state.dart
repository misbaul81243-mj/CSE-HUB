import 'package:material_ui/material_ui.dart';

import '../data/repositories/cse_hub_repository.dart';
import '../data/repositories/local_cse_hub_repository.dart';
import '../models/achievement_model.dart';
import '../models/announcement_model.dart';
import '../models/club_model.dart';
import '../models/community_post_model.dart';
import '../models/event_model.dart';
import '../models/notification_model.dart';
import '../models/resource_model.dart';
import '../models/student_model.dart';

/// Central reactive state controller for CSE HUB.
///
/// Consumes [CseHubRepository] so local dummy data can be swapped for
/// Firebase Auth, Firestore, Storage, and Cloud Messaging seamlessly.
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

  bool _isLoggedIn = false;
  bool _isDarkMode = true;
  int _selectedTabIndex = 0;

  // Settings preferences
  bool _pushNotificationsEnabled = true;
  bool _eventRemindersEnabled = true;
  bool _clubUpdatesEnabled = true;
  bool _communityAlertsEnabled = true;

  // Getters
  StudentModel get student => _student;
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
  Set<String> get bookmarkedResourceIds => Set.unmodifiable(_bookmarkedResourceIds);

  bool get isLoggedIn => _isLoggedIn;
  bool get isDarkMode => _isDarkMode;
  ThemeMode get themeMode => _isDarkMode ? ThemeMode.dark : ThemeMode.light;
  int get selectedTabIndex => _selectedTabIndex;

  bool get pushNotificationsEnabled => _pushNotificationsEnabled;
  bool get eventRemindersEnabled => _eventRemindersEnabled;
  bool get clubUpdatesEnabled => _clubUpdatesEnabled;
  bool get communityAlertsEnabled => _communityAlertsEnabled;

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  int get totalAchievementPoints =>
      _achievements.fold<int>(0, (sum, item) => sum + item.points);

  List<EventModel> get upcomingEvents =>
      _events.where((e) => !e.isPast).toList();

  List<EventModel> get pastEvents => _events.where((e) => e.isPast).toList();

  List<EventModel> get featuredWorkshops =>
      _events.where((e) => !e.isPast && e.isWorkshop).toList();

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

  // Auth actions
  void loginWithCredentials({required String email}) {
    final normalizedEmail = email.trim();
    if (normalizedEmail.isNotEmpty &&
        normalizedEmail.toLowerCase() != _student.email.toLowerCase()) {
      final rawName = normalizedEmail.split('@').first.replaceAll('.', ' ');
      final displayName = rawName
          .split(' ')
          .where((part) => part.isNotEmpty)
          .map((part) => '${part[0].toUpperCase()}${part.substring(1)}')
          .join(' ');
      _student = _student.copyWith(
        name: displayName.isNotEmpty ? displayName : _student.name,
        email: normalizedEmail,
        avatarInitials: _deriveInitials(
          displayName.isNotEmpty ? displayName : _student.name,
        ),
      );
    }
    _isLoggedIn = true;
    _selectedTabIndex = 0;
    notifyListeners();
  }

  void loginAsDemoStudent() {
    _student = repository.getDefaultStudent();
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
    final clubsToJoin = interestedClubIds.isNotEmpty
        ? interestedClubIds.take(2).toList()
        : ['club_programming'];

    _student = _student.copyWith(
      name: cleanName,
      studentId: studentId.trim().toUpperCase(),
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
            'Your student profile (${_student.studentId}) is active. Explore clubs, workshops, and community discussions.',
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
    _isLoggedIn = false;
    _selectedTabIndex = 0;
    notifyListeners();
  }

  // Club actions
  bool toggleClubMembership(String clubId) {
    final club = getClubById(clubId);
    if (club == null) return false;

    final updatedJoined = List<String>.from(_student.joinedClubIds);
    final bool joinedNow;
    if (updatedJoined.contains(clubId)) {
      updatedJoined.remove(clubId);
      joinedNow = false;
    } else {
      updatedJoined.add(clubId);
      joinedNow = true;
      _recentActivities.insert(
        0,
        RecentActivityModel(
          id: 'act_club_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Joined ${club.name}',
          subtitle: '${club.meetingSchedule} · ${club.roomLocation}',
          timestamp: 'Just now',
          icon: club.icon,
          color: club.primaryColor,
          targetClubId: club.id,
        ),
      );
      _notifications.insert(
        0,
        AppNotification(
          id: 'notif_club_${DateTime.now().millisecondsSinceEpoch}',
          title: 'Membership Confirmed: ${club.name}',
          body:
              'You are now a member of ${club.name}. Next session: ${club.meetingSchedule}.',
          timeAgo: 'Just now',
          kind: NotificationKind.club,
          isRead: false,
          icon: club.icon,
          accentColor: club.primaryColor,
          targetClubId: club.id,
        ),
      );
    }

    _student = _student.copyWith(joinedClubIds: updatedJoined);
    notifyListeners();
    return joinedNow;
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

    notifyListeners();
    return true;
  }

  void cancelEventRegistration(String eventId) {
    final index = _events.indexWhere((e) => e.id == eventId);
    if (index == -1 || !isEventRegistered(eventId)) return;

    final event = _events[index];
    _events[index] = event.copyWith(
      registeredCount: (event.registeredCount - 1).clamp(0, event.participantLimit),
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
      authorRole: 'CSE ${_student.semester}',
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
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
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

  String _deriveInitials(String fullName) {
    final parts = fullName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName.isNotEmpty ? fullName[0].toUpperCase() : 'CS';
  }
}
