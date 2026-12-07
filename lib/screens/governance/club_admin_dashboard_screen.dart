import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/club_avatar.dart';
import '../../core/widgets/role_switcher_sheet.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/governance_models.dart';
import '../../models/team_formation_models.dart';
import '../../state/app_scope.dart';

/// Level 2 & 3 Club Management Dashboard for GS, AGS, Executives, and Super Admins.
/// Strictly enforces club isolation so a club's GS/AGS cannot access another club.
class ClubAdminDashboardScreen extends StatelessWidget {
  const ClubAdminDashboardScreen({super.key, required this.clubId});

  final String clubId;

  void _openPublishNoticeSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    bool pinned = true;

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
                      'Publish Club Notice',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(labelText: 'Notice Title'),
                      validator: (v) =>
                          (v == null || v.trim().length < 4) ? 'Enter a title' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: bodyCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Announcement Details',
                        alignLabelWithHint: true,
                      ),
                      validator: (v) => (v == null || v.trim().length < 8)
                          ? 'Enter announcement details'
                          : null,
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Pin / Mark Urgent Notice'),
                      value: pinned,
                      onChanged: (v) => setModalState(() => pinned = v),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final err = AppScope.read(context).publishClubNotice(
                            clubId: clubId,
                            title: titleCtrl.text,
                            message: bodyCtrl.text,
                            isPinned: pinned,
                          );
                          Navigator.of(sheetContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(err ?? 'Club notice published!'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.campaign_rounded),
                        label: const Text('Publish Notice'),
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

  void _openSubmitProposalSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final summaryCtrl = TextEditingController();
    String category = 'Hackathon Proposal';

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
                      'Submit Proposal to Super Admins',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Sent to App Creator & Dept. Chairman for central approval.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        'Hackathon Proposal',
                        'Major Event',
                        'Budget Request',
                        'Dept. Notice',
                      ]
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
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: titleCtrl,
                      decoration:
                          const InputDecoration(labelText: 'Proposal Title'),
                      validator: (v) =>
                          (v == null || v.trim().length < 5) ? 'Enter a title' : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: summaryCtrl,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Proposal Details / Budget / Venue Needs',
                        alignLabelWithHint: true,
                      ),
                      validator: (v) => (v == null || v.trim().length < 10)
                          ? 'Describe the request clearly'
                          : null,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final err =
                              AppScope.read(context).submitCentralProposal(
                            clubId: clubId,
                            category: category,
                            title: titleCtrl.text,
                            summary: summaryCtrl.text,
                          );
                          Navigator.of(sheetContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                err ?? 'Proposal submitted to Central Super Admins!',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.send_rounded),
                        label: const Text('Submit for Central Approval'),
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

  void _openAddMemberSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final nameCtrl = TextEditingController();
    final idCtrl = TextEditingController();
    final batchCtrl = TextEditingController(text: 'Batch 23');
    final roleCtrl = TextEditingController(text: 'Active Member');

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
                  'Include Member Directly',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Student Name'),
                  validator: (v) =>
                      (v == null || v.trim().length < 3) ? 'Enter name' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: idCtrl,
                  decoration:
                      const InputDecoration(labelText: 'Student ID (CSE-...)'),
                  validator: (v) => (v == null || v.trim().length < 5)
                      ? 'Enter valid student ID'
                      : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: batchCtrl,
                        decoration: const InputDecoration(labelText: 'Batch'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextField(
                        controller: roleCtrl,
                        decoration: const InputDecoration(labelText: 'Role Title'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      final err = AppScope.read(context).addMemberDirectly(
                        clubId: clubId,
                        studentName: nameCtrl.text,
                        studentId: idCtrl.text,
                        batch: batchCtrl.text,
                        roleTitle: roleCtrl.text,
                      );
                      Navigator.of(sheetContext).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(err ?? 'Student included in club!'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.person_add_rounded),
                    label: const Text('Add Member to Club'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openExecutivePermissionSheet(
    BuildContext context,
    ClubMembershipRecord member,
  ) {
    bool isExec = member.isExecutive;
    final perms = Set<ClubPermission>.from(member.executivePermissions);

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(22, 4, 22, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Executive Role — ${member.studentName}',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Assign as Club Executive Member'),
                    value: isExec,
                    onChanged: (v) => setModalState(() => isExec = v),
                  ),
                  if (isExec) ...[
                    const SizedBox(height: 8),
                    Text(
                      'Select Configurable Permissions:',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    ...ClubPermission.values.map(
                      (perm) => CheckboxListTile(
                        contentPadding: EdgeInsets.zero,
                        value: perms.contains(perm),
                        secondary: Icon(perm.icon, size: 20),
                        title: Text(perm.label),
                        onChanged: (checked) {
                          setModalState(() {
                            if (checked == true) {
                              perms.add(perm);
                            } else {
                              perms.remove(perm);
                            }
                          });
                        },
                      ),
                    ),
                  ],
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: () {
                        final err = AppScope.read(context)
                            .configureExecutivePermissions(
                          recordId: member.id,
                          isExecutive: isExec,
                          permissions: perms,
                        );
                        Navigator.of(sheetContext).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content:
                                Text(err ?? 'Executive permissions updated!'),
                          ),
                        );
                      },
                      child: const Text('Save Permissions'),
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

  void _openCreateClassSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final instructorCtrl = TextEditingController(
      text: AppScope.read(context).activeAccount.name,
    );
    final scheduleCtrl = TextEditingController(text: 'Thursday · 4:00 PM');
    final venueCtrl = TextEditingController(text: 'CSE Lab 302');
    final materialCtrl = TextEditingController();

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
                  'Schedule Club Class / Workshop',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: titleCtrl,
                  decoration: const InputDecoration(labelText: 'Class Title'),
                  validator: (v) =>
                      (v == null || v.trim().length < 4) ? 'Enter title' : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: instructorCtrl,
                  decoration: const InputDecoration(labelText: 'Instructor'),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: scheduleCtrl,
                        decoration:
                            const InputDecoration(labelText: 'Schedule'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: venueCtrl,
                        decoration: const InputDecoration(labelText: 'Venue'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: materialCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Learning Materials / Slide Link Note',
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      if (!(formKey.currentState?.validate() ?? false)) return;
                      final err = AppScope.read(context).createClubClass(
                        clubId: clubId,
                        title: titleCtrl.text,
                        instructor: instructorCtrl.text,
                        schedule: scheduleCtrl.text,
                        venue: venueCtrl.text,
                        materialNote: materialCtrl.text.isEmpty
                            ? 'Lab sheets shared during session'
                            : materialCtrl.text,
                      );
                      Navigator.of(sheetContext).pop();
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(err ?? 'Class session scheduled!'),
                        ),
                      );
                    },
                    icon: const Icon(Icons.school_rounded),
                    label: const Text('Create Class Session'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openAttendanceSheet(BuildContext context, String classId) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (sheetContext) {
        return Builder(
          builder: (innerContext) {
            final appState = AppScope.of(innerContext);
            final session =
                appState.clubClasses.firstWhere((c) => c.id == classId);
            return Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Attendance — ${session.title}',
                    style: Theme.of(innerContext).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${session.attendedStudents.length} / ${session.registeredStudents.length} Present',
                    style: Theme.of(innerContext).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  ...session.registeredStudents.map(
                    (studentName) => CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: Text(studentName),
                      value: session.attendedStudents.contains(studentName),
                      onChanged: (_) {
                        appState.toggleClassAttendance(
                          classId: session.id,
                          studentName: studentName,
                        );
                      },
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

  void _openCreateEventOrContestSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final dateCtrl = TextEditingController(text: 'Dec 29, 2026');
    final timeCtrl = TextEditingController(text: '02:00 PM – 05:00 PM');
    final venueCtrl = TextEditingController(text: 'CSE Auditorium / Lab 302');
    final deadlineCtrl = TextEditingController(text: 'Dec 27, 2026');
    final limitCtrl = TextEditingController(text: '80');
    String category = 'Competition';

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
                      'Create Contest / Event',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: [
                        'Competition',
                        'Workshop',
                        'Hackathon',
                        'Olympiad',
                        'Seminar',
                      ]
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
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(labelText: 'Title'),
                      validator: (v) =>
                          (v == null || v.trim().length < 5) ? 'Enter title' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        labelText: 'Rules, Eligibility & Overview',
                      ),
                      validator: (v) => (v == null || v.trim().length < 8)
                          ? 'Enter description'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: dateCtrl,
                            decoration: const InputDecoration(labelText: 'Date'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: limitCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Seat Limit'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: venueCtrl,
                      decoration: const InputDecoration(labelText: 'Venue'),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final err = AppScope.read(context)
                              .createClubEventOrContest(
                            clubId: clubId,
                            title: titleCtrl.text,
                            category: category,
                            description: descCtrl.text,
                            date: dateCtrl.text,
                            time: timeCtrl.text,
                            venue: venueCtrl.text,
                            deadline: deadlineCtrl.text,
                            limit: int.tryParse(limitCtrl.text) ?? 80,
                            isWorkshop: category == 'Workshop',
                            highlights: ['Published by Club GS/AGS Dashboard'],
                          );
                          Navigator.of(sheetContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                err ?? '$category published to CSE HUB Events!',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.add_task_rounded),
                        label: const Text('Publish to Events Directory'),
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

  void _openCreateTeamCompetitionSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    TeamActivityPreset preset = TeamActivityPreset.hackathon;
    final titleCtrl = TextEditingController();
    final descCtrl = TextEditingController();
    final minCtrl = TextEditingController(text: '4');
    final maxCtrl = TextEditingController(text: '5');
    final deadlineCtrl = TextEditingController(text: 'Dec 26, 2026');
    final rolesCtrl = TextEditingController(
      text: 'Flutter / Mobile, Backend, AI / ML, UI/UX',
    );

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
                      'Create Dynamic Team Activity',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Pick a preset or customize exact Min & Max team size for any hackathon, ICPC, CTF, robotics, or sports squad.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: TeamActivityPreset.values.map((p) {
                        return ChoiceChip(
                          label: Text(p.label),
                          selected: preset == p,
                          onSelected: (_) {
                            setModalState(() {
                              preset = p;
                              minCtrl.text = '${p.defaultMin}';
                              maxCtrl.text = '${p.defaultMax}';
                            });
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: titleCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Competition / Activity Title',
                      ),
                      validator: (v) =>
                          (v == null || v.trim().length < 5) ? 'Enter title' : null,
                    ),
                    const SizedBox(height: 10),
                    TextFormField(
                      controller: descCtrl,
                      maxLines: 2,
                      decoration:
                          const InputDecoration(labelText: 'Overview & Rules'),
                      validator: (v) => (v == null || v.trim().length < 8)
                          ? 'Enter overview'
                          : null,
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: minCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Min Members'),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextField(
                            controller: maxCtrl,
                            keyboardType: TextInputType.number,
                            decoration:
                                const InputDecoration(labelText: 'Max Members'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: deadlineCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Team Formation Deadline',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: rolesCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Suggested Role Tags (comma separated)',
                      ),
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final roles = rolesCtrl.text
                              .split(',')
                              .map((e) => e.trim())
                              .where((e) => e.isNotEmpty)
                              .toList();
                          final err =
                              AppScope.read(context).createTeamCompetition(
                            clubId: clubId,
                            title: titleCtrl.text,
                            preset: preset,
                            description: descCtrl.text,
                            minTeamSize: int.tryParse(minCtrl.text) ?? 4,
                            maxTeamSize: int.tryParse(maxCtrl.text) ?? 5,
                            formationDeadline: deadlineCtrl.text,
                            registrationDeadline: deadlineCtrl.text,
                            eligibility: 'All active CSE students',
                            suggestedRoles: roles,
                          );
                          Navigator.of(sheetContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                err ??
                                    'Dynamic Team Activity created & open for student squads!',
                              ),
                            ),
                          );
                        },
                        icon: const Icon(Icons.groups_3_rounded),
                        label: const Text('Launch Team Formation'),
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

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final club = appState.getClubById(clubId);
    final theme = Theme.of(context);

    if (club == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Club Management')),
        body: const Center(child: Text('Club not found.')),
      );
    }

    // STRICT CLUB-ISOLATION RBAC GUARD!
    if (!appState.canManageClub(club.id)) {
      return Scaffold(
        appBar: AppBar(title: Text('${club.shortName} Admin')),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.security_rounded,
                  size: 56,
                  color: AppColors.danger,
                ),
                const SizedBox(height: 14),
                Text(
                  'Club Data Isolation Protected',
                  style: theme.textTheme.headlineSmall,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  'Your current account (${appState.activeAccount.name} · ${appState.activeAccount.role.label}) does not have administrative permissions for ${club.name}. Only ${club.shortName}\'s GS, AGS, assigned Executives, or the 2 Central Super Admins can manage this club.',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => showRoleSwitcherSheet(context),
                  icon: const Icon(Icons.switch_account_rounded),
                  label: const Text('Switch Authorized Role'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final leader = appState.getLeadershipForClub(club.id);
    final members = appState.membershipsForClub(club.id);
    final classes = appState.classesForClub(club.id);
    final clubEvents = appState.upcomingEventsForClub(club.id);
    final clubTeams = appState.teamsForClub(club.id);
    final clubProposals = appState.approvalsForClub(club.id);

    final canNotice = appState.hasPermission(club.id, ClubPermission.noticeManagement);
    final canMembers = appState.hasPermission(club.id, ClubPermission.memberCoordination);
    final canClasses =
        appState.hasPermission(club.id, ClubPermission.classWorkshopManagement);
    final canEvents =
        appState.hasPermission(club.id, ClubPermission.eventManagement) ||
            appState.hasPermission(club.id, ClubPermission.contestManagement);
    final canTeams = appState.hasPermission(club.id, ClubPermission.teamManagement);
    final canAssignExec = appState.isSuperAdmin ||
        (appState.activeAccount.role.isClubAdmin &&
            appState.activeAccount.managedClubId == club.id);

    return DefaultTabController(
      length: 6,
      child: Scaffold(
        appBar: AppBar(
          title: Text('${club.shortName} Control Hub'),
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
              Tab(text: 'Overview'),
              Tab(text: 'Notices'),
              Tab(text: 'Members'),
              Tab(text: 'Classes'),
              Tab(text: 'Contests'),
              Tab(text: 'Teams'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // TAB 1: Overview & Central Proposals
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [club.primaryColor, club.secondaryColor],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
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
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              club.name,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              'Acting as: ${appState.activeAccount.role.label}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              'GS: ${leader.gsName} · AGS: ${leader.agsName}',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.85),
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () => _openSubmitProposalSheet(context),
                    icon: const Icon(Icons.approval_rounded),
                    label: const Text('Submit Proposal to Central Super Admins'),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Central Approval Requests (${clubProposals.length})',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                if (clubProposals.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'No central proposals submitted yet. Regular club notices, classes, and member approvals work autonomously without waiting on central approval.',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  )
                else
                  ...clubProposals.map(
                    (p) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Card(
                        child: ListTile(
                          title: Text(p.title, style: theme.textTheme.titleSmall),
                          subtitle: Text(
                            p.reviewComment != null && p.reviewComment!.isNotEmpty
                                ? '${p.category} · Note: ${p.reviewComment}'
                                : '${p.category} · Submitted ${p.submittedAt}',
                          ),
                          trailing: StatusBadge(
                            label: p.status.label,
                            color: p.status == ApprovalStatus.approved
                                ? AppColors.success
                                : p.status == ApprovalStatus.rejected
                                    ? AppColors.danger
                                    : AppColors.warning,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            // TAB 2: Club Notice Management
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                if (canNotice)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _openPublishNoticeSheet(context),
                      icon: const Icon(Icons.add_alert_rounded),
                      label: const Text('Publish New Club Notice'),
                    ),
                  )
                else
                  const _PermissionLockedBanner(
                    permissionName: 'Notice Management',
                  ),
                const SizedBox(height: 14),
                ...club.announcements.map(
                  (notice) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        contentPadding: const EdgeInsets.all(14),
                        title: Text(notice.title,
                            style: theme.textTheme.titleSmall),
                        subtitle: Padding(
                          padding: const EdgeInsets.only(top: 4),
                          child: Text(
                            '${notice.message}\n${notice.postedBy} · ${notice.date}',
                          ),
                        ),
                        trailing: canNotice
                            ? IconButton(
                                tooltip: 'Delete notice',
                                onPressed: () {
                                  appState.deleteClubNotice(
                                    clubId: club.id,
                                    noticeId: notice.id,
                                  );
                                },
                                icon: const Icon(
                                  Icons.delete_outline_rounded,
                                  color: AppColors.danger,
                                ),
                              )
                            : null,
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // TAB 3: Member Applications, Inclusion & Executive Delegation
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                if (canMembers)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _openAddMemberSheet(context),
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                      label: const Text('Include Student in Club'),
                    ),
                  )
                else
                  const _PermissionLockedBanner(
                    permissionName: 'Member Coordination',
                  ),
                const SizedBox(height: 14),
                ...members.map(
                  (member) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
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
                                      Text(member.studentName,
                                          style: theme.textTheme.titleSmall),
                                      Text(
                                        '${member.studentId} · ${member.batch} · ${member.roleTitle}',
                                        style: theme.textTheme.bodySmall,
                                      ),
                                    ],
                                  ),
                                ),
                                StatusBadge(
                                  label: member.isExecutive
                                      ? 'Executive'
                                      : member.status.label,
                                  color: member.status == MembershipStatus.pending
                                      ? AppColors.warning
                                      : member.isExecutive
                                          ? AppColors.accentPurple
                                          : AppColors.success,
                                ),
                              ],
                            ),
                            if (member.note.isNotEmpty) ...[
                              const SizedBox(height: 6),
                              Text(member.note, style: theme.textTheme.bodySmall),
                            ],
                            if (member.isExecutive &&
                                member.executivePermissions.isNotEmpty) ...[
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: member.executivePermissions
                                    .map(
                                      (p) => StatusBadge(
                                        label: p.label,
                                        color: AppColors.accentCyan,
                                      ),
                                    )
                                    .toList(),
                              ),
                            ],
                            if (canMembers) ...[
                              const SizedBox(height: 10),
                              Wrap(
                                spacing: 8,
                                runSpacing: 6,
                                children: [
                                  if (member.status == MembershipStatus.pending)
                                    FilledButton.tonal(
                                      onPressed: () {
                                        appState.updateMembershipStatus(
                                          recordId: member.id,
                                          status: MembershipStatus.approved,
                                        );
                                      },
                                      child: const Text('Approve'),
                                    ),
                                  if (member.status == MembershipStatus.pending)
                                    OutlinedButton(
                                      onPressed: () {
                                        appState.updateMembershipStatus(
                                          recordId: member.id,
                                          status: MembershipStatus.rejected,
                                        );
                                      },
                                      child: const Text('Reject'),
                                    ),
                                  if (member.status ==
                                          MembershipStatus.approved &&
                                      canAssignExec)
                                    OutlinedButton.icon(
                                      onPressed: () =>
                                          _openExecutivePermissionSheet(
                                        context,
                                        member,
                                      ),
                                      icon: const Icon(
                                        Icons.admin_panel_settings_outlined,
                                        size: 16,
                                      ),
                                      label: const Text('Executive Role'),
                                    ),
                                ],
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // TAB 4: Classes, Workshops & Attendance
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                if (canClasses)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _openCreateClassSheet(context),
                      icon: const Icon(Icons.school_rounded),
                      label: const Text('Schedule New Class / Workshop'),
                    ),
                  )
                else
                  const _PermissionLockedBanner(
                    permissionName: 'Classes & Workshops',
                  ),
                const SizedBox(height: 14),
                ...classes.map(
                  (cls) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Card(
                      child: Padding(
                        padding: const EdgeInsets.all(14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(cls.title, style: theme.textTheme.titleMedium),
                            const SizedBox(height: 4),
                            Text(
                              'Instructor: ${cls.instructor} · ${cls.schedule} · ${cls.venue}',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Material: ${cls.materialNote}',
                              style: theme.textTheme.bodySmall,
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                StatusBadge(
                                  label:
                                      '${cls.attendedStudents.length}/${cls.registeredStudents.length} Attended',
                                  color: AppColors.accentCyan,
                                ),
                                const Spacer(),
                                if (canClasses)
                                  FilledButton.tonalIcon(
                                    onPressed: () =>
                                        _openAttendanceSheet(context, cls.id),
                                    icon: const Icon(Icons.fact_check_rounded,
                                        size: 17),
                                    label: const Text('Attendance'),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // TAB 5: Contests & Club Events
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                if (canEvents)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _openCreateEventOrContestSheet(context),
                      icon: const Icon(Icons.emoji_events_rounded),
                      label: const Text('Create Contest / Event'),
                    ),
                  )
                else
                  const _PermissionLockedBanner(
                    permissionName: 'Contest & Event Management',
                  ),
                const SizedBox(height: 14),
                ...clubEvents.map(
                  (evt) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Card(
                      child: ListTile(
                        title: Text(evt.title, style: theme.textTheme.titleSmall),
                        subtitle: Text(
                          '${evt.category} · ${evt.date} · ${evt.registeredCount}/${evt.participantLimit} registered',
                        ),
                        trailing: StatusBadge(
                          label: '${evt.seatsLeft} left',
                          color: AppColors.electricBlue,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // TAB 6: Dynamic Team Competitions & Squad Approvals
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
              children: [
                if (canTeams)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => _openCreateTeamCompetitionSheet(context),
                      icon: const Icon(Icons.groups_3_rounded),
                      label: const Text('Create Team Activity (Hackathon / Squad)'),
                    ),
                  )
                else
                  const _PermissionLockedBanner(
                    permissionName: 'Team Formation Management',
                  ),
                const SizedBox(height: 16),
                Text(
                  'Registered Club Teams (${clubTeams.length})',
                  style: theme.textTheme.titleLarge,
                ),
                const SizedBox(height: 10),
                if (clubTeams.isEmpty)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'No student teams formed for ${club.shortName} yet. Create a team competition above so students can form squads!',
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  )
                else
                  ...clubTeams.map((team) {
                    final comp =
                        appState.getCompetitionById(team.competitionId);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Card(
                        child: Padding(
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      '${team.teamName} (${team.teamId})',
                                      style: theme.textTheme.titleSmall,
                                    ),
                                  ),
                                  StatusBadge(
                                    label: team.approvalStatus.label,
                                    color: team.approvalStatus ==
                                            TeamApprovalStatus.approved
                                        ? AppColors.success
                                        : AppColors.warning,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${comp?.title ?? 'Competition'} · ${team.members.length}/${comp?.maxTeamSize ?? 5} members · Leader: ${team.leader.name}',
                                style: theme.textTheme.bodySmall,
                              ),
                              if (canTeams &&
                                  team.approvalStatus !=
                                      TeamApprovalStatus.cancelled) ...[
                                const SizedBox(height: 10),
                                Wrap(
                                  spacing: 8,
                                  children: [
                                    FilledButton.tonal(
                                      onPressed: () {
                                        appState.reviewTeamByAdmin(
                                          teamId: team.teamId,
                                          decision: TeamApprovalStatus.approved,
                                          lockTeam: true,
                                          comment:
                                              'Approved & locked by ${appState.activeAccount.role.label}.',
                                        );
                                      },
                                      child: const Text('Approve & Lock'),
                                    ),
                                    OutlinedButton(
                                      onPressed: () {
                                        appState.reviewTeamByAdmin(
                                          teamId: team.teamId,
                                          decision:
                                              TeamApprovalStatus.needsChanges,
                                          lockTeam: false,
                                          comment:
                                              'Please complete required team size before deadline.',
                                        );
                                      },
                                      child: const Text('Needs Changes'),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _PermissionLockedBanner extends StatelessWidget {
  const _PermissionLockedBanner({required this.permissionName});

  final String permissionName;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.warning.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline_rounded, color: AppColors.warning),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Read-only: Your GS/AGS has not assigned "$permissionName" permission to your executive account.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}
