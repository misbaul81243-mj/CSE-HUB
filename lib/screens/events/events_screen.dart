import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/event_poster_banner.dart';
import '../../core/widgets/info_chip.dart';
import '../../state/app_scope.dart';

/// 8. Events Screen — Searchable, filterable CSE event & workshop directory.
class EventsScreen extends StatefulWidget {
  const EventsScreen({super.key});

  @override
  State<EventsScreen> createState() => _EventsScreenState();
}

class _EventsScreenState extends State<EventsScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';
  String _statusFilter = 'Upcoming';
  String _categoryFilter = 'All';

  static const List<String> _categories = [
    'All',
    'Workshop',
    'Competition',
    'Sports & Fest',
    'Olympiad',
    'Hackathon',
    'Seminar',
    'Summit',
  ];

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final theme = Theme.of(context);

    final filteredEvents = appState.events.where((event) {
      if (_statusFilter == 'Upcoming' && event.isPast) return false;
      if (_statusFilter == 'Past' && !event.isPast) return false;
      if (_statusFilter == 'Registered' &&
          !appState.isEventRegistered(event.id)) {
        return false;
      }

      if (_categoryFilter != 'All' && event.category != _categoryFilter) {
        return false;
      }

      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return event.title.toLowerCase().contains(q) ||
          event.organizedBy.toLowerCase().contains(q) ||
          event.venue.toLowerCase().contains(q) ||
          event.category.toLowerCase().contains(q);
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('CSE Events & Workshops'),
      ),
      body: Column(
        children: [
          // Search and filters
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (value) => setState(() => _query = value.trim()),
                  decoration: InputDecoration(
                    hintText: 'Search events, clubs, or venues...',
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
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'Upcoming', label: Text('Upcoming')),
                      ButtonSegment(
                        value: 'Registered',
                        label: Text('Registered'),
                      ),
                      ButtonSegment(value: 'Past', label: Text('Past')),
                    ],
                    selected: {_statusFilter},
                    onSelectionChanged: (selection) {
                      setState(() => _statusFilter = selection.first);
                    },
                  ),
                ),
              ],
            ),
          ),

          // Category chips
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: _categories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = _categories[index];
                return ChoiceChip(
                  label: Text(category),
                  selected: _categoryFilter == category,
                  onSelected: (_) => setState(() => _categoryFilter = category),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Event Cards List
          Expanded(
            child: filteredEvents.isEmpty
                ? EmptyStateView(
                    icon: Icons.event_busy_rounded,
                    title: 'No Events Found',
                    message:
                        'Adjust your search or category filter to discover more CSE events.',
                    actionLabel: 'Show All Upcoming',
                    onAction: () {
                      _searchController.clear();
                      setState(() {
                        _query = '';
                        _statusFilter = 'Upcoming';
                        _categoryFilter = 'All';
                      });
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: filteredEvents.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 16),
                    itemBuilder: (context, index) {
                      final event = filteredEvents[index];
                      final isRegistered = appState.isEventRegistered(event.id);

                      return Card(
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
                                height: 146,
                                borderRadius: 0,
                                showRegisteredPill: true,
                                isRegistered: isRegistered,
                              ),
                              Padding(
                                padding: const EdgeInsets.all(15),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    InfoChip(
                                      icon: Icons.calendar_month_rounded,
                                      label: '${event.date} · ${event.time}',
                                    ),
                                    const SizedBox(height: 6),
                                    InfoChip(
                                      icon: Icons.location_on_outlined,
                                      label: event.venue,
                                    ),
                                    const SizedBox(height: 6),
                                    InfoChip(
                                      icon: Icons.hourglass_bottom_rounded,
                                      label:
                                          'Deadline: ${event.registrationDeadline}',
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                '${event.registeredCount} / ${event.participantLimit} participants',
                                                style: theme.textTheme.bodySmall
                                                    ?.copyWith(
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                              const SizedBox(height: 5),
                                              ClipRRect(
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                                child: LinearProgressIndicator(
                                                  value: event.fillRatio,
                                                  minHeight: 6,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        FilledButton(
                                          onPressed: () {
                                            Navigator.of(context).pushNamed(
                                              AppRoutes.eventDetails,
                                              arguments: event.id,
                                            );
                                          },
                                          child: Text(
                                            event.isPast
                                                ? 'Recap'
                                                : (isRegistered
                                                    ? 'View Pass'
                                                    : 'Register'),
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
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
