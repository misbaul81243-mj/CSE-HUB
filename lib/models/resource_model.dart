import 'package:material_ui/material_ui.dart';

/// Represents a categorized learning resource in the CSE Resource Library.
class ResourceModel {
  const ResourceModel({
    required this.id,
    required this.title,
    required this.category,
    required this.format,
    required this.level,
    required this.description,
    required this.author,
    required this.duration,
    required this.keyTopics,
    required this.icon,
    required this.accentColor,
    this.clubId,
  });

  final String id;
  final String title;
  final String category;
  final String format;
  final String level;
  final String description;
  final String author;
  final String duration;
  final List<String> keyTopics;
  final IconData icon;
  final Color accentColor;
  final String? clubId;
}
