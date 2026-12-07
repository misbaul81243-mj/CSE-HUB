import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/club_avatar.dart';
import '../../core/widgets/event_poster_banner.dart';
import '../../core/widgets/info_chip.dart';
import '../../core/widgets/role_switcher_sheet.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/announcement_model.dart';
import '../../models/governance_models.dart';
import '../../state/app_scope.dart';

/// 5. Home Dashboard — Personalized CSE ecosystem hub.
class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({super.key});

  String _greetingText() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Good Morning';
    if (hour < 17) return 'Good Afternoon';
    return 'Good Evening';
  }

  void _showAnnouncementSheet(
    BuildContext context,
    DepartmentAnnouncement announcement,
  ) {
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 4, 22, 28),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  StatusBadge(
                    label: announcement.category,
                    color: announcement.accentColor,
                  ),
                  if (announcement.isUrgent) ...[
                    const SizedBox(width: 8),
                    const StatusBadge(
                      label: 'Urgent',
                      color: AppColors.danger,
                      filled: true,
                    ),
                  ],
                  const Spacer(),
                  Text(announcement.date, style: theme.textTheme.bodySmall),
                ],
              ),
              const SizedBox(height: 14),
              Text(announcement.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              InfoChip(
                icon: Icons.account_balance_rounded,
                label: announcement.author,
              ),
              const SizedBox(height: 16),
              Text(
                announcement.details,
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 22),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: const Text('Got It'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final student = appState.student;
    final theme = Theme.of(context);
    final upcomingEvents = appState.upcomingEvents;
    final featuredWorkshops = appState.featuredWorkshops;

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            // Top Greeting Header
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => appState.setTabIndex(4),
                      child: Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          gradient: AppColors.primaryGradient,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: AppColors.neonCyan.withValues(alpha: 0.65),
                            width: 2,
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          student.avatarInitials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${_greetingText()}, ${student.firstName}',
                            style: theme.textTheme.titleLarge,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${student.studentId} · ${student.batch}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.secondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton.filledTonal(
                      tooltip: 'Switch Role',
                      onPressed: () => showRoleSwitcherSheet(context),
                      icon: const Icon(Icons.switch_account_rounded),
                    ),
                    const SizedBox(width: 6),
                    IconButton.filledTonal(
                      tooltip: 'Notifications',
                      onPressed: () {
                        Navigator.of(context)
                            .pushNamed(AppRoutes.notifications);
                      },
                      icon: Badge.count(
                        count: appState.unreadNotificationCount,
                        isLabelVisible: appState.unreadNotificationCount > 0,
                        child: const Icon(Icons.notifications_outlined),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Role-Based Governance Control Card (Super Admin / Club GS & AGS / Team Hub)
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
                child: _RoleActionBanner(
                  account: appState.activeAccount,
                  pendingApprovals: appState.pendingApprovalCount,
                  pendingInvites:
                      appState.pendingInvitationsForCurrentUser().length,
                  managedClubName: appState.activeAccount.managedClubId != null
                      ? appState
                          .getClubById(appState.activeAccount.managedClubId!)
                          ?.shortName
                      : null,
                  onPrimaryAction: () {
                    if (appState.isSuperAdmin) {
                      Navigator.of(context)
                          .pushNamed(AppRoutes.superAdminDashboard);
                    } else if (appState.activeAccount.managedClubId != null) {
                      Navigator.of(context).pushNamed(
                        AppRoutes.clubAdminDashboard,
                        arguments: appState.activeAccount.managedClubId,
                      );
                    } else {
                      Navigator.of(context).pushNamed(AppRoutes.teamFormation);
                    }
                  },
                ),
              ),
            ),

            // Hero Department Ecosystem Summary Card
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: AppColors.heroGradient,
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: Colors.white.withValues(alpha: 0.14),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.primaryBlue.withValues(alpha: 0.25),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.hub_rounded,
                                  size: 14,
                                  color: AppColors.neonCyan,
                                ),
                                SizedBox(width: 5),
                                Text(
                                  'CSE HUB ECOSYSTEM',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.8,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Spacer(),
                          Text(
                            student.semester,
                            style: const TextStyle(
                              color: AppColors.neonCyan,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'Your Department, Clubs & Events in One Place',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _HeroStat(
                            value: '${student.joinedClubIds.length}',
                            label: 'Clubs Joined',
                          ),
                          _HeroStat(
                            value: '${student.registeredEventIds.length}',
                            label: 'Registered',
                          ),
                          _HeroStat(
                            value: '${appState.totalAchievementPoints}',
                            label: 'CSE Points',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Quick Access Buttons
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 22, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionHeader(title: 'Quick Access'),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.groups_3_rounded,
                            label: 'Teams',
                            color: AppColors.accentPurple,
                            onTap: () => Navigator.of(context)
                                .pushNamed(AppRoutes.teamFormation),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.menu_book_rounded,
                            label: 'Resources',
                            color: AppColors.accentCyan,
                            onTap: () => Navigator.of(context)
                                .pushNamed(AppRoutes.resources),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.emoji_events_rounded,
                            label: 'Awards',
                            color: AppColors.warning,
                            onTap: () => Navigator.of(context)
                                .pushNamed(AppRoutes.achievements),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _QuickActionTile(
                            icon: Icons.tune_rounded,
                            label: 'Settings',
                            color: AppColors.electricBlue,
                            onTap: () => Navigator.of(context)
                                .pushNamed(AppRoutes.settings),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            // Seven Club Shortcuts
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: SectionHeader(
                  title: 'CSE Department Clubs',
                  subtitle: 'All 7 active student communities',
                  actionLabel: 'All Clubs',
                  onActionTap: () => appState.setTabIndex(1),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 112,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: appState.clubs.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 12),
                  itemBuilder: (context, index) {
                    final club = appState.clubs[index];
                    final joined = appState.isClubJoined(club.id);
                    return InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          AppRoutes.clubDetails,
                          arguments: club.id,
                        );
                      },
                      child: Container(
                        width: 96,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: theme.cardTheme.color,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: joined
                                ? club.primaryColor.withValues(alpha: 0.65)
                                : theme.colorScheme.outline
                                    .withValues(alpha: 0.6),
                          ),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ClubAvatar(
                              icon: club.icon,
                              primaryColor: club.primaryColor,
                              secondaryColor: club.secondaryColor,
                              size: 46,
                              iconSize: 23,
                              borderRadius: 14,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              club.shortName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.titleSmall?.copyWith(
                                fontSize: 12,
                              ),
                            ),
                            if (joined) ...[
                              const SizedBox(height: 2),
                              Text(
                                'Joined',
                                style: TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w700,
                                  color: club.secondaryColor,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),

            // Upcoming Events
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: SectionHeader(
                  title: 'Upcoming Events',
                  subtitle: 'Competitions, seminars & campus fests',
                  actionLabel: 'Explore All',
                  onActionTap: () => appState.setTabIndex(2),
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 244,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  scrollDirection: Axis.horizontal,
                  itemCount: upcomingEvents.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 14),
                  itemBuilder: (context, index) {
                    final event = upcomingEvents[index];
                    final registered = appState.isEventRegistered(event.id);
                    return SizedBox(
                      width: 274,
                      child: Card(
                        clipBehavior: Clip.antiAlias,
                        child: InkWell(
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.eventDetails,
                              arguments: event.id,
                            );
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              EventPosterBanner(
                                event: event,
                                height: 132,
                                borderRadius: 0,
                                showRegisteredPill: true,
                                isRegistered: registered,
                              ),
                              Padding(
                                padding: const EdgeInsets.all(13),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    InfoChip(
                                      icon: Icons.calendar_today_rounded,
                                      label: '${event.date} · ${event.time}',
                                    ),
                                    const SizedBox(height: 6),
                                    InfoChip(
                                      icon: Icons.location_on_outlined,
                                      label: event.venue,
                                    ),
                                    const SizedBox(height: 10),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            child: LinearProgressIndicator(
                                              value: event.fillRatio,
                                              minHeight: 5,
                                              backgroundColor: theme
                                                  .colorScheme.outline
                                                  .withValues(alpha: 0.4),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Text(
                                          '${event.seatsLeft} seats left',
                                          style: theme.textTheme.bodySmall
                                              ?.copyWith(
                                            fontWeight: FontWeight.w700,
                                            color: theme.colorScheme.secondary,
                                          ),
                                        ),
                                      ],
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
            ),

            // Featured Workshops
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: SectionHeader(
                  title: 'Featured Workshops',
                  subtitle: 'Hands-on skill sessions with certificates',
                  actionLabel: 'See Events',
                  onActionTap: () => appState.setTabIndex(2),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList.separated(
                itemCount: featuredWorkshops.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final workshop = featuredWorkshops[index];
                  final registered = appState.isEventRegistered(workshop.id);
                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () {
                        Navigator.of(context).pushNamed(
                          AppRoutes.eventDetails,
                          arguments: workshop.id,
                        );
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            ClubAvatar(
                              icon: workshop.posterIcon,
                              primaryColor: workshop.gradientStart,
                              secondaryColor: workshop.gradientEnd,
                              size: 52,
                              iconSize: 26,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    workshop.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${workshop.organizedBy} · ${workshop.date}',
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            StatusBadge(
                              label: registered ? 'Joined' : 'Open',
                              color: registered
                                  ? AppColors.success
                                  : AppColors.accentCyan,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Latest Department Announcements
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: SectionHeader(
                  title: 'Latest Department Announcements',
                  subtitle: 'Official notices from the Dept. of CSE',
                  actionLabel: 'Alerts',
                  onActionTap: () => Navigator.of(context)
                      .pushNamed(AppRoutes.notifications),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList.separated(
                itemCount: appState.announcements.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final notice = appState.announcements[index];
                  return Card(
                    child: InkWell(
                      borderRadius: BorderRadius.circular(18),
                      onTap: () => _showAnnouncementSheet(context, notice),
                      child: Padding(
                        padding: const EdgeInsets.all(15),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                StatusBadge(
                                  label: notice.category,
                                  color: notice.accentColor,
                                ),
                                if (notice.isUrgent) ...[
                                  const SizedBox(width: 8),
                                  const StatusBadge(
                                    label: 'Urgent',
                                    color: AppColors.danger,
                                    filled: true,
                                  ),
                                ],
                                const Spacer(),
                                Text(
                                  notice.date,
                                  style: theme.textTheme.bodySmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              notice.title,
                              style: theme.textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              notice.summary,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // Recent Activities
            const SliverToBoxAdapter(
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 24, 20, 12),
                child: SectionHeader(
                  title: 'Recent Activities',
                  subtitle: 'Your latest CSE HUB updates',
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
              sliver: SliverList.separated(
                itemCount: appState.recentActivities.take(5).length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final activity = appState.recentActivities[index];
                  return Card(
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 6,
                      ),
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: activity.color.withValues(alpha: 0.16),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(activity.icon, color: activity.color),
                      ),
                      title: Text(
                        activity.title,
                        style: theme.textTheme.titleSmall,
                      ),
                      subtitle: Text(
                        activity.subtitle,
                        style: theme.textTheme.bodySmall,
                      ),
                      trailing: Text(
                        activity.timestamp,
                        style: theme.textTheme.bodySmall,
                      ),
                      onTap: () {
                        if (activity.targetEventId != null) {
                          Navigator.of(context).pushNamed(
                            AppRoutes.eventDetails,
                            arguments: activity.targetEventId,
                          );
                        } else if (activity.targetClubId != null) {
                          Navigator.of(context).pushNamed(
                            AppRoutes.clubDetails,
                            arguments: activity.targetClubId,
                          );
                        }
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(right: 8),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.11),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: Colors.white.withValues(alpha: 0.78),
                fontSize: 11,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RoleActionBanner extends StatelessWidget {
  const _RoleActionBanner({
    required this.account,
    required this.pendingApprovals,
    required this.pendingInvites,
    required this.managedClubName,
    required this.onPrimaryAction,
  });

  final GovernanceAccount account;
  final int pendingApprovals;
  final int pendingInvites;
  final String? managedClubName;
  final VoidCallback onPrimaryAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isSuper = account.role.isSuperAdmin;
    final isClubRole =
        account.role.isClubAdmin || account.role == UserRole.clubExecutive;

    final Color accent = isSuper
        ? AppColors.accentPurple
        : isClubRole
            ? AppColors.accentCyan
            : AppColors.electricBlue;

    final String buttonLabel = isSuper
        ? 'Super Admin ($pendingApprovals)'
        : isClubRole
            ? 'Manage ${managedClubName ?? 'Club'}'
            : pendingInvites > 0
                ? 'Teams ($pendingInvites Invite)'
                : 'Team Hub';

    return Card(
      color: accent.withValues(alpha: 0.13),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isSuper
                    ? Icons.admin_panel_settings_rounded
                    : isClubRole
                        ? Icons.dashboard_customize_rounded
                        : Icons.groups_3_rounded,
                color: accent,
                size: 21,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    account.role.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(color: accent),
                  ),
                  Text(
                    isSuper
                        ? 'Full access to all 7 clubs & central approvals'
                        : isClubRole
                            ? 'GS/AGS & Executive portal for ${managedClubName ?? 'your club'}'
                            : 'Form Hackathon, ICPC, CTF & Robotics teams',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: accent,
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              onPressed: onPrimaryAction,
              child: Text(buttonLabel, style: const TextStyle(fontSize: 12.5)),
            ),
          ],
        ),
      ),
    );
  }
}
