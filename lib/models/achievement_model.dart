import 'package:material_ui/material_ui.dart';

/// Represents a student achievement or competition honor.
class AchievementModel {
  const AchievementModel({
    required this.id,
    required this.title,
    required this.organization,
    required this.date,
    required this.tier,
    required this.description,
    required this.icon,
    required this.color,
    required this.points,
  });

  final String id;
  final String title;
  final String organization;
  final String date;
  final String tier;
  final String description;
  final IconData icon;
  final Color color;
  final int points;
}

/// Represents a verifiable departmental or workshop certificate.
class CertificateModel {
  const CertificateModel({
    required this.id,
    required this.title,
    required this.issuedBy,
    required this.issueDate,
    required this.credentialId,
    required this.skills,
    required this.accentColor,
  });

  final String id;
  final String title;
  final String issuedBy;
  final String issueDate;
  final String credentialId;
  final List<String> skills;
  final Color accentColor;
}
