import 'package:material_ui/material_ui.dart';

import '../../models/governance_models.dart';
import '../../state/app_scope.dart';
import '../theme/app_colors.dart';
import 'status_badge.dart';

/// Displays a clean bottom sheet allowing quick switching between all 4
/// governance hierarchy levels for live demonstration & testing.
void showRoleSwitcherSheet(
  BuildContext context, {
  VoidCallback? onRoleSelected,
}) {
  final appState = AppScope.read(context);
  final theme = Theme.of(context);

  Color roleColor(UserRole role) {
    return switch (role) {
      UserRole.superAdminCreator => AppColors.accentPurple,
      UserRole.superAdminChairman => AppColors.electricBlue,
      UserRole.clubGS => AppColors.accentCyan,
      UserRole.clubAGS => const Color(0xFF0EA5E9),
      UserRole.clubExecutive => AppColors.warning,
      UserRole.student => AppColors.success,
    };
  }

  showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (sheetContext) {
      final accounts = appState.governanceAccounts;
      final activeId = appState.activeAccount.id;

      return DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.72,
        maxChildSize: 0.9,
        minChildSize: 0.45,
        builder: (_, scrollController) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Switch CSE HUB Role Account',
                      style: theme.textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Test all 4 governance levels: 2 Protected Super Admins, 14 Club GS & AGS, Executives, and Students.',
                      style: theme.textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              Expanded(
                child: ListView.separated(
                  controller: scrollController,
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                  itemCount: accounts.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    final acc = accounts[index];
                    final selected = acc.id == activeId;
                    final color = roleColor(acc.role);
                    final clubName = acc.managedClubId != null
                        ? appState.getClubById(acc.managedClubId!)?.shortName
                        : null;

                    return Card(
                      color: selected
                          ? color.withValues(alpha: 0.14)
                          : theme.cardTheme.color,
                      child: ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: color.withValues(alpha: 0.2),
                          child: Text(
                            acc.initials,
                            style: TextStyle(
                              color: color,
                              fontWeight: FontWeight.w800,
                              fontSize: 13,
                            ),
                          ),
                        ),
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                acc.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleSmall,
                              ),
                            ),
                            if (acc.isProtected)
                              const Icon(
                                Icons.verified_user_rounded,
                                size: 16,
                                color: AppColors.accentCyan,
                              ),
                          ],
                        ),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Wrap(
                            spacing: 6,
                            runSpacing: 4,
                            children: [
                              StatusBadge(
                                label: clubName != null
                                    ? '${acc.role.label} · $clubName'
                                    : acc.role.label,
                                color: color,
                              ),
                              if (!acc.isActive)
                                const StatusBadge(
                                  label: 'Suspended',
                                  color: AppColors.danger,
                                ),
                            ],
                          ),
                        ),
                        trailing: selected
                            ? Icon(Icons.check_circle_rounded, color: color)
                            : const Icon(Icons.chevron_right_rounded),
                        onTap: () {
                          appState.switchActiveAccount(acc.id);
                          Navigator.of(sheetContext).pop();
                          onRoleSelected?.call();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                'Active role: ${acc.name} (${acc.role.label})',
                              ),
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      );
    },
  );
}
