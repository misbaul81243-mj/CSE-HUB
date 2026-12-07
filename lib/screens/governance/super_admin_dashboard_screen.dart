import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/club_avatar.dart';
import '../../core/widgets/role_switcher_sheet.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/governance_models.dart';
import '../../state/app_scope.dart';

/// Level 1 Central Administration Command Center.
/// Accessible ONLY to the 2 Protected Super Admins:
/// 1. App Creator (System Super Admin)
/// 2. Department Chairman (Institutional Super Admin)
class SuperAdminDashboardScreen extends StatelessWidget {
  const SuperAdminDashboardScreen({super.key});

  void _openDeptAnnouncementSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final summaryCtrl = TextEditingController();
    final detailsCtrl = TextEditingController();
    String category = 'Academic';
    bool isUrgent = false;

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
                      'Publish Department Announcement',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Announcement Title',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().length < 5) ? 'Enter a title' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: summaryCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Short Summary',
                      ),
                      validator: (v) => (v == null || v.trim().length < 8)
                          ? 'Enter a short summary'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: detailsCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Full Details',
                        alignLabelWithHint: true,
                      ),
                      validator: (v) => (v == null || v.trim().length < 10)
                          ? 'Provide complete details'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: ['Academic', 'Research', 'Governance', 'Facility']
                          .map(
                            (c) => ChoiceChip(
                              label: Text(c),
                              selected: category == c,
                              onSelected: (_) =>
                                  setModalState(() => category = c),
                            ),
                          )
                          .toList(),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Mark as Urgent Department Notice'),
                      value: isUrgent,
                      onChanged: (val) => setModalState(() => isUrgent = val),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final err = AppScope.read(context)
                              .publishDepartmentAnnouncement(
                            title: titleCtrl.text,
                            summary: summaryCtrl.text,
                            details: detailsCtrl.text,
                            category: category,
                            isUrgent: isUrgent,
                          );
                          Navigator.of(sheetContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                err ?? 'Department announcement published to all students!',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.campaign_rounded),
                        label: const Text('Publish to Entire CSE Dept.'),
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

  void _openApprovalReviewDialog(
    BuildContext context,
    CentralApprovalRequest request,
  ) {
    final commentCtrl = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text('Review: ${request.category}'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                request.title,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 6),
              Text(request.summary, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 14),
              TextField(
                controller: commentCtrl,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Reviewer Comment / Reason',
                  hintText: 'Optional note or revision instructions...',
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () {
                AppScope.read(context).reviewCentralApproval(
                  requestId: request.id,
                  decision: ApprovalStatus.rejected,
                  comment: commentCtrl.text,
                );
                Navigator.of(dialogContext).pop();
              },
              child: const Text(
                'Reject',
                style: TextStyle(color: AppColors.danger),
              ),
            ),
            TextButton(
              onPressed: () {
                AppScope.read(context).reviewCentralApproval(
                  requestId: request.id,
                  decision: ApprovalStatus.needsRevision,
                  comment: commentCtrl.text,
                );
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Revision'),
            ),
            FilledButton(
              onPressed: () {
                AppScope.read(context).reviewCentralApproval(
                  requestId: request.id,
                  decision: ApprovalStatus.approved,
                  comment: commentCtrl.text,
                );
                Navigator.of(dialogContext).pop();
              },
              child: const Text('Approve'),
            ),
          ],
        );
      },
    );
  }

  void _openHandoverSheet(
    BuildContext context, {
    required String clubId,
    required String clubName,
    required bool isGS,
  }) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final idCtrl = TextEditingController();
    final tenureCtrl = TextEditingController(text: '2026–2027 Committee');
    final reasonCtrl = TextEditingController();

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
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
                  'Appoint / Handover ${isGS ? 'GS' : 'AGS'} — $clubName',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 6),
                Text(
                  'Outgoing ${isGS ? 'GS' : 'AGS'} will be archived automatically as a Former Leader (Alumni), preserving all club history.',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: nameCtrl,
                  decoration: InputDecoration(
                    labelText: 'New ${isGS ? 'GS' : 'AGS'} Full Name',
                  ),
                  validator: (v) =>
                      (v == null || v.trim().length < 3) ? 'Enter full name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: idCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Student ID (e.g. CSE-2104088)',
                  ),
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? 'Enter student ID'
                      : null,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: tenureCtrl,
                  decoration: const InputDecoration(labelText: 'Committee Tenure'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: reasonCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Handover Note / Reason',
                    hintText: 'e.g. Annual CSE Committee Election 2026',
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      final err = AppScope.read(context).handoverClubLeader(
                        clubId: clubId,
                        isGS: isGS,
                        newLeaderName: nameCtrl.text,
                        newLeaderStudentId: idCtrl.text,
                        tenure: tenureCtrl.text,
                        reason: reasonCtrl.text,
                      );
                      Navigator.of(sheetContext).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            err ?? 'Committee handover completed & logged!',
                          ),
                        ),
                      );
                    },
                    icon: const Icon(Icons.swap_horiz_rounded),
                    label: const Text('Confirm Appointment & Handover'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final theme = Theme.of(context);

    // Enforced RBAC Guard!
    if (!appState.isSuperAdmin) {
      return Scaffold(
        appBar: AppBar(title: const Text('Central Administration')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.lock_outline_rounded,
                  size: 56,
                  color: AppColors.danger,
                ),
                const SizedBox(height: 14),
                Text(
                  'Super Admin Access Required',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Only the App Creator (System Super Admin) and Department Chairman (Institutional Super Admin) can access Level 1 Central Administration.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => showRoleSwitcherSheet(context),
                  icon: const Icon(Icons.switch_account_rounded),
                  label: const Text('Switch to Super Admin Role'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return DefaultTabController(
      length: 4,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Central Super Admin'),
          actions: [
            IconButton(
              tooltip: 'Switch Role',
              onPressed: () => showRoleSwitcherSheet(context),
              icon: const Icon(Icons.switch_account_rounded),
            ),
          ],
          bottom: const TabBar(
            isScrollable: true,
            tabAlignment: TabAlignment.start,
            tabs: [
              Tab(text: 'Overview & Clubs'),
              Tab(text: 'Approvals'),
              Tab(text: 'GS & AGS (14)'),
              Tab(text: 'Audit Log'),
            ],
          ),
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _openDeptAnnouncementSheet(context),
          icon: const Icon(Icons.campaign_rounded),
          label: const Text('Dept. Notice'),
        ),
        body: TabBarView(
          children: [
            // TAB 1: KPIs + Protected Super Admin Pair + 7-Club 1-Tap Switcher
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: AppColors.heroGradient,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const StatusBadge(
                            label: 'LEVEL 1 · PROTECTED SUPER ADMIN',
                            color: AppColors.neonCyan,
                          ),
                          const Spacer(),
                          const Icon(
                            Icons.verified_user_rounded,
                            color: AppColors.neonCyan,
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        appState.activeAccount.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${appState.activeAccount.role.label} · Full oversight over all 7 CSE clubs & 14 club administrators.',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.82),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Department KPI Grid
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 1.85,
                  children: [
                    _KpiTile(
                      label: 'Active Clubs',
                      value: '${appState.clubs.length}',
                      color: AppColors.electricBlue,
                      icon: Icons.groups_rounded,
                    ),
                    const _KpiTile(
                      label: 'Club Admins (GS/AGS)',
                      value: '14',
                      color: AppColors.accentCyan,
                      icon: Icons.admin_panel_settings_rounded,
                    ),
                    _KpiTile(
                      label: 'Pending Approvals',
                      value: '${appState.pendingApprovalCount}',
                      color: AppColors.warning,
                      icon: Icons.pending_actions_rounded,
                    ),
                    _KpiTile(
                      label: 'Active Teams',
                      value: '${appState.activeTeamsCount}',
                      color: AppColors.accentPurple,
                      icon: Icons.groups_3_rounded,
                    ),
                    _KpiTile(
                      label: 'Upcoming Events',
                      value: '${appState.upcomingEvents.length}',
                      color: AppColors.success,
                      icon: Icons.event_available_rounded,
                    ),
                    _KpiTile(
                      label: 'Club Executives',
                      value: '${appState.totalExecutivesCount}',
                      color: const Color(0xFFEC4899),
                      icon: Icons.workspace_premium_rounded,
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Dual Protected Super Admins Info Card
                Text(
                  'Central Super Administration (2 Protected Accounts)',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(height: 8),
                ...appState.governanceAccounts
                    .where((a) => a.role.isSuperAdmin)
                    .map(
                      (admin) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Card(
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: AppColors.accentPurple
                                  .withValues(alpha: 0.2),
                              child: const Icon(
                                Icons.shield_rounded,
                                color: AppColors.accentPurple,
                              ),
                            ),
                            title: Text(admin.name,
                                style: theme.textTheme.titleSmall),
                            subtitle: Text(admin.role.label),
                            trailing: const StatusBadge(
                              label: 'Protected',
                              color: AppColors.accentCyan,
                              icon: Icons.lock_rounded,
                            ),
                          ),
                        ),
                      ),
                    ),
                const SizedBox(height: 18),

                // 1-Tap 7-Club Workspace Switcher
                Text(
                  '1-Tap Club Management Switcher (All 7 Clubs)',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  'Open any club’s GS/AGS dashboard immediately without logging out.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                ...appState.clubs.map((club) {
                  final leader = appState.getLeadershipForClub(club.id);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        leading: ClubAvatar(
                          icon: club.icon,
                          primaryColor: club.primaryColor,
                          secondaryColor: club.secondaryColor,
                          size: 46,
                          iconSize: 22,
                        ),
                        title: Text(club.name, style: theme.textTheme.titleSmall),
                        subtitle: Text(
                          'GS: ${leader.gsName} · AGS: ${leader.agsName}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: FilledButton.tonal(
                          onPressed: () {
                            Navigator.of(context).pushNamed(
                              AppRoutes.clubAdminDashboard,
                              arguments: club.id,
                            );
                          },
                          child: const Text('Manage'),
                        ),
                      ),
                    ),
                  );
                }),
              ],
            ),

            // TAB 2: Central Approvals Queue
            ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
              itemCount: appState.approvalRequests.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final req = appState.approvalRequests[index];
                final statusColor = switch (req.status) {
                  ApprovalStatus.pending => AppColors.warning,
                  ApprovalStatus.approved => AppColors.success,
                  ApprovalStatus.rejected => AppColors.danger,
                  ApprovalStatus.needsRevision => AppColors.accentCyan,
                };
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            StatusBadge(
                              label: req.category,
                              color: AppColors.electricBlue,
                            ),
                            const SizedBox(width: 8),
                            StatusBadge(
                              label: req.status.label,
                              color: statusColor,
                              filled: req.status == ApprovalStatus.pending,
                            ),
                            const Spacer(),
                            Text(req.submittedAt,
                                style: theme.textTheme.bodySmall),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(req.title, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        Text(req.summary, style: theme.textTheme.bodyMedium),
                        const SizedBox(height: 8),
                        Text(
                          'Submitted by: ${req.submittedBy}',
                          style: theme.textTheme.bodySmall,
                        ),
                        if (req.reviewComment != null &&
                            req.reviewComment!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: statusColor.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              '${req.reviewerName ?? 'Reviewer'}: "${req.reviewComment}"',
                              style: theme.textTheme.bodySmall,
                            ),
                          ),
                        ],
                        if (req.status == ApprovalStatus.pending ||
                            req.status == ApprovalStatus.needsRevision) ...[
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: () =>
                                  _openApprovalReviewDialog(context, req),
                              icon: const Icon(Icons.gavel_rounded),
                              label: const Text('Review & Decide'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),

            // TAB 3: GS & AGS Management + Committee Handover for all 7 Clubs
            ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
              itemCount: appState.clubs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, index) {
                final club = appState.clubs[index];
                final leader = appState.getLeadershipForClub(club.id);
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            ClubAvatar(
                              icon: club.icon,
                              primaryColor: club.primaryColor,
                              secondaryColor: club.secondaryColor,
                              size: 40,
                              iconSize: 20,
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(club.name,
                                      style: theme.textTheme.titleMedium),
                                  Text(leader.tenure,
                                      style: theme.textTheme.bodySmall),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 22),
                        _LeaderRow(
                          title: 'GS',
                          name: leader.gsName,
                          studentId: leader.gsStudentId,
                          isActive: leader.gsActive,
                          onHandover: () => _openHandoverSheet(
                            context,
                            clubId: club.id,
                            clubName: club.shortName,
                            isGS: true,
                          ),
                          onToggleSuspend: () {
                            appState.toggleClubAdminStatus(
                              clubId: club.id,
                              isGS: true,
                            );
                          },
                        ),
                        const SizedBox(height: 10),
                        _LeaderRow(
                          title: 'AGS',
                          name: leader.agsName,
                          studentId: leader.agsStudentId,
                          isActive: leader.agsActive,
                          onHandover: () => _openHandoverSheet(
                            context,
                            clubId: club.id,
                            clubName: club.shortName,
                            isGS: false,
                          ),
                          onToggleSuspend: () {
                            appState.toggleClubAdminStatus(
                              clubId: club.id,
                              isGS: false,
                            );
                          },
                        ),
                        if (leader.formerLeaders.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          Text(
                            'Alumni / Former Leaders: ${leader.formerLeaders.join(' · ')}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),

            // TAB 4: Immutable Department Audit Log
            ListView.separated(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
              itemCount: appState.auditLogs.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, index) {
                final log = appState.auditLogs[index];
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            StatusBadge(
                              label: log.clubName,
                              color: AppColors.accentCyan,
                            ),
                            const Spacer(),
                            Text(log.timestamp, style: theme.textTheme.bodySmall),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(log.action, style: theme.textTheme.titleSmall),
                        const SizedBox(height: 3),
                        Text(
                          'By ${log.actorName} (${log.actorRole})',
                          style: theme.textTheme.bodySmall,
                        ),
                        if (log.previousValue != null || log.newValue != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            '${log.previousValue != null ? '${log.previousValue} → ' : ''}${log.newValue ?? ''}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.secondary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                        if (log.reason != null) ...[
                          const SizedBox(height: 4),
                          Text(
                            'Reason: ${log.reason}',
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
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

class _KpiTile extends StatelessWidget {
  const _KpiTile({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  final String label;
  final String value;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: color),
                const Spacer(),
                Text(
                  value,
                  style: theme.textTheme.headlineSmall?.copyWith(color: color),
                ),
              ],
            ),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LeaderRow extends StatelessWidget {
  const _LeaderRow({
    required this.title,
    required this.name,
    required this.studentId,
    required this.isActive,
    required this.onHandover,
    required this.onToggleSuspend,
  });

  final String title;
  final String name;
  final String studentId;
  final bool isActive;
  final VoidCallback onHandover;
  final VoidCallback onToggleSuspend;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        StatusBadge(
          label: title,
          color: title == 'GS' ? AppColors.electricBlue : AppColors.accentCyan,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: theme.textTheme.titleSmall),
              Text(
                '$studentId · ${isActive ? 'Active' : 'Suspended'}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: isActive ? null : AppColors.danger,
                ),
              ),
            ],
          ),
        ),
        TextButton(
          onPressed: onHandover,
          child: const Text('Handover'),
        ),
        IconButton(
          tooltip: isActive ? 'Suspend' : 'Reactivate',
          onPressed: onToggleSuspend,
          icon: Icon(
            isActive ? Icons.pause_circle_outline : Icons.play_circle_outline,
            color: isActive ? AppColors.warning : AppColors.success,
          ),
        ),
      ],
    );
  }
}
