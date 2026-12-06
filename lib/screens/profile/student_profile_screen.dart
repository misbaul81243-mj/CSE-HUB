import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/club_avatar.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../state/app_scope.dart';

/// 10. Student Profile Screen — Academic profile, clubs, events, awards & certificates.
class StudentProfileScreen extends StatelessWidget {
  const StudentProfileScreen({super.key});

  void _openEditProfileSheet(BuildContext context) {
    final appState = AppScope.read(context);
    final student = appState.student;
    final nameController = TextEditingController(text: student.name);
    final bioController = TextEditingController(text: student.bio);
    final batchController = TextEditingController(text: student.batch);
    final sessionController = TextEditingController(text: student.session);
    final selectedInterested = Set<String>.from(student.interestedClubIds);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(
                22,
                4,
                22,
                MediaQuery.of(sheetContext).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Edit Student Profile',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'Full Name',
                      prefixIcon: Icon(Icons.person_outline_rounded),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: batchController,
                          decoration: const InputDecoration(labelText: 'Batch'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: sessionController,
                          decoration:
                              const InputDecoration(labelText: 'Session'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: bioController,
                    maxLines: 3,
                    decoration: const InputDecoration(
                      labelText: 'Bio',
                      alignLabelWithHint: true,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Interested Clubs',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: appState.clubs.map((club) {
                      final active = selectedInterested.contains(club.id);
                      return FilterChip(
                        label: Text(club.shortName),
                        selected: active,
                        onSelected: (value) {
                          setModalState(() {
                            if (value) {
                              selectedInterested.add(club.id);
                            } else {
                              selectedInterested.remove(club.id);
                            }
                          });
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        appState.updateStudentProfile(
                          name: nameController.text,
                          bio: bioController.text,
                          batch: batchController.text,
                          session: sessionController.text,
                          interestedClubIds: selectedInterested.toList(),
                        );
                        Navigator.of(sheetContext).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Student profile updated!'),
                          ),
                        );
                      },
                      child: const Text('Save Changes'),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final student = appState.student;
    final theme = Theme.of(context);

    final joinedClubs = appState.clubs
        .where((c) => student.joinedClubIds.contains(c.id))
        .toList();
    final interestedClubs = appState.clubs
        .where((c) => student.interestedClubIds.contains(c.id))
        .toList();
    final participatedEvents = appState.events
        .where(
          (e) =>
              student.participatedEventIds.contains(e.id) ||
              student.registeredEventIds.contains(e.id),
        )
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Student Profile'),
        actions: [
          IconButton(
            tooltip: 'Edit Profile',
            onPressed: () => _openEditProfileSheet(context),
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Settings',
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 6, 20, 28),
        children: [
          // Profile Identity Hero Card
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Colors.white.withValues(alpha: 0.14)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 68,
                      height: 68,
                      decoration: BoxDecoration(
                        gradient: AppColors.cyanBlueGradient,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.45),
                          width: 2.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        student.avatarInitials,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            student.name,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            student.studentId,
                            style: const TextStyle(
                              color: AppColors.neonCyan,
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            student.department,
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.8),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  student.bio,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.86),
                    fontSize: 13.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    _ProfileMetaPill(label: 'Batch', value: student.batch),
                    const SizedBox(width: 8),
                    _ProfileMetaPill(label: 'Session', value: student.session),
                    const SizedBox(width: 8),
                    _ProfileMetaPill(
                      label: 'Semester',
                      value: student.semester,
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Quick Utility Tiles
          Row(
            children: [
              Expanded(
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    leading: const Icon(
                      Icons.emoji_events_rounded,
                      color: AppColors.warning,
                    ),
                    title: Text(
                      '${appState.achievements.length} Awards',
                      style: theme.textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      '${appState.certificates.length} Certificates',
                      style: theme.textTheme.bodySmall,
                    ),
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.achievements),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Card(
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    leading: const Icon(
                      Icons.menu_book_rounded,
                      color: AppColors.accentCyan,
                    ),
                    title: Text(
                      'Resources',
                      style: theme.textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      '${appState.bookmarkedResourceIds.length} Saved',
                      style: theme.textTheme.bodySmall,
                    ),
                    onTap: () =>
                        Navigator.of(context).pushNamed(AppRoutes.resources),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),

          // Interested Clubs
          const SectionHeader(
            title: 'Interested Clubs',
            subtitle: 'Topics you follow in the CSE department',
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: interestedClubs
                .map(
                  (club) => ActionChip(
                    avatar: Icon(
                      club.icon,
                      size: 16,
                      color: club.primaryColor,
                    ),
                    label: Text(club.name),
                    onPressed: () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.clubDetails,
                        arguments: club.id,
                      );
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 22),

          // Joined Clubs
          SectionHeader(
            title: 'Joined Clubs (${joinedClubs.length})',
            actionLabel: 'Browse All',
            onActionTap: () => appState.setTabIndex(1),
          ),
          const SizedBox(height: 10),
          if (joinedClubs.isEmpty)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'You have not joined any clubs yet. Visit the Clubs tab to join!',
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            )
          else
            ...joinedClubs.map(
              (club) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    leading: ClubAvatar(
                      icon: club.icon,
                      primaryColor: club.primaryColor,
                      secondaryColor: club.secondaryColor,
                      size: 44,
                      iconSize: 22,
                    ),
                    title: Text(club.name, style: theme.textTheme.titleMedium),
                    subtitle: Text(club.meetingSchedule),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () {
                      Navigator.of(context).pushNamed(
                        AppRoutes.clubDetails,
                        arguments: club.id,
                      );
                    },
                  ),
                ),
              ),
            ),
          const SizedBox(height: 16),

          // Participated & Registered Events
          SectionHeader(
            title: 'Participated & Registered Events (${participatedEvents.length})',
            actionLabel: 'All Events',
            onActionTap: () => appState.setTabIndex(2),
          ),
          const SizedBox(height: 10),
          ...participatedEvents.take(5).map((event) {
            final isUpcomingReg = !event.isPast;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: ClubAvatar(
                    icon: event.posterIcon,
                    primaryColor: event.gradientStart,
                    secondaryColor: event.gradientEnd,
                    size: 44,
                    iconSize: 22,
                  ),
                  title: Text(
                    event.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall,
                  ),
                  subtitle: Text('${event.organizedBy} · ${event.date}'),
                  trailing: StatusBadge(
                    label: isUpcomingReg ? 'Upcoming' : 'Attended',
                    color: isUpcomingReg
                        ? AppColors.accentCyan
                        : AppColors.success,
                  ),
                  onTap: () {
                    Navigator.of(context).pushNamed(
                      AppRoutes.eventDetails,
                      arguments: event.id,
                    );
                  },
                ),
              ),
            );
          }),
          const SizedBox(height: 16),

          // Achievements & Certificates Preview
          SectionHeader(
            title: 'Achievements & Certificates',
            actionLabel: 'View All',
            onActionTap: () =>
                Navigator.of(context).pushNamed(AppRoutes.achievements),
          ),
          const SizedBox(height: 10),
          ...appState.achievements.take(2).map(
                (achievement) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: achievement.color.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(achievement.icon, color: achievement.color),
                      ),
                      title: Text(
                        achievement.title,
                        style: theme.textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        '${achievement.organization} · ${achievement.date}',
                      ),
                      trailing: StatusBadge(
                        label: '+${achievement.points} pts',
                        color: achievement.color,
                      ),
                      onTap: () => Navigator.of(context)
                          .pushNamed(AppRoutes.achievements),
                    ),
                  ),
                ),
              ),
          ...appState.certificates.take(2).map(
                (cert) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Card(
                    child: ListTile(
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: cert.accentColor.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          Icons.verified_rounded,
                          color: cert.accentColor,
                        ),
                      ),
                      title: Text(cert.title, style: theme.textTheme.titleSmall),
                      subtitle: Text(
                        '${cert.issuedBy} · ID: ${cert.credentialId}',
                      ),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => Navigator.of(context)
                          .pushNamed(AppRoutes.achievements),
                    ),
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _ProfileMetaPill extends StatelessWidget {
  const _ProfileMetaPill({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.11),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.7),
                fontSize: 10.5,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
