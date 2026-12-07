import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/club_avatar.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/info_chip.dart';
import '../../core/widgets/status_badge.dart';
import '../../state/app_scope.dart';

/// 6. All Clubs Screen — Search, filter, join, and explore all 7 CSE clubs.
class AllClubsScreen extends StatefulWidget {
  const AllClubsScreen({super.key});

  @override
  State<AllClubsScreen> createState() => _AllClubsScreenState();
}

class _AllClubsScreenState extends State<AllClubsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _filter = 'All';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final theme = Theme.of(context);

    final filteredClubs = appState.clubs.where((club) {
      final isJoined = appState.isClubJoined(club.id);
      if (_filter == 'Joined' && !isJoined) return false;
      if (_filter == 'Discover' && isJoined) return false;

      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return club.name.toLowerCase().contains(q) ||
          club.tagline.toLowerCase().contains(q) ||
          club.description.toLowerCase().contains(q) ||
          club.activities.any((a) => a.toLowerCase().contains(q));
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('CSE Clubs'),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: StatusBadge(
                label: '${appState.student.joinedClubIds.length}/7 Joined',
                color: AppColors.accentCyan,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Search Bar & Filter Chips
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value.trim()),
                  decoration: InputDecoration(
                    hintText: 'Search clubs, topics, or activities...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () {
                              _searchController.clear();
                              setState(() => _query = '');
                            },
                          )
                        : null,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    for (final option in ['All', 'Joined', 'Discover']) ...[
                      ChoiceChip(
                        label: Text(option),
                        selected: _filter == option,
                        onSelected: (_) => setState(() => _filter = option),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ],
            ),
          ),

          // Clubs List
          Expanded(
            child: filteredClubs.isEmpty
                ? EmptyStateView(
                    icon: Icons.groups_outlined,
                    title: 'No Matching Clubs',
                    message:
                        'Try another search keyword or switch your club filter.',
                    actionLabel: 'Reset Filter',
                    onAction: () {
                      _searchController.clear();
                      setState(() {
                        _query = '';
                        _filter = 'All';
                      });
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: filteredClubs.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final club = filteredClubs[index];
                      final isJoined = appState.isClubJoined(club.id);
                      final isPending =
                          appState.hasPendingClubApplication(club.id);
                      final canManage = appState.canManageClub(club.id);
                      final leadership = appState.getLeadershipForClub(club.id);
                      final upcomingCount =
                          appState.upcomingEventsForClub(club.id).length;

                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.clubDetails,
                              arguments: club.id,
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    ClubAvatar(
                                      icon: club.icon,
                                      primaryColor: club.primaryColor,
                                      secondaryColor: club.secondaryColor,
                                      size: 56,
                                      iconSize: 28,
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            club.name,
                                            style: theme.textTheme.titleLarge,
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            club.tagline,
                                            style: theme.textTheme.bodyMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Wrap(
                                  spacing: 14,
                                  runSpacing: 6,
                                  children: [
                                    InfoChip(
                                      icon: Icons.people_outline_rounded,
                                      label:
                                          '${club.memberCount + (isJoined ? 1 : 0)} members',
                                    ),
                                    InfoChip(
                                      icon: Icons.event_note_rounded,
                                      label: '$upcomingCount upcoming event',
                                    ),
                                    InfoChip(
                                      icon: Icons.schedule_rounded,
                                      label: club.meetingSchedule,
                                    ),
                                    InfoChip(
                                      icon: Icons.verified_user_outlined,
                                      label:
                                          'GS: ${leadership.gsName} · AGS: ${leadership.agsName}',
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      child: OutlinedButton(
                                        onPressed: () {
                                          Navigator.of(context).pushNamed(
                                            AppRoutes.clubDetails,
                                            arguments: club.id,
                                          );
                                        },
                                        child: const Text('View Club Hub'),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    if (canManage) ...[
                                      FilledButton.icon(
                                        onPressed: () {
                                          Navigator.of(context).pushNamed(
                                            AppRoutes.clubAdminDashboard,
                                            arguments: club.id,
                                          );
                                        },
                                        icon: const Icon(
                                          Icons.admin_panel_settings_rounded,
                                          size: 17,
                                        ),
                                        label: const Text('Manage'),
                                      ),
                                    ] else
                                      FilledButton.tonalIcon(
                                        onPressed: () {
                                          final msg = appState
                                              .toggleClubMembershipOrApply(
                                            club.id,
                                          );
                                          ScaffoldMessenger.of(context)
                                              .showSnackBar(
                                            SnackBar(content: Text(msg)),
                                          );
                                        },
                                        icon: Icon(
                                          isJoined
                                              ? Icons.check_circle_rounded
                                              : isPending
                                                  ? Icons.hourglass_top_rounded
                                                  : Icons
                                                      .add_circle_outline_rounded,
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
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
