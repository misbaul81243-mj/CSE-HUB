import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/info_chip.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/team_formation_models.dart';
import '../../state/app_scope.dart';

/// Universal Dynamic Team & Squad Formation Hub.
///
/// Supports Hackathons (4-5), ICPC (3), CTF (2-4), Robotics (3-6),
/// Sports Squads (6-8), and Research Circles — with invitations, open team
/// join requests, anti-duplicate enforcement, leader transfer, cancellation,
/// and Club GS/AGS approval/locking.
class TeamFormationScreen extends StatelessWidget {
  const TeamFormationScreen({super.key});

  void _openCreateTeamSheet(BuildContext context, TeamCompetition comp) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final leaderRoleCtrl = TextEditingController(
      text: comp.suggestedRoles.isNotEmpty
          ? comp.suggestedRoles.first
          : 'Team Leader',
    );
    final lookingCtrl = TextEditingController(
      text: comp.suggestedRoles.skip(1).join(', '),
    );
    bool openForRequests = true;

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
              child: Form(
                key: formKey,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Create Team',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${comp.title} · Required size: ${comp.sizeRangeLabel}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: nameCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Team Name',
                        hintText: 'e.g. CSE_Quantum_Devs',
                      ),
                      validator: (v) => (v == null || v.trim().length < 3)
                          ? 'Enter a team name'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: leaderRoleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Your Role in Team',
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: lookingCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Looking For Roles (comma separated)',
                      ),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Open for solo student join requests'),
                      value: openForRequests,
                      onChanged: (v) =>
                          setModalState(() => openForRequests = v),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final looking = lookingCtrl.text
                              .split(',')
                              .map((e) => e.trim())
                              .where((e) => e.isNotEmpty)
                              .toList();
                          final err = AppScope.read(context).createDynamicTeam(
                            competitionId: comp.id,
                            teamName: nameCtrl.text,
                            leaderRoleTag: leaderRoleCtrl.text,
                            openForRequests: openForRequests,
                            lookingForRoles: looking,
                          );
                          Navigator.of(sheetContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                err ??
                                    'Team created! You are now the Team Leader.',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.group_add_rounded),
                        label: const Text('Create Team & Become Leader'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void _openInviteStudentSheet(BuildContext context, DynamicTeam team) {
    final appState = AppScope.read(context);
    final candidates = appState.studentDirectory
        .where((s) => !team.containsStudent(s.studentId))
        .toList();

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return ListView(
          shrinkWrap: true,
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          children: [
            Text(
              'Invite Teammate to ${team.teamName}',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              'Students already on another team in this event are automatically blocked.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
            const SizedBox(height: 12),
            ...candidates.map(
              (candidate) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(candidate.name),
                  subtitle: Text(
                    '${candidate.studentId} · ${candidate.batch} · ${candidate.roleTag}',
                  ),
                  trailing: FilledButton.tonal(
                    onPressed: () {
                      final err = appState.inviteStudentToTeam(
                        teamId: team.teamId,
                        invitee: candidate,
                        roleTag: candidate.roleTag,
                      );
                      Navigator.of(sheetContext).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            err ?? 'Invitation sent to ${candidate.name}!',
                          ),
                        ),
                      );
                    },
                    child: const Text('Invite'),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _openTransferLeaderDialog(BuildContext context, DynamicTeam team) {
    final others =
        team.members.where((m) => m.studentId != team.leaderStudentId).toList();
    if (others.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Add at least one more member to transfer leadership.'),
        ),
      );
      return;
    }

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Transfer Team Leadership'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: others
                .map(
                  (m) => ListTile(
                    title: Text(m.name),
                    subtitle: Text('${m.studentId} · ${m.roleTag}'),
                    onTap: () {
                      final err =
                          AppScope.read(context).transferTeamLeadership(
                        teamId: team.teamId,
                        newLeaderStudentId: m.studentId,
                      );
                      Navigator.of(dialogContext).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            err ?? 'Leadership transferred to ${m.name}!',
                          ),
                        ),
                      );
                    },
                  ),
                )
                .toList(),
          ),
        );
      },
    );
  }

  void _openCancelTeamDialog(BuildContext context, DynamicTeam team) {
    final reasonCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Cancel ${team.teamName}?'),
          content: TextField(
            controller: reasonCtrl,
            maxLines: 2,
            decoration: const InputDecoration(
              labelText: 'Cancellation Reason (Required)',
              hintText: 'e.g. Schedule conflict with lab exam',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Keep Team'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
              onPressed: () {
                final err = AppScope.read(context).cancelTeam(
                  teamId: team.teamId,
                  reason: reasonCtrl.text,
                );
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(err ?? 'Team cancelled and logged.'),
                  ),
                );
              },
              child: const Text('Cancel Team'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final theme = Theme.of(context);
    final myStudentId = appState.student.studentId;
    final myTeams = appState.dynamicTeams
        .where((t) => t.containsStudent(myStudentId))
        .toList();
    final myInvites = appState.pendingInvitationsForCurrentUser();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Dynamic Team Formation'),
          bottom: TabBar(
            tabs: [
              const Tab(text: 'Competitions'),
              Tab(text: 'My Teams (${myTeams.length})'),
              Tab(text: 'Invites (${myInvites.length})'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: All Team Competitions + Browse Open Teams ("Find Teammates")
            ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              itemCount: appState.teamCompetitions.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final comp = appState.teamCompetitions[index];
                final teams = appState
                    .teamsForCompetition(comp.id)
                    .where((t) => t.approvalStatus != TeamApprovalStatus.cancelled)
                    .toList();
                final openTeams = teams
                    .where(
                      (t) =>
                          t.isOpenForRequests &&
                          !t.isLocked &&
                          t.members.length < comp.maxTeamSize &&
                          !t.containsStudent(myStudentId),
                    )
                    .toList();
                final alreadyInTeam =
                    appState.isStudentInCompetitionTeam(comp.id, myStudentId);

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            StatusBadge(
                              label: comp.preset.label,
                              color: AppColors.accentPurple,
                            ),
                            const SizedBox(width: 8),
                            StatusBadge(
                              label: comp.sizeRangeLabel,
                              color: AppColors.accentCyan,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(comp.title, style: theme.textTheme.titleLarge),
                        const SizedBox(height: 4),
                        Text(comp.description, style: theme.textTheme.bodyMedium),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 14,
                          runSpacing: 6,
                          children: [
                            InfoChip(
                              icon: Icons.groups_outlined,
                              label: comp.clubName,
                            ),
                            InfoChip(
                              icon: Icons.timer_outlined,
                              label: 'Formation by ${comp.teamFormationDeadline}',
                            ),
                            InfoChip(
                              icon: Icons.workspaces_outline,
                              label: '${teams.length} active teams',
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: alreadyInTeam || comp.isLocked
                                ? null
                                : () => _openCreateTeamSheet(context, comp),
                            icon: const Icon(Icons.group_add_rounded),
                            label: Text(
                              alreadyInTeam
                                  ? 'Already in a Team for This Event'
                                  : 'Create New Team (${comp.sizeRangeLabel})',
                            ),
                          ),
                        ),
                        if (openTeams.isNotEmpty && !alreadyInTeam) ...[
                          const Divider(height: 24),
                          Text(
                            'Open Teams Looking for Teammates',
                            style: theme.textTheme.titleSmall,
                          ),
                          const SizedBox(height: 8),
                          ...openTeams.map(
                            (openTeam) => Container(
                              margin: const EdgeInsets.only(bottom: 8),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.surfaceContainer,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${openTeam.teamName} (${openTeam.members.length}/${comp.maxTeamSize})',
                                          style: theme.textTheme.titleSmall,
                                        ),
                                        Text(
                                          openTeam.lookingForRoles.isEmpty
                                              ? 'Leader: ${openTeam.leader.name}'
                                              : 'Needs: ${openTeam.lookingForRoles.join(', ')}',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  OutlinedButton(
                                    onPressed: () {
                                      final err =
                                          appState.requestToJoinOpenTeam(
                                        teamId: openTeam.teamId,
                                        roleTag: openTeam.lookingForRoles.isNotEmpty
                                            ? openTeam.lookingForRoles.first
                                            : 'Developer',
                                      );
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            err ??
                                                'Join request sent to ${openTeam.teamName}!',
                                          ),
                                        ),
                                      );
                                    },
                                    child: const Text('Request'),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),

            // TAB 2: My Teams (Leader controls, Roster, Invite, Transfer, Cancel, Submit)
            myTeams.isEmpty
                ? const EmptyStateView(
                    icon: Icons.groups_3_outlined,
                    title: 'No Teams Joined Yet',
                    message:
                        'Create a team from the Competitions tab or accept an invitation to see your squads here.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                    itemCount: myTeams.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final team = myTeams[index];
                      final comp =
                          appState.getCompetitionById(team.competitionId);
                      final isLeader = team.leaderStudentId == myStudentId;
                      final joinRequests =
                          appState.pendingJoinRequestsForTeam(team.teamId);

                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(team.teamName,
                                            style: theme.textTheme.titleLarge),
                                        Text(
                                          '${team.teamId} · ${comp?.title ?? ''}',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusBadge(
                                    label: team.isLocked
                                        ? '${team.approvalStatus.label} · Locked'
                                        : team.approvalStatus.label,
                                    color: team.approvalStatus ==
                                            TeamApprovalStatus.approved
                                        ? AppColors.success
                                        : team.approvalStatus ==
                                                TeamApprovalStatus.cancelled
                                            ? AppColors.danger
                                            : AppColors.warning,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Roster (${team.members.length}/${comp?.maxTeamSize ?? 5} · Min ${comp?.minTeamSize ?? 1})',
                                style: theme.textTheme.titleSmall,
                              ),
                              const SizedBox(height: 8),
                              ...team.members.map(
                                (m) => ListTile(
                                  dense: true,
                                  contentPadding: EdgeInsets.zero,
                                  leading: CircleAvatar(
                                    radius: 16,
                                    child: Text(m.name[0]),
                                  ),
                                  title: Text(
                                    m.studentId == team.leaderStudentId
                                        ? '${m.name} (Leader)'
                                        : m.name,
                                    style: theme.textTheme.titleSmall,
                                  ),
                                  subtitle: Text(
                                    '${m.studentId} · ${m.roleTag}',
                                  ),
                                  trailing: isLeader &&
                                          !team.isLocked &&
                                          m.studentId != team.leaderStudentId
                                      ? IconButton(
                                          tooltip: 'Remove member',
                                          onPressed: () {
                                            appState.removeMemberFromTeam(
                                              teamId: team.teamId,
                                              memberStudentId: m.studentId,
                                            );
                                          },
                                          icon: const Icon(
                                            Icons.remove_circle_outline,
                                            color: AppColors.danger,
                                            size: 20,
                                          ),
                                        )
                                      : null,
                                ),
                              ),
                              if (joinRequests.isNotEmpty && isLeader) ...[
                                const Divider(),
                                Text(
                                  'Incoming Join Requests (${joinRequests.length})',
                                  style: theme.textTheme.titleSmall,
                                ),
                                ...joinRequests.map(
                                  (req) => ListTile(
                                    dense: true,
                                    contentPadding: EdgeInsets.zero,
                                    title: Text(req.invitedStudentName),
                                    subtitle: Text('Role: ${req.roleTag}'),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        IconButton(
                                          onPressed: () =>
                                              appState.respondToInvitation(
                                            invitationId: req.id,
                                            accept: true,
                                          ),
                                          icon: const Icon(
                                            Icons.check_circle_rounded,
                                            color: AppColors.success,
                                          ),
                                        ),
                                        IconButton(
                                          onPressed: () =>
                                              appState.respondToInvitation(
                                            invitationId: req.id,
                                            accept: false,
                                          ),
                                          icon: const Icon(
                                            Icons.cancel_rounded,
                                            color: AppColors.danger,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                              if (isLeader && !team.isLocked) ...[
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    FilledButton.tonalIcon(
                                      onPressed: () =>
                                          _openInviteStudentSheet(context, team),
                                      icon: const Icon(Icons.person_add_rounded,
                                          size: 17),
                                      label: const Text('Invite'),
                                    ),
                                    FilledButton(
                                      onPressed: () {
                                        final err = appState
                                            .submitTeamForApproval(team.teamId);
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              err ??
                                                  'Team submitted to Club GS/AGS for approval!',
                                            ),
                                          ),
                                        );
                                      },
                                      child: const Text('Submit to GS/AGS'),
                                    ),
                                    OutlinedButton(
                                      onPressed: () =>
                                          _openTransferLeaderDialog(
                                              context, team),
                                      child: const Text('Transfer Leader'),
                                    ),
                                    OutlinedButton(
                                      onPressed: () =>
                                          _openCancelTeamDialog(context, team),
                                      child: const Text(
                                        'Cancel Team',
                                        style:
                                            TextStyle(color: AppColors.danger),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),

            // TAB 3: Pending Team Invitations Inbox (Accept / Reject)
            myInvites.isEmpty
                ? const EmptyStateView(
                    icon: Icons.mark_email_read_outlined,
                    title: 'No Pending Team Invitations',
                    message:
                        'When a Team Leader invites you to a hackathon, ICPC, CTF, or robotics squad, you can accept or reject it here.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                    itemCount: myInvites.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final inv = myInvites[index];
                      final comp =
                          appState.getCompetitionById(inv.competitionId);
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              StatusBadge(
                                label: comp?.preset.label ?? 'Team Invite',
                                color: AppColors.accentCyan,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'Join "${inv.teamName}" (${inv.teamId})',
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Competition: ${comp?.title ?? inv.competitionId}\nInvited by ${inv.invitedByName} · Suggested role: ${inv.roleTag}',
                                style: theme.textTheme.bodyMedium,
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: () {
                                        appState.respondToInvitation(
                                          invitationId: inv.id,
                                          accept: false,
                                        );
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content:
                                                Text('Invitation declined.'),
                                          ),
                                        );
                                      },
                                      child: const Text('Reject'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: FilledButton(
                                      onPressed: () {
                                        final err =
                                            appState.respondToInvitation(
                                          invitationId: inv.id,
                                          accept: true,
                                        );
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          SnackBar(
                                            content: Text(
                                              err ??
                                                  'Joined ${inv.teamName}!',
                                            ),
                                          ),
                                        );
                                      },
                                      child: const Text('Accept Invite'),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }
}
