import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/club_avatar.dart';
import '../../core/widgets/event_poster_banner.dart';
import '../../core/widgets/info_chip.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/club_model.dart';
import '../../models/resource_model.dart';
import '../../state/app_scope.dart';

/// 7. Individual Club Details Screen — Full multi-tab hub for each of the 7 CSE clubs.
class ClubDetailsScreen extends StatelessWidget {
  const ClubDetailsScreen({super.key, required this.clubId});

  final String clubId;

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final club = appState.getClubById(clubId);

    if (club == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Club Details')),
        body: const Center(child: Text('Club not found.')),
      );
    }

    final isJoined = appState.isClubJoined(club.id);
    final isPending = appState.hasPendingClubApplication(club.id);
    final canManage = appState.canManageClub(club.id);
    final upcomingEvents = appState.upcomingEventsForClub(club.id);
    final pastEvents = appState.pastEventsForClub(club.id);
    final clubResources = appState.resourcesForClub(club);
    final theme = Theme.of(context);

    return DefaultTabController(
      length: 5,
      child: Scaffold(
        body: NestedScrollView(
          headerSliverBuilder: (context, innerBoxIsScrolled) {
            return [
              SliverAppBar(
                expandedHeight: 248,
                pinned: true,
                title: Text(club.name),
                actions: [
                  if (canManage)
                    IconButton(
                      tooltip: 'Manage Club (GS/AGS)',
                      onPressed: () {
                        Navigator.of(context).pushNamed(
                          AppRoutes.clubAdminDashboard,
                          arguments: club.id,
                        );
                      },
                      icon: const Icon(Icons.admin_panel_settings_rounded),
                    ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          club.primaryColor,
                          club.secondaryColor,
                          AppColors.navySurface,
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                    ),
                    child: SafeArea(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(20, 56, 20, 18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Row(
                              children: [
                                ClubAvatar(
                                  icon: club.icon,
                                  primaryColor: club.primaryColor,
                                  secondaryColor: club.secondaryColor,
                                  size: 62,
                                  iconSize: 32,
                                  borderRadius: 18,
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        club.name,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 21,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        'Advisor: ${club.facultyAdvisor}',
                                        style: TextStyle(
                                          color: Colors.white
                                              .withValues(alpha: 0.88),
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w500,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    '${club.memberCount + (isJoined ? 1 : 0)} Members · ${club.roomLocation}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color:
                                          Colors.white.withValues(alpha: 0.9),
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    backgroundColor: isJoined
                                        ? AppColors.success
                                        : Colors.white,
                                    foregroundColor: isJoined
                                        ? Colors.white
                                        : AppColors.navyDeep,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 8,
                                    ),
                                  ),
                                  onPressed: () {
                                    final msg = appState
                                        .toggleClubMembershipOrApply(club.id);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(content: Text(msg)),
                                    );
                                  },
                                  icon: Icon(
                                    isJoined
                                        ? Icons.check_rounded
                                        : isPending
                                            ? Icons.hourglass_top_rounded
                                            : Icons.add_rounded,
                                    size: 18,
                                  ),
                                  label: Text(
                                    isJoined
                                        ? 'Joined'
                                        : isPending
                                            ? 'Pending'
                                            : 'Apply',
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SliverPersistentHeader(
                pinned: true,
                delegate: _TabBarHeaderDelegate(
                  backgroundColor: theme.scaffoldBackgroundColor,
                  tabBar: TabBar(
                    isScrollable: true,
                    tabAlignment: TabAlignment.start,
                    indicatorColor: club.secondaryColor,
                    labelColor: theme.colorScheme.onSurface,
                    unselectedLabelColor: theme.colorScheme.onSurfaceVariant,
                    tabs: const [
                      Tab(text: 'Overview'),
                      Tab(text: 'Events'),
                      Tab(text: 'Notices'),
                      Tab(text: 'Members'),
                      Tab(text: 'Resources'),
                    ],
                  ),
                ),
              ),
            ];
          },
          body: TabBarView(
            children: [
              // 1. Overview: Description, Schedule, Activities, Achievements
              _ClubOverviewTab(club: club),

              // 2. Events: Upcoming & Past Events
              _ClubEventsTab(
                club: club,
                upcomingEvents: upcomingEvents,
                pastEvents: pastEvents,
              ),

              // 3. Club Announcements
              _ClubAnnouncementsTab(club: club),

              // 4. Club Members
              _ClubMembersTab(club: club),

              // 5. Club Learning Resources
              _ClubResourcesTab(resources: clubResources),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabBarHeaderDelegate extends SliverPersistentHeaderDelegate {
  const _TabBarHeaderDelegate({
    required this.tabBar,
    required this.backgroundColor,
  });

  final TabBar tabBar;
  final Color backgroundColor;

  @override
  double get minExtent => tabBar.preferredSize.height;

  @override
  double get maxExtent => tabBar.preferredSize.height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      color: backgroundColor,
      child: tabBar,
    );
  }

  @override
  bool shouldRebuild(covariant _TabBarHeaderDelegate oldDelegate) =>
      oldDelegate.backgroundColor != backgroundColor ||
      oldDelegate.tabBar != tabBar;
}

class _ClubOverviewTab extends StatelessWidget {
  const _ClubOverviewTab({required this.club});

  final ClubModel club;

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final leadership = appState.getLeadershipForClub(club.id);
    final canManage = appState.canManageClub(club.id);
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        // Club Governance Card (GS & AGS Leadership)
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text('Club Leadership', style: theme.textTheme.titleLarge),
                    const Spacer(),
                    StatusBadge(
                      label: leadership.tenure,
                      color: club.secondaryColor,
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                InfoChip(
                  icon: Icons.admin_panel_settings_rounded,
                  label:
                      'General Secretary (GS): ${leadership.gsName} (${leadership.gsStudentId})',
                ),
                const SizedBox(height: 6),
                InfoChip(
                  icon: Icons.manage_accounts_rounded,
                  label:
                      'Assistant GS (AGS): ${leadership.agsName} (${leadership.agsStudentId})',
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () {
                          Navigator.of(context)
                              .pushNamed(AppRoutes.teamFormation);
                        },
                        icon: const Icon(Icons.groups_3_rounded, size: 18),
                        label: const Text('Team Formation'),
                      ),
                    ),
                    if (canManage) ...[
                      const SizedBox(width: 10),
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.clubAdminDashboard,
                              arguments: club.id,
                            );
                          },
                          icon: const Icon(
                            Icons.dashboard_customize_rounded,
                            size: 18,
                          ),
                          label: const Text('Manage Club'),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('About ${club.name}', style: theme.textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(club.description, style: theme.textTheme.bodyLarge),
                const SizedBox(height: 14),
                const Divider(),
                const SizedBox(height: 10),
                InfoChip(
                  icon: Icons.schedule_rounded,
                  label: 'Schedule: ${club.meetingSchedule}',
                ),
                const SizedBox(height: 8),
                InfoChip(
                  icon: Icons.meeting_room_outlined,
                  label: 'Location: ${club.roomLocation}',
                ),
                const SizedBox(height: 8),
                InfoChip(
                  icon: Icons.school_outlined,
                  label: 'Faculty Advisor: ${club.facultyAdvisor}',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text('Core Club Activities', style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: club.activities.map((activity) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.check_circle_rounded,
                        size: 19,
                        color: club.secondaryColor,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(activity, style: theme.textTheme.bodyLarge),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text('Club Achievements', style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        ...club.achievements.map(
          (item) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                leading: Container(
                  padding: const EdgeInsets.all(9),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.emoji_events_rounded,
                    color: AppColors.warning,
                  ),
                ),
                title: Text(item, style: theme.textTheme.titleSmall),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ClubEventsTab extends StatelessWidget {
  const _ClubEventsTab({
    required this.club,
    required this.upcomingEvents,
    required this.pastEvents,
  });

  final ClubModel club;
  final List<dynamic> upcomingEvents;
  final List<dynamic> pastEvents;

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final theme = Theme.of(context);
    final upcoming = appState.upcomingEventsForClub(club.id);
    final past = appState.pastEventsForClub(club.id);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        Text('Upcoming Events (${upcoming.length})',
            style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        if (upcoming.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'No upcoming events scheduled yet. Stay tuned for club notices!',
                style: theme.textTheme.bodyMedium,
              ),
            ),
          )
        else
          ...upcoming.map((event) {
            final registered = appState.isEventRegistered(event.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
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
                        height: 124,
                        borderRadius: 0,
                        showRegisteredPill: true,
                        isRegistered: registered,
                      ),
                      Padding(
                        padding: const EdgeInsets.all(14),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  InfoChip(
                                    icon: Icons.calendar_today_rounded,
                                    label: '${event.date} · ${event.time}',
                                  ),
                                  const SizedBox(height: 5),
                                  InfoChip(
                                    icon: Icons.location_on_outlined,
                                    label: event.venue,
                                  ),
                                ],
                              ),
                            ),
                            FilledButton.tonal(
                              onPressed: () {
                                Navigator.of(context).pushNamed(
                                  AppRoutes.eventDetails,
                                  arguments: event.id,
                                );
                              },
                              child: Text(registered ? 'Ticket' : 'Details'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        const SizedBox(height: 14),
        Text('Past Events (${past.length})', style: theme.textTheme.titleLarge),
        const SizedBox(height: 10),
        ...past.map(
          (event) => Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                leading: ClubAvatar(
                  icon: event.posterIcon,
                  primaryColor: event.gradientStart,
                  secondaryColor: event.gradientEnd,
                  size: 46,
                  iconSize: 22,
                ),
                title: Text(event.title, style: theme.textTheme.titleMedium),
                subtitle: Text('${event.date} · ${event.registeredCount} attended'),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).pushNamed(
                    AppRoutes.eventDetails,
                    arguments: event.id,
                  );
                },
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ClubAnnouncementsTab extends StatelessWidget {
  const _ClubAnnouncementsTab({required this.club});

  final ClubModel club;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      itemCount: club.announcements.length,
      separatorBuilder: (_, _) => const SizedBox(height: 12),
      itemBuilder: (context, index) {
        final notice = club.announcements[index];
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    if (notice.isPinned)
                      StatusBadge(
                        label: 'Pinned',
                        color: club.primaryColor,
                        icon: Icons.push_pin_rounded,
                      )
                    else
                      StatusBadge(
                        label: 'Club Update',
                        color: club.secondaryColor,
                      ),
                    const Spacer(),
                    Text(notice.date, style: theme.textTheme.bodySmall),
                  ],
                ),
                const SizedBox(height: 10),
                Text(notice.title, style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(notice.message, style: theme.textTheme.bodyMedium),
                const SizedBox(height: 10),
                InfoChip(
                  icon: Icons.person_outline_rounded,
                  label: notice.postedBy,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ClubMembersTab extends StatelessWidget {
  const _ClubMembersTab({required this.club});

  final ClubModel club;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListView.separated(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      itemCount: club.members.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final member = club.members[index];
        return Card(
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            leading: CircleAvatar(
              radius: 23,
              backgroundColor: club.primaryColor.withValues(alpha: 0.2),
              child: Text(
                member.initials,
                style: TextStyle(
                  color: club.secondaryColor,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            title: Text(member.name, style: theme.textTheme.titleMedium),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 2),
                Text(
                  '${member.batch} · ${member.specialty}',
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
            trailing: StatusBadge(
              label: member.role,
              color: index == 0 ? club.primaryColor : club.secondaryColor,
            ),
          ),
        );
      },
    );
  }
}

class _ClubResourcesTab extends StatelessWidget {
  const _ClubResourcesTab({required this.resources});

  final List<ResourceModel> resources;

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      children: [
        ...resources.map((resource) {
          final bookmarked = appState.isResourceBookmarked(resource.id);
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: resource.accentColor.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(resource.icon, color: resource.accentColor),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                resource.title,
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 2),
                              Text(
                                '${resource.format} · ${resource.level} · ${resource.duration}',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: bookmarked ? 'Remove bookmark' : 'Bookmark',
                          onPressed: () {
                            appState.toggleResourceBookmark(resource.id);
                          },
                          icon: Icon(
                            bookmarked
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_outline_rounded,
                            color: bookmarked ? AppColors.accentCyan : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Text(resource.description, style: theme.textTheme.bodyMedium),
                  ],
                ),
              ),
            ),
          );
        }),
        const SizedBox(height: 6),
        OutlinedButton.icon(
          onPressed: () =>
              Navigator.of(context).pushNamed(AppRoutes.resources),
          icon: const Icon(Icons.menu_book_rounded),
          label: const Text('Browse Full CSE Resource Library'),
        ),
      ],
    );
  }
}
