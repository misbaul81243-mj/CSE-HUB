import 'package:material_ui/material_ui.dart';

/// Represents a club member with role and batch metadata.
class ClubMember {
  const ClubMember({
    required this.id,
    required this.name,
    required this.role,
    required this.batch,
    required this.specialty,
  });

  final String id;
  final String name;
  final String role;
  final String batch;
  final String specialty;

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    return name.isNotEmpty ? name[0].toUpperCase() : 'S';
  }
}

/// Represents a club-specific announcement.
class ClubAnnouncement {
  const ClubAnnouncement({
    required this.id,
    required this.title,
    required this.message,
    required this.date,
    required this.postedBy,
    this.isPinned = false,
  });

  final String id;
  final String title;
  final String message;
  final String date;
  final String postedBy;
  final bool isPinned;
}

/// Represents one of the seven CSE departmental clubs.
class ClubModel {
  const ClubModel({
    required this.id,
    required this.name,
    required this.shortName,
    required this.tagline,
    required this.description,
    required this.icon,
    required this.primaryColor,
    required this.secondaryColor,
    required this.meetingSchedule,
    required this.roomLocation,
    required this.facultyAdvisor,
    required this.memberCount,
    required this.activities,
    required this.announcements,
    required this.members,
    required this.achievements,
    required this.resourceCategory,
  });

  final String id;
  final String name;
  final String shortName;
  final String tagline;
  final String description;
  final IconData icon;
  final Color primaryColor;
  final Color secondaryColor;
  final String meetingSchedule;
  final String roomLocation;
  final String facultyAdvisor;
  final int memberCount;
  final List<String> activities;
  final List<ClubAnnouncement> announcements;
  final List<ClubMember> members;
  final List<String> achievements;
  final String resourceCategory;

  ClubModel copyWith({
    int? memberCount,
    List<String>? activities,
    List<ClubAnnouncement>? announcements,
    List<ClubMember>? members,
    List<String>? achievements,
  }) {
    return ClubModel(
      id: id,
      name: name,
      shortName: shortName,
      tagline: tagline,
      description: description,
      icon: icon,
      primaryColor: primaryColor,
      secondaryColor: secondaryColor,
      meetingSchedule: meetingSchedule,
      roomLocation: roomLocation,
      facultyAdvisor: facultyAdvisor,
      memberCount: memberCount ?? this.memberCount,
      activities: activities ?? this.activities,
      announcements: announcements ?? this.announcements,
      members: members ?? this.members,
      achievements: achievements ?? this.achievements,
      resourceCategory: resourceCategory,
    );
  }
}
