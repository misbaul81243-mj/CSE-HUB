import 'package:material_ui/material_ui.dart';

/// Represents a CSE departmental or club event, workshop, or competition.
class EventModel {
  const EventModel({
    required this.id,
    required this.title,
    required this.clubId,
    required this.organizedBy,
    required this.description,
    required this.date,
    required this.time,
    required this.venue,
    required this.registrationDeadline,
    required this.participantLimit,
    required this.registeredCount,
    required this.category,
    required this.posterIcon,
    required this.gradientStart,
    required this.gradientEnd,
    this.isFeatured = false,
    this.isWorkshop = false,
    this.isPast = false,
    this.highlights = const [],
  });

  final String id;
  final String title;
  final String clubId;
  final String organizedBy;
  final String description;
  final String date;
  final String time;
  final String venue;
  final String registrationDeadline;
  final int participantLimit;
  final int registeredCount;
  final String category;
  final IconData posterIcon;
  final Color gradientStart;
  final Color gradientEnd;
  final bool isFeatured;
  final bool isWorkshop;
  final bool isPast;
  final List<String> highlights;

  int get seatsLeft => (participantLimit - registeredCount).clamp(0, participantLimit);

  double get fillRatio =>
      participantLimit == 0 ? 0 : (registeredCount / participantLimit).clamp(0.0, 1.0);

  bool get isFull => registeredCount >= participantLimit;

  EventModel copyWith({
    int? registeredCount,
  }) {
    return EventModel(
      id: id,
      title: title,
      clubId: clubId,
      organizedBy: organizedBy,
      description: description,
      date: date,
      time: time,
      venue: venue,
      registrationDeadline: registrationDeadline,
      participantLimit: participantLimit,
      registeredCount: registeredCount ?? this.registeredCount,
      category: category,
      posterIcon: posterIcon,
      gradientStart: gradientStart,
      gradientEnd: gradientEnd,
      isFeatured: isFeatured,
      isWorkshop: isWorkshop,
      isPast: isPast,
      highlights: highlights,
    );
  }
}
