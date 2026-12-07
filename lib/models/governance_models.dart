import 'package:material_ui/material_ui.dart';

/// Four-level CSE HUB governance hierarchy.
enum UserRole {
  superAdminCreator('App Creator (Super Admin)', 'Level 1 · Central Admin', 1),
  superAdminChairman('Dept. Chairman (Super Admin)', 'Level 1 · Central Admin', 1),
  clubGS('General Secretary (GS)', 'Level 2 · Club Admin', 2),
  clubAGS('Asst. General Secretary (AGS)', 'Level 2 · Club Admin', 2),
  clubExecutive('Club Executive Member', 'Level 3 · Club Executive', 3),
  student('General Student', 'Level 4 · Student Member', 4);

  const UserRole(this.label, this.tierLabel, this.level);

  final String label;
  final String tierLabel;
  final int level;

  bool get isSuperAdmin =>
      this == UserRole.superAdminCreator || this == UserRole.superAdminChairman;

  bool get isClubAdmin => this == UserRole.clubGS || this == UserRole.clubAGS;

  bool get isProtected => isSuperAdmin;
}

/// Granular permissions assignable to Club Executives (and optionally toggled for AGS).
enum ClubPermission {
  noticeManagement('Notice Management', Icons.campaign_rounded),
  memberCoordination('Member Coordination', Icons.people_alt_rounded),
  classWorkshopManagement('Classes & Workshops', Icons.school_rounded),
  contestManagement('Contest Management', Icons.emoji_events_rounded),
  eventManagement('Event Management', Icons.event_available_rounded),
  teamManagement('Team Formation', Icons.groups_3_rounded);

  const ClubPermission(this.label, this.icon);

  final String label;
  final IconData icon;
}

/// Represents a user account with role, club scope, and granular permissions.
class GovernanceAccount {
  const GovernanceAccount({
    required this.id,
    required this.name,
    required this.studentId,
    required this.email,
    required this.batch,
    required this.session,
    required this.role,
    this.managedClubId,
    this.permissions = const {},
    this.isActive = true,
    this.isProtected = false,
  });

  final String id;
  final String name;
  final String studentId;
  final String email;
  final String batch;
  final String session;
  final UserRole role;
  final String? managedClubId;
  final Set<ClubPermission> permissions;
  final bool isActive;
  final bool isProtected;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'U';
  }

  bool canManageClub(String clubId) {
    if (!isActive) return false;
    if (role.isSuperAdmin) return true;
    if ((role.isClubAdmin || role == UserRole.clubExecutive) &&
        managedClubId == clubId) {
      return true;
    }
    return false;
  }

  bool hasClubPermission(String clubId, ClubPermission permission) {
    if (!isActive) return false;
    if (role.isSuperAdmin) return true;
    if (managedClubId != clubId) return false;
    if (role == UserRole.clubGS) return true;
    if (role == UserRole.clubAGS) {
      return permissions.isEmpty || permissions.contains(permission);
    }
    if (role == UserRole.clubExecutive) {
      return permissions.contains(permission);
    }
    return false;
  }

  GovernanceAccount copyWith({
    String? name,
    UserRole? role,
    String? managedClubId,
    Set<ClubPermission>? permissions,
    bool? isActive,
  }) {
    return GovernanceAccount(
      id: id,
      name: name ?? this.name,
      studentId: studentId,
      email: email,
      batch: batch,
      session: session,
      role: role ?? this.role,
      managedClubId: managedClubId ?? this.managedClubId,
      permissions: permissions ?? this.permissions,
      isActive: isActive ?? this.isActive,
      isProtected: isProtected,
    );
  }
}

/// Leadership record for each club (1 GS + 1 AGS + Former/Alumni history).
class ClubLeadership {
  const ClubLeadership({
    required this.clubId,
    required this.tenure,
    required this.gsName,
    required this.gsStudentId,
    required this.gsActive,
    required this.agsName,
    required this.agsStudentId,
    required this.agsActive,
    this.formerLeaders = const [],
  });

  final String clubId;
  final String tenure;
  final String gsName;
  final String gsStudentId;
  final bool gsActive;
  final String agsName;
  final String agsStudentId;
  final bool agsActive;
  final List<String> formerLeaders;

  ClubLeadership copyWith({
    String? tenure,
    String? gsName,
    String? gsStudentId,
    bool? gsActive,
    String? agsName,
    String? agsStudentId,
    bool? agsActive,
    List<String>? formerLeaders,
  }) {
    return ClubLeadership(
      clubId: clubId,
      tenure: tenure ?? this.tenure,
      gsName: gsName ?? this.gsName,
      gsStudentId: gsStudentId ?? this.gsStudentId,
      gsActive: gsActive ?? this.gsActive,
      agsName: agsName ?? this.agsName,
      agsStudentId: agsStudentId ?? this.agsStudentId,
      agsActive: agsActive ?? this.agsActive,
      formerLeaders: formerLeaders ?? this.formerLeaders,
    );
  }
}

/// Student application to join a club (managed by that club's GS/AGS).
enum MembershipStatus {
  pending('Pending'),
  approved('Approved'),
  rejected('Rejected'),
  suspended('Suspended');

  const MembershipStatus(this.label);
  final String label;
}

class ClubMembershipRecord {
  const ClubMembershipRecord({
    required this.id,
    required this.clubId,
    required this.studentName,
    required this.studentId,
    required this.batch,
    required this.roleTitle,
    required this.status,
    required this.joinedDate,
    this.isExecutive = false,
    this.executivePermissions = const {},
    this.note = '',
  });

  final String id;
  final String clubId;
  final String studentName;
  final String studentId;
  final String batch;
  final String roleTitle;
  final MembershipStatus status;
  final String joinedDate;
  final bool isExecutive;
  final Set<ClubPermission> executivePermissions;
  final String note;

  ClubMembershipRecord copyWith({
    String? roleTitle,
    MembershipStatus? status,
    bool? isExecutive,
    Set<ClubPermission>? executivePermissions,
  }) {
    return ClubMembershipRecord(
      id: id,
      clubId: clubId,
      studentName: studentName,
      studentId: studentId,
      batch: batch,
      roleTitle: roleTitle ?? this.roleTitle,
      status: status ?? this.status,
      joinedDate: joinedDate,
      isExecutive: isExecutive ?? this.isExecutive,
      executivePermissions: executivePermissions ?? this.executivePermissions,
      note: note,
    );
  }
}

/// Class or workshop session managed by Club GS/AGS with live attendance tracking.
class ClubClassSession {
  const ClubClassSession({
    required this.id,
    required this.clubId,
    required this.title,
    required this.instructor,
    required this.schedule,
    required this.venue,
    required this.materialNote,
    required this.registeredStudents,
    required this.attendedStudents,
  });

  final String id;
  final String clubId;
  final String title;
  final String instructor;
  final String schedule;
  final String venue;
  final String materialNote;
  final List<String> registeredStudents;
  final Set<String> attendedStudents;

  ClubClassSession copyWith({
    List<String>? registeredStudents,
    Set<String>? attendedStudents,
  }) {
    return ClubClassSession(
      id: id,
      clubId: clubId,
      title: title,
      instructor: instructor,
      schedule: schedule,
      venue: venue,
      materialNote: materialNote,
      registeredStudents: registeredStudents ?? this.registeredStudents,
      attendedStudents: attendedStudents ?? this.attendedStudents,
    );
  }
}

/// Central Approval workflow statuses & categories.
enum ApprovalStatus {
  pending('Pending'),
  approved('Approved'),
  rejected('Rejected'),
  needsRevision('Needs Revision');

  const ApprovalStatus(this.label);
  final String label;
}

class CentralApprovalRequest {
  const CentralApprovalRequest({
    required this.id,
    required this.clubId,
    required this.clubName,
    required this.category,
    required this.title,
    required this.summary,
    required this.submittedBy,
    required this.submittedAt,
    required this.status,
    this.reviewerName,
    this.reviewComment,
  });

  final String id;
  final String clubId;
  final String clubName;
  final String category;
  final String title;
  final String summary;
  final String submittedBy;
  final String submittedAt;
  final ApprovalStatus status;
  final String? reviewerName;
  final String? reviewComment;

  CentralApprovalRequest copyWith({
    ApprovalStatus? status,
    String? reviewerName,
    String? reviewComment,
  }) {
    return CentralApprovalRequest(
      id: id,
      clubId: clubId,
      clubName: clubName,
      category: category,
      title: title,
      summary: summary,
      submittedBy: submittedBy,
      submittedAt: submittedAt,
      status: status ?? this.status,
      reviewerName: reviewerName ?? this.reviewerName,
      reviewComment: reviewComment ?? this.reviewComment,
    );
  }
}

/// Immutable audit log entry recording administrative actions.
class AuditLogEntry {
  const AuditLogEntry({
    required this.id,
    required this.actorName,
    required this.actorRole,
    required this.action,
    required this.clubId,
    required this.clubName,
    required this.timestamp,
    this.previousValue,
    this.newValue,
    this.reason,
  });

  final String id;
  final String actorName;
  final String actorRole;
  final String action;
  final String clubId;
  final String clubName;
  final String timestamp;
  final String? previousValue;
  final String? newValue;
  final String? reason;
}
