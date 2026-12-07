/// Activity categories supported by the Universal Dynamic Team Formation Engine.
enum TeamActivityPreset {
  hackathon('Hackathon', 4, 5),
  icpcContest('Programming / ICPC', 3, 3),
  ctfSquad('Cyber Security CTF', 2, 4),
  roboticsSquad('Robotics Project', 3, 6),
  sportsSquad('Sports / Futsal Squad', 6, 8),
  studyCircle('Research / Study Group', 2, 5);

  const TeamActivityPreset(this.label, this.defaultMin, this.defaultMax);

  final String label;
  final int defaultMin;
  final int defaultMax;
}

/// Configurable team-based event/competition managed by a club's GS/AGS.
class TeamCompetition {
  const TeamCompetition({
    required this.id,
    required this.clubId,
    required this.clubName,
    required this.title,
    required this.preset,
    required this.description,
    required this.minTeamSize,
    required this.maxTeamSize,
    required this.teamFormationDeadline,
    required this.registrationDeadline,
    required this.eligibility,
    required this.suggestedRoles,
    this.isLocked = false,
  });

  final String id;
  final String clubId;
  final String clubName;
  final String title;
  final TeamActivityPreset preset;
  final String description;
  final int minTeamSize;
  final int maxTeamSize;
  final String teamFormationDeadline;
  final String registrationDeadline;
  final String eligibility;
  final List<String> suggestedRoles;
  final bool isLocked;

  String get sizeRangeLabel => minTeamSize == maxTeamSize
      ? '$minTeamSize members'
      : '$minTeamSize–$maxTeamSize members';

  TeamCompetition copyWith({bool? isLocked}) {
    return TeamCompetition(
      id: id,
      clubId: clubId,
      clubName: clubName,
      title: title,
      preset: preset,
      description: description,
      minTeamSize: minTeamSize,
      maxTeamSize: maxTeamSize,
      teamFormationDeadline: teamFormationDeadline,
      registrationDeadline: registrationDeadline,
      eligibility: eligibility,
      suggestedRoles: suggestedRoles,
      isLocked: isLocked ?? this.isLocked,
    );
  }
}

/// Team approval status managed by Club GS/AGS or Super Admins.
enum TeamApprovalStatus {
  forming('Forming'),
  pendingApproval('Pending Approval'),
  approved('Approved'),
  needsChanges('Needs Changes'),
  rejected('Rejected'),
  cancelled('Cancelled');

  const TeamApprovalStatus(this.label);
  final String label;
}

/// Member record inside a dynamic team.
class TeamMemberEntry {
  const TeamMemberEntry({
    required this.studentId,
    required this.name,
    required this.batch,
    required this.roleTag,
  });

  final String studentId;
  final String name;
  final String batch;
  final String roleTag;
}

/// Invitation or join request linked to a team.
enum InvitationStatus {
  pending('Pending'),
  accepted('Accepted'),
  rejected('Rejected');

  const InvitationStatus(this.label);
  final String label;
}

class TeamInvitation {
  const TeamInvitation({
    required this.id,
    required this.competitionId,
    required this.teamId,
    required this.teamName,
    required this.invitedStudentId,
    required this.invitedStudentName,
    required this.invitedByName,
    required this.roleTag,
    required this.status,
    required this.isJoinRequest,
  });

  final String id;
  final String competitionId;
  final String teamId;
  final String teamName;
  final String invitedStudentId;
  final String invitedStudentName;
  final String invitedByName;
  final String roleTag;
  final InvitationStatus status;
  final bool isJoinRequest;

  TeamInvitation copyWith({InvitationStatus? status}) {
    return TeamInvitation(
      id: id,
      competitionId: competitionId,
      teamId: teamId,
      teamName: teamName,
      invitedStudentId: invitedStudentId,
      invitedStudentName: invitedStudentName,
      invitedByName: invitedByName,
      roleTag: roleTag,
      status: status ?? this.status,
      isJoinRequest: isJoinRequest,
    );
  }
}

/// Represents a registered or forming team with full lifecycle controls.
class DynamicTeam {
  const DynamicTeam({
    required this.teamId,
    required this.competitionId,
    required this.clubId,
    required this.teamName,
    required this.leaderStudentId,
    required this.members,
    required this.approvalStatus,
    required this.createdAt,
    this.isOpenForRequests = true,
    this.lookingForRoles = const [],
    this.isLocked = false,
    this.adminComment,
    this.cancelReason,
  });

  final String teamId;
  final String competitionId;
  final String clubId;
  final String teamName;
  final String leaderStudentId;
  final List<TeamMemberEntry> members;
  final TeamApprovalStatus approvalStatus;
  final String createdAt;
  final bool isOpenForRequests;
  final List<String> lookingForRoles;
  final bool isLocked;
  final String? adminComment;
  final String? cancelReason;

  TeamMemberEntry get leader => members.firstWhere(
        (m) => m.studentId == leaderStudentId,
        orElse: () => members.first,
      );

  bool containsStudent(String studentId) =>
      members.any((m) => m.studentId == studentId);

  DynamicTeam copyWith({
    String? leaderStudentId,
    List<TeamMemberEntry>? members,
    TeamApprovalStatus? approvalStatus,
    bool? isOpenForRequests,
    List<String>? lookingForRoles,
    bool? isLocked,
    String? adminComment,
    String? cancelReason,
  }) {
    return DynamicTeam(
      teamId: teamId,
      competitionId: competitionId,
      clubId: clubId,
      teamName: teamName,
      leaderStudentId: leaderStudentId ?? this.leaderStudentId,
      members: members ?? this.members,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      createdAt: createdAt,
      isOpenForRequests: isOpenForRequests ?? this.isOpenForRequests,
      lookingForRoles: lookingForRoles ?? this.lookingForRoles,
      isLocked: isLocked ?? this.isLocked,
      adminComment: adminComment ?? this.adminComment,
      cancelReason: cancelReason ?? this.cancelReason,
    );
  }
}
