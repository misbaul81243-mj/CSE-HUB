import '../../models/achievement_model.dart';
import '../../models/announcement_model.dart';
import '../../models/club_model.dart';
import '../../models/community_post_model.dart';
import '../../models/event_model.dart';
import '../../models/governance_models.dart';
import '../../models/notification_model.dart';
import '../../models/resource_model.dart';
import '../../models/student_model.dart';
import '../../models/team_formation_models.dart';
import '../mock_data/mock_announcements.dart';
import '../mock_data/mock_clubs.dart';
import '../mock_data/mock_community.dart';
import '../mock_data/mock_events.dart';
import '../mock_data/mock_governance.dart';
import '../mock_data/mock_resources.dart';
import '../mock_data/mock_students.dart';
import 'cse_hub_repository.dart';

/// Local in-memory implementation of [CseHubRepository] for v1 offline demo.
class LocalCseHubRepository implements CseHubRepository {
  const LocalCseHubRepository();

  @override
  StudentModel getDefaultStudent() => defaultStudent;

  @override
  List<ClubModel> getClubs() => List<ClubModel>.from(mockClubs);

  @override
  List<EventModel> getEvents() => List<EventModel>.from(mockEvents);

  @override
  List<DepartmentAnnouncement> getDepartmentAnnouncements() =>
      List<DepartmentAnnouncement>.from(mockDepartmentAnnouncements);

  @override
  List<RecentActivityModel> getRecentActivities() =>
      List<RecentActivityModel>.from(mockRecentActivities);

  @override
  List<CommunityPost> getCommunityPosts() =>
      List<CommunityPost>.from(mockCommunityPosts);

  @override
  List<ResourceModel> getResources() => List<ResourceModel>.from(mockResources);

  @override
  List<AppNotification> getNotifications() =>
      List<AppNotification>.from(mockNotifications);

  @override
  List<AchievementModel> getAchievements() =>
      List<AchievementModel>.from(mockAchievements);

  @override
  List<CertificateModel> getCertificates() =>
      List<CertificateModel>.from(mockCertificates);

  @override
  List<GovernanceAccount> getGovernanceAccounts() =>
      List<GovernanceAccount>.from(mockGovernanceAccounts);

  @override
  List<ClubLeadership> getClubLeaderships() =>
      List<ClubLeadership>.from(mockClubLeaderships);

  @override
  List<TeamMemberEntry> getStudentDirectory() =>
      List<TeamMemberEntry>.from(mockStudentDirectory);

  @override
  List<ClubMembershipRecord> getMembershipRecords() =>
      List<ClubMembershipRecord>.from(mockMembershipRecords);

  @override
  List<ClubClassSession> getClubClasses() =>
      List<ClubClassSession>.from(mockClubClasses);

  @override
  List<CentralApprovalRequest> getApprovalRequests() =>
      List<CentralApprovalRequest>.from(mockApprovalRequests);

  @override
  List<AuditLogEntry> getAuditLogs() => List<AuditLogEntry>.from(mockAuditLogs);

  @override
  List<TeamCompetition> getTeamCompetitions() =>
      List<TeamCompetition>.from(mockTeamCompetitions);

  @override
  List<DynamicTeam> getDynamicTeams() =>
      List<DynamicTeam>.from(mockDynamicTeams);

  @override
  List<TeamInvitation> getTeamInvitations() =>
      List<TeamInvitation>.from(mockTeamInvitations);
}
