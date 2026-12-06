import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/event_poster_banner.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/event_model.dart';
import '../../state/app_scope.dart';

/// 9. Event Details Screen — Complete event overview & live registration interface.
class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({super.key, required this.eventId});

  final String eventId;

  void _openRegistrationSheet(BuildContext context, EventModel event) {
    final appState = AppScope.read(context);
    final student = appState.student;
    final formKey = GlobalKey<FormState>();
    final noteController = TextEditingController();
    String participationType = 'Individual';

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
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
                      'Event Registration',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.title,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${student.name} (${student.studentId})',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${student.batch} · ${student.email}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Participation Mode',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      children: ['Individual', 'Team Entry'].map((mode) {
                        return ChoiceChip(
                          label: Text(mode),
                          selected: participationType == mode,
                          onSelected: (_) {
                            setModalState(() => participationType = mode);
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: noteController,
                      decoration: InputDecoration(
                        labelText: participationType == 'Team Entry'
                            ? 'Team Name (Required)'
                            : 'Optional Note / Skill Track',
                        hintText: participationType == 'Team Entry'
                            ? 'e.g. CSE_Binary_Wolves'
                            : 'e.g. Bringing laptop with Flutter SDK',
                      ),
                      validator: (value) {
                        if (participationType == 'Team Entry' &&
                            (value == null || value.trim().length < 2)) {
                          return 'Please enter your team name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final success = appState.registerForEvent(
                            event.id,
                            teamOrNote: noteController.text,
                          );
                          Navigator.of(sheetContext).pop();
                          if (success) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Seat confirmed for ${event.title}!',
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.check_circle_rounded),
                        label: const Text('Confirm Registration'),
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

  void _confirmCancelRegistration(BuildContext context, EventModel event) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Cancel Registration?'),
          content: Text(
            'Release your reserved seat for "${event.title}"? Another CSE student will be able to take this slot.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Keep Seat'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.danger,
              ),
              onPressed: () {
                AppScope.read(context).cancelEventRegistration(event.id);
                Navigator.of(dialogContext).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Event registration cancelled.'),
                  ),
                );
              },
              child: const Text('Cancel Seat'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final event = appState.getEventById(eventId);

    if (event == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Event Details')),
        body: const Center(child: Text('Event not found.')),
      );
    }

    final isRegistered = appState.isEventRegistered(event.id);
    final club = appState.getClubById(event.clubId);
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Event Details'),
        actions: [
          IconButton(
            tooltip: 'Share event info',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    'Shared "${event.title}" (${event.date} · ${event.venue})',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.share_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 8, 20, 108),
        children: [
          EventPosterBanner(
            event: event,
            height: 196,
            borderRadius: 22,
            showRegisteredPill: true,
            isRegistered: isRegistered,
          ),
          const SizedBox(height: 18),

          // Organizer card linking to Club Details
          if (club != null)
            Card(
              child: ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: club.primaryColor.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(club.icon, color: club.primaryColor),
                ),
                title: const Text('Organized By', style: TextStyle(fontSize: 12)),
                subtitle: Text(
                  club.name,
                  style: theme.textTheme.titleMedium,
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).pushNamed(
                    AppRoutes.clubDetails,
                    arguments: club.id,
                  );
                },
              ),
            ),
          const SizedBox(height: 14),

          // Key Event Logistics Card
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  _DetailRow(
                    icon: Icons.calendar_month_rounded,
                    label: 'Date & Time',
                    value: '${event.date} · ${event.time}',
                  ),
                  const Divider(height: 22),
                  _DetailRow(
                    icon: Icons.location_on_rounded,
                    label: 'Venue',
                    value: event.venue,
                  ),
                  const Divider(height: 22),
                  _DetailRow(
                    icon: Icons.timer_outlined,
                    label: 'Registration Deadline',
                    value: event.registrationDeadline,
                  ),
                  const Divider(height: 22),
                  _DetailRow(
                    icon: Icons.category_outlined,
                    label: 'Event Category',
                    value: event.category,
                  ),
                  const Divider(height: 22),
                  Row(
                    children: [
                      const Icon(
                        Icons.people_alt_rounded,
                        size: 20,
                        color: AppColors.accentCyan,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Text(
                                  'Participant Capacity',
                                  style: theme.textTheme.bodySmall,
                                ),
                                const Spacer(),
                                Text(
                                  '${event.registeredCount} / ${event.participantLimit}',
                                  style: theme.textTheme.titleSmall,
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(999),
                              child: LinearProgressIndicator(
                                value: event.fillRatio,
                                minHeight: 7,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Description
          Text('About This Event', style: theme.textTheme.titleLarge),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                event.description,
                style: theme.textTheme.bodyLarge,
              ),
            ),
          ),

          if (event.highlights.isNotEmpty) ...[
            const SizedBox(height: 18),
            Text('Event Highlights', style: theme.textTheme.titleLarge),
            const SizedBox(height: 8),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: event.highlights
                      .map(
                        (point) => Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Icon(
                                Icons.bolt_rounded,
                                size: 19,
                                color: AppColors.accentCyan,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  point,
                                  style: theme.textTheme.bodyLarge,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ],

          if (isRegistered && !event.isPast) ...[
            const SizedBox(height: 18),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.success.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.success.withValues(alpha: 0.45),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.qr_code_2_rounded,
                    size: 40,
                    color: AppColors.success,
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Digital Entry Pass Active',
                          style: TextStyle(
                            fontWeight: FontWeight.w800,
                            color: AppColors.success,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Present Student ID ${appState.student.studentId} at ${event.venue}.',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
      bottomSheet: Container(
        width: double.infinity,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          border: Border(
            top: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.5),
            ),
          ),
        ),
        child: SafeArea(
          top: false,
          child: event.isPast
              ? const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    StatusBadge(
                      label: 'This event has concluded',
                      color: AppColors.textSecondaryDark,
                      icon: Icons.history_rounded,
                    ),
                  ],
                )
              : isRegistered
                  ? Row(
                      children: [
                        const Expanded(
                          child: StatusBadge(
                            label: 'Seat Confirmed',
                            color: AppColors.success,
                            icon: Icons.verified_rounded,
                          ),
                        ),
                        const SizedBox(width: 12),
                        OutlinedButton(
                          onPressed: () =>
                              _confirmCancelRegistration(context, event),
                          child: const Text('Cancel Seat'),
                        ),
                      ],
                    )
                  : FilledButton.icon(
                      onPressed: event.isFull
                          ? null
                          : () => _openRegistrationSheet(context, event),
                      icon: const Icon(Icons.how_to_reg_rounded),
                      label: Text(
                        event.isFull
                            ? 'Registration Full'
                            : 'Register Now (${event.seatsLeft} seats left)',
                      ),
                    ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 20, color: AppColors.accentCyan),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: theme.textTheme.bodySmall),
              const SizedBox(height: 2),
              Text(value, style: theme.textTheme.titleSmall),
            ],
          ),
        ),
      ],
    );
  }
}
