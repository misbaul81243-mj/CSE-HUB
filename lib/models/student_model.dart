/// Represents a university CSE student profile.
class StudentModel {
  const StudentModel({
    required this.id,
    required this.name,
    required this.studentId,
    required this.email,
    required this.department,
    required this.batch,
    required this.session,
    required this.bio,
    required this.avatarInitials,
    required this.interestedClubIds,
    required this.joinedClubIds,
    required this.registeredEventIds,
    required this.participatedEventIds,
    required this.semester,
    required this.cgpa,
  });

  final String id;
  final String name;
  final String studentId;
  final String email;
  final String department;
  final String batch;
  final String session;
  final String bio;
  final String avatarInitials;
  final List<String> interestedClubIds;
  final List<String> joinedClubIds;
  final List<String> registeredEventIds;
  final List<String> participatedEventIds;
  final String semester;
  final double cgpa;

  String get firstName => name.trim().split(' ').first;

  StudentModel copyWith({
    String? id,
    String? name,
    String? studentId,
    String? email,
    String? department,
    String? batch,
    String? session,
    String? bio,
    String? avatarInitials,
    List<String>? interestedClubIds,
    List<String>? joinedClubIds,
    List<String>? registeredEventIds,
    List<String>? participatedEventIds,
    String? semester,
    double? cgpa,
  }) {
    return StudentModel(
      id: id ?? this.id,
      name: name ?? this.name,
      studentId: studentId ?? this.studentId,
      email: email ?? this.email,
      department: department ?? this.department,
      batch: batch ?? this.batch,
      session: session ?? this.session,
      bio: bio ?? this.bio,
      avatarInitials: avatarInitials ?? this.avatarInitials,
      interestedClubIds: interestedClubIds ?? this.interestedClubIds,
      joinedClubIds: joinedClubIds ?? this.joinedClubIds,
      registeredEventIds: registeredEventIds ?? this.registeredEventIds,
      participatedEventIds: participatedEventIds ?? this.participatedEventIds,
      semester: semester ?? this.semester,
      cgpa: cgpa ?? this.cgpa,
    );
  }
}
