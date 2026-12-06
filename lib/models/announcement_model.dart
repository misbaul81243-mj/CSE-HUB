import 'package:material_ui/material_ui.dart';

/// Represents a department-wide announcement or notice.
class DepartmentAnnouncement {
  const DepartmentAnnouncement({
    required this.id,
    required this.title,
    required this.summary,
    required this.details,
    required this.category,
    required this.date,
    required this.author,
    required this.accentColor,
    this.isUrgent = false,
  });

  final String id;
  final String title;
  final String summary;
  final String details;
  final String category;
  final String date;
  final String author;
  final Color accentColor;
  final bool isUrgent;
}

/// Represents a recent departmental or student activity item shown on Home.
class RecentActivityModel {
  const RecentActivityModel({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.timestamp,
    required this.icon,
    required this.color,
    this.targetClubId,
    this.targetEventId,
  });

  final String id;
  final String title;
  final String subtitle;
  final String timestamp;
  final IconData icon;
  final Color color;
  final String? targetClubId;
  final String? targetEventId;
}
