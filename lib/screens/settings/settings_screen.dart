import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/config/app_env.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/role_switcher_sheet.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/api/cse_hub_api_client.dart';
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
              subtitle: Text(
                '${appState.activeAccount.role.label} · ${student.studentId}',
              ),
              trailing: const StatusBadge(
                label: 'Active',
                color: AppColors.success,
              ),
            ),
          ),
          const SizedBox(height: 16),

          Text('Governance & Role Control', style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(
                    Icons.switch_account_rounded,
                    color: AppColors.accentPurple,
                  ),
                  title: const Text('Switch Role Account'),
                  subtitle: Text(
                    'Current: ${appState.activeAccount.role.label}',
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => showRoleSwitcherSheet(context),
                ),
                if (appState.isSuperAdmin) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.admin_panel_settings_rounded,
                      color: AppColors.accentCyan,
                    ),
                    title: const Text('Open Central Super Admin Center'),
                    subtitle: const Text(
                      '7-Club switcher, approvals, GS/AGS handover & audit log',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context)
                        .pushNamed(AppRoutes.superAdminDashboard),
                  ),
                ] else if (appState.activeAccount.managedClubId != null) ...[
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(
                      Icons.dashboard_customize_rounded,
                      color: AppColors.accentCyan,
                    ),
                    title: const Text('Open Club Management Dashboard'),
                    subtitle: const Text('GS / AGS / Executive control hub'),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => Navigator.of(context).pushNamed(
                      AppRoutes.clubAdminDashboard,
                      arguments: appState.activeAccount.managedClubId,
                    ),
                  ),
                ],
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.groups_3_rounded,
                    color: AppColors.electricBlue,
                  ),
                  title: const Text('Dynamic Team Formation Hub'),
                  subtitle: const Text('Hackathons, ICPC, CTF & Squads'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.of(context)
                      .pushNamed(AppRoutes.teamFormation),
                ),
              ],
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

          Text('Backend API (Node.js + Supabase + Firebase Auth)',
              style: theme.textTheme.titleMedium),
          const SizedBox(height: 8),
          const _BackendConnectionCard(),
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

class _BackendConnectionCard extends StatefulWidget {
  const _BackendConnectionCard();

  @override
  State<_BackendConnectionCard> createState() => _BackendConnectionCardState();
}

class _BackendConnectionCardState extends State<_BackendConnectionCard> {
  final TextEditingController _urlCtrl = TextEditingController(
    text: CseHubApiClient.defaultAndroidEmulatorUrl,
  );
  bool _checking = false;

  @override
  void dispose() {
    _urlCtrl.dispose();
    super.dispose();
  }

  Future<void> _testConnection() async {
    setState(() => _checking = true);
    final info = await AppScope.read(context).connectToBackend(
      customBaseUrl: _urlCtrl.text,
    );
    if (!mounted) return;
    setState(() => _checking = false);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(info.message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final health = appState.backendHealth;
    final theme = Theme.of(context);
    final isOnline = appState.isBackendOnline;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  isOnline ? Icons.cloud_done_rounded : Icons.dns_outlined,
                  color: isOnline ? AppColors.success : AppColors.accentCyan,
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'Express REST API + Supabase + Firebase Auth',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                StatusBadge(
                  label: health == null
                      ? 'Ready'
                      : (isOnline ? 'Live Sync ON' : 'Offline Demo'),
                  color: isOnline ? AppColors.success : AppColors.warning,
                ),
              ],
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: [
                const StatusBadge(
                  label: 'Firebase: ${AppEnv.firebaseProjectId}',
                  color: AppColors.accentPurple,
                ),
                StatusBadge(
                  label: appState.isFirebaseAuthenticated
                      ? 'Firebase Auth Active'
                      : 'Demo Role Session',
                  color: appState.isFirebaseAuthenticated
                      ? AppColors.success
                      : AppColors.accentCyan,
                ),
              ],
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _urlCtrl,
              decoration: const InputDecoration(
                labelText: 'Backend Base URL',
                hintText: 'http://10.0.2.2:4000',
                prefixIcon: Icon(Icons.link_rounded),
              ),
            ),
            if (health != null) ...[
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  StatusBadge(
                    label: 'DB: ${health.databaseMode}',
                    color: AppColors.electricBlue,
                  ),
                  StatusBadge(
                    label: 'Auth: ${health.authMode}',
                    color: AppColors.accentPurple,
                  ),
                ],
              ),
            ],
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.tonalIcon(
                onPressed: _checking ? null : _testConnection,
                icon: Icon(
                  _checking ? Icons.sync_rounded : Icons.wifi_tethering_rounded,
                ),
                label: Text(
                  _checking
                      ? 'Connecting to Express Backend...'
                      : (isOnline
                          ? 'Connected — Re-Sync Backend'
                          : 'Connect & Enable Live Backend Sync'),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Start "npm start" in d:/project1/backend, then tap Connect. All notices, approvals, handovers, events & teams will sync live!',
              style: theme.textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
