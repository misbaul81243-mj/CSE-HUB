import '../../models/achievement_model.dart';
import '../../models/announcement_model.dart';
import '../../models/club_model.dart';
import '../../models/community_post_model.dart';
import '../../models/event_model.dart';
import '../../models/notification_model.dart';
import '../../models/resource_model.dart';
import '../../models/student_model.dart';

/// Abstract data contract for CSE HUB.
///
/// Currently backed by [LocalCseHubRepository] with realistic local dummy data.
/// When Firebase is integrated later, implement a `FirebaseCseHubRepository`
/// using Firebase Auth, Cloud Firestore, Firebase Storage, and FCM without
/// rewriting UI screens or state orchestration.
abstract class CseHubRepository {
  StudentModel getDefaultStudent();
  List<ClubModel> getClubs();
  List<EventModel> getEvents();
  List<DepartmentAnnouncement> getDepartmentAnnouncements();
  List<RecentActivityModel> getRecentActivities();
  List<CommunityPost> getCommunityPosts();
  List<ResourceModel> getResources();
  List<AppNotification> getNotifications();
  List<AchievementModel> getAchievements();
  List<CertificateModel> getCertificates();
}
