import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/status_badge.dart';
import '../../state/app_scope.dart';

/// 15. Settings Screen — Appearance, notification preferences, Firebase readiness & sign out.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _confirmLogout(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Sign Out of CSE HUB?'),
          content: const Text(
            'You can sign back in anytime using your student email or Demo Student access.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              onPressed: () {
                AppScope.read(context).logout();
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pushNamedAndRemoveUntil(
                  AppRoutes.login,
                  (_) => false,
                );
              },
              child: const Text('Sign Out'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final student = appState.student;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
        children: [
          // Account Summary Card
          Card(
            child: ListTile(
              contentPadding: const EdgeInsets.all(14),
              leading: CircleAvatar(
                radius: 24,
                backgroundColor:
                    theme.colorScheme.primary.withValues(alpha: 0.2),
                child: Text(
                  student.avatarInitials,
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              title: Text(student.name, style: theme.textTheme.titleMedium),
              subtitle: Text('${student.studentId} · ${student.email}'),
              trailing: const StatusBadge(
                label: 'Active',
                color: AppColors.success,
              ),
            ),
          ),
          const SizedBox(height: 20),

          Text('Appearance', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              secondary: Icon(
                appState.isDarkMode
                    ? Icons.dark_mode_rounded
                    : Icons.light_mode_rounded,
                color: AppColors.accentCyan,
              ),
              title: const Text('Dark Navy Tech Theme'),
              subtitle: const Text(
                'Recommended signature dark navy & blue CSE HUB look',
              ),
              value: appState.isDarkMode,
              onChanged: appState.setDarkMode,
            ),
          ),
          const SizedBox(height: 20),

          Text('Notification Preferences', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: const Icon(Icons.notifications_active_outlined),
                  title: const Text('Push Notifications'),
                  subtitle: const Text('Department urgent notices & alerts'),
                  value: appState.pushNotificationsEnabled,
                  onChanged: appState.setPushNotifications,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.event_available_outlined),
                  title: const Text('Event & Workshop Reminders'),
                  subtitle: const Text('Notify 24 hours before registered events'),
                  value: appState.eventRemindersEnabled,
                  onChanged: appState.setEventReminders,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.groups_outlined),
                  title: const Text('Club Announcements'),
                  subtitle: const Text('Updates from your joined CSE clubs'),
                  value: appState.clubUpdatesEnabled,
                  onChanged: appState.setClubUpdates,
                ),
                const Divider(height: 1),
                SwitchListTile(
                  secondary: const Icon(Icons.forum_outlined),
                  title: const Text('Community Replies'),
                  subtitle: const Text('Comments on your posts and team ideas'),
                  value: appState.communityAlertsEnabled,
                  onChanged: appState.setCommunityAlerts,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          Text('Architecture & Cloud Readiness',
              style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(
                        Icons.cloud_done_outlined,
                        color: AppColors.accentPurple,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Local Demo Mode (Firebase-Ready)',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'CSE HUB uses a modular Repository architecture so Firebase Authentication, Cloud Firestore, Firebase Storage, and Push Notifications can be connected cleanly in v2.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  const Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      StatusBadge(
                        label: 'Firebase Auth Ready',
                        color: AppColors.electricBlue,
                      ),
                      StatusBadge(
                        label: 'Firestore Schema Ready',
                        color: AppColors.accentCyan,
                      ),
                      StatusBadge(
                        label: 'FCM Ready',
                        color: AppColors.accentPurple,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),

          Text('About', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline_rounded),
                  title: const Text('About CSE HUB'),
                  subtitle: const Text('Version 1.0.0 · Android Material 3'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'CSE HUB',
                      applicationVersion: '1.0.0',
                      applicationIcon: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Icon(
                          Icons.hub_rounded,
                          color: Colors.white,
                        ),
                      ),
                      children: const [
                        Text(
                          'Centralized Department Management and Student Community mobile application for the Department of Computer Science & Engineering.',
                        ),
                      ],
                    );
                  },
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Open Notification Center'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context)
                      .pushNamed(AppRoutes.notifications),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
              ),
              onPressed: () => _confirmLogout(context),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Sign Out'),
            ),
          ),
        ],
      ),
    );
  }
}
