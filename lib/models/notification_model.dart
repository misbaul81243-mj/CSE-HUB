import 'package:material_ui/material_ui.dart';

/// Type of in-app notification.
enum NotificationKind {
  event('Event'),
  announcement('Notice'),
  club('Club'),
  community('Community'),
  achievement('Award');

  const NotificationKind(this.label);
  final String label;
}

/// Represents a notification delivered to the student.
class AppNotification {
  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.timeAgo,
    required this.kind,
    required this.isRead,
    required this.icon,
    required this.accentColor,
    this.targetEventId,
    this.targetClubId,
  });

  final String id;
  final String title;
  final String body;
  final String timeAgo;
  final NotificationKind kind;
  final bool isRead;
  final IconData icon;
  final Color accentColor;
  final String? targetEventId;
  final String? targetClubId;

  AppNotification copyWith({bool? isRead}) {
    return AppNotification(
      id: id,
      title: title,
      body: body,
      timeAgo: timeAgo,
      kind: kind,
      isRead: isRead ?? this.isRead,
      icon: icon,
      accentColor: accentColor,
      targetEventId: targetEventId,
      targetClubId: targetClubId,
    );
  }
}
