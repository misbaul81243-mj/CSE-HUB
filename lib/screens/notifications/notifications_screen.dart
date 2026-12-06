import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/status_badge.dart';
import '../../state/app_scope.dart';

/// 11. Notifications Screen — Department alerts, event reminders & club updates.
class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  bool _unreadOnly = false;

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final theme = Theme.of(context);
    final items = _unreadOnly
        ? appState.notifications.where((n) => !n.isRead).toList()
        : appState.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (appState.unreadNotificationCount > 0)
            TextButton(
              onPressed: () {
                appState.markAllNotificationsRead();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('All notifications marked as read.'),
                  ),
                );
              },
              child: const Text('Mark all read'),
            ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: Row(
              children: [
                ChoiceChip(
                  label: Text('All (${appState.notifications.length})'),
                  selected: !_unreadOnly,
                  onSelected: (_) => setState(() => _unreadOnly = false),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text('Unread (${appState.unreadNotificationCount})'),
                  selected: _unreadOnly,
                  onSelected: (_) => setState(() => _unreadOnly = true),
                ),
              ],
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? EmptyStateView(
                    icon: Icons.notifications_none_rounded,
                    title: 'All Caught Up!',
                    message:
                        'You have no unread department or club notifications right now.',
                    actionLabel: _unreadOnly ? 'Show All' : null,
                    onAction: _unreadOnly
                        ? () => setState(() => _unreadOnly = false)
                        : null,
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: items.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final notification = items[index];
                      return Card(
                        color: notification.isRead
                            ? theme.cardTheme.color
                            : theme.colorScheme.primary.withValues(alpha: 0.12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            appState.markNotificationRead(notification.id);
                            if (notification.targetEventId != null) {
                              Navigator.of(context).pushNamed(
                                AppRoutes.eventDetails,
                                arguments: notification.targetEventId,
                              );
                            } else if (notification.targetClubId != null) {
                              Navigator.of(context).pushNamed(
                                AppRoutes.clubDetails,
                                arguments: notification.targetClubId,
                              );
                            }
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(15),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    color: notification.accentColor
                                        .withValues(alpha: 0.18),
                                    borderRadius: BorderRadius.circular(13),
                                  ),
                                  child: Icon(
                                    notification.icon,
                                    color: notification.accentColor,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 13),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          StatusBadge(
                                            label: notification.kind.label,
                                            color: notification.accentColor,
                                          ),
                                          const Spacer(),
                                          Text(
                                            notification.timeAgo,
                                            style: theme.textTheme.bodySmall,
                                          ),
                                          if (!notification.isRead) ...[
                                            const SizedBox(width: 6),
                                            Container(
                                              width: 8,
                                              height: 8,
                                              decoration: BoxDecoration(
                                                color:
                                                    theme.colorScheme.secondary,
                                                shape: BoxShape.circle,
                                              ),
                                            ),
                                          ],
                                        ],
                                      ),
                                      const SizedBox(height: 8),
                                      Text(
                                        notification.title,
                                        style: theme.textTheme.titleMedium,
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        notification.body,
                                        style: theme.textTheme.bodyMedium,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
