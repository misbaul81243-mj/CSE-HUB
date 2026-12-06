import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/status_badge.dart';
import '../../data/mock_data/mock_resources.dart';
import '../../models/resource_model.dart';
import '../../state/app_scope.dart';

/// 13. Resource Library Screen — Categorized CSE learning resources across 6 tracks.
class ResourceLibraryScreen extends StatefulWidget {
  const ResourceLibraryScreen({super.key});

  @override
  State<ResourceLibraryScreen> createState() => _ResourceLibraryScreenState();
}

class _ResourceLibraryScreenState extends State<ResourceLibraryScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _selectedCategory = 'All';
  String _query = '';
  bool _savedOnly = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openResourceDetailSheet(BuildContext context, ResourceModel resource) {
    final appState = AppScope.read(context);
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
                    label: resource.category,
                    color: resource.accentColor,
                  ),
                  const SizedBox(width: 8),
                  StatusBadge(
                    label: resource.level,
                    color: AppColors.accentCyan,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(resource.title, style: theme.textTheme.headlineSmall),
              const SizedBox(height: 6),
              Text(
                'By ${resource.author} · ${resource.format} · ${resource.duration}',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 14),
              Text(resource.description, style: theme.textTheme.bodyLarge),
              const SizedBox(height: 16),
              Text('Key Topics Covered', style: theme.textTheme.titleMedium),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: resource.keyTopics
                    .map(
                      (topic) => StatusBadge(
                        label: topic,
                        color: resource.accentColor,
                      ),
                    )
                    .toList(),
              ),
              const SizedBox(height: 22),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () {
                        appState.toggleResourceBookmark(resource.id);
                        Navigator.of(sheetContext).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              appState.isResourceBookmarked(resource.id)
                                  ? 'Saved to your study bookmarks!'
                                  : 'Removed from study bookmarks.',
                            ),
                          ),
                        );
                      },
                      icon: Icon(
                        appState.isResourceBookmarked(resource.id)
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                      ),
                      label: Text(
                        appState.isResourceBookmarked(resource.id)
                            ? 'Saved'
                            : 'Bookmark',
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        Navigator.of(sheetContext).pop();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Opened "${resource.title}" study module.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.play_arrow_rounded),
                      label: const Text('Start Learning'),
                    ),
                  ),
                ],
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
    final theme = Theme.of(context);

    final filtered = appState.resources.where((resource) {
      if (_selectedCategory != 'All' &&
          resource.category != _selectedCategory) {
        return false;
      }
      if (_savedOnly && !appState.isResourceBookmarked(resource.id)) {
        return false;
      }
      if (_query.isEmpty) return true;
      final q = _query.toLowerCase();
      return resource.title.toLowerCase().contains(q) ||
          resource.category.toLowerCase().contains(q) ||
          resource.description.toLowerCase().contains(q) ||
          resource.keyTopics.any((t) => t.toLowerCase().contains(q));
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('CSE Resource Library'),
        actions: [
          IconButton(
            tooltip: _savedOnly ? 'Show all resources' : 'Show saved only',
            onPressed: () => setState(() => _savedOnly = !_savedOnly),
            icon: Icon(
              _savedOnly
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: _savedOnly ? AppColors.accentCyan : null,
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value.trim()),
              decoration: InputDecoration(
                hintText: 'Search study guides, notes, topics...',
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
          ),

          // Category chips for all 6 required tracks
          SizedBox(
            height: 44,
            child: ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              itemCount: resourceCategories.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final category = resourceCategories[index];
                return ChoiceChip(
                  label: Text(category),
                  selected: _selectedCategory == category,
                  onSelected: (_) =>
                      setState(() => _selectedCategory = category),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          Expanded(
            child: filtered.isEmpty
                ? EmptyStateView(
                    icon: Icons.menu_book_outlined,
                    title: 'No Resources Found',
                    message:
                        'Try switching categories or clearing your search query.',
                    actionLabel: 'Reset Filters',
                    onAction: () {
                      _searchController.clear();
                      setState(() {
                        _selectedCategory = 'All';
                        _query = '';
                        _savedOnly = false;
                      });
                    },
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final resource = filtered[index];
                      final bookmarked =
                          appState.isResourceBookmarked(resource.id);
                      return Card(
                        child: InkWell(
                          borderRadius: BorderRadius.circular(18),
                          onTap: () =>
                              _openResourceDetailSheet(context, resource),
                          child: Padding(
                            padding: const EdgeInsets.all(15),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: resource.accentColor
                                            .withValues(alpha: 0.16),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Icon(
                                        resource.icon,
                                        color: resource.accentColor,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          StatusBadge(
                                            label: resource.category,
                                            color: resource.accentColor,
                                          ),
                                          const SizedBox(height: 6),
                                          Text(
                                            resource.title,
                                            style: theme.textTheme.titleMedium,
                                          ),
                                        ],
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: bookmarked
                                          ? 'Remove bookmark'
                                          : 'Save bookmark',
                                      onPressed: () {
                                        appState
                                            .toggleResourceBookmark(resource.id);
                                      },
                                      icon: Icon(
                                        bookmarked
                                            ? Icons.bookmark_rounded
                                            : Icons.bookmark_outline_rounded,
                                        color: bookmarked
                                            ? AppColors.accentCyan
                                            : null,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                                Text(
                                  resource.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Text(
                                      '${resource.format} · ${resource.level} · ${resource.duration}',
                                      style: theme.textTheme.bodySmall
                                          ?.copyWith(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      'Open Guide →',
                                      style: TextStyle(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w700,
                                        color: theme.colorScheme.secondary,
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
