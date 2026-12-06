import 'package:material_ui/material_ui.dart';

import '../../core/theme/app_colors.dart';
import '../../core/widgets/empty_state_view.dart';
import '../../core/widgets/status_badge.dart';
import '../../models/community_post_model.dart';
import '../../state/app_scope.dart';

/// 12. Community Screen — Posts, comments, likes, project discussions & team ideas.
class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen> {
  CommunityPostType? _selectedType;

  Color _typeColor(CommunityPostType type) {
    return switch (type) {
      CommunityPostType.discussion => AppColors.electricBlue,
      CommunityPostType.project => AppColors.accentCyan,
      CommunityPostType.teamIdea => AppColors.accentPurple,
    };
  }

  void _openCreatePostSheet(BuildContext context) {
    final formKey = GlobalKey<FormState>();
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    final tagsController = TextEditingController();
    final rolesController = TextEditingController();
    CommunityPostType postType = CommunityPostType.discussion;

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
                      'Create Community Post',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      children: CommunityPostType.values.map((type) {
                        return ChoiceChip(
                          label: Text(type.label),
                          selected: postType == type,
                          onSelected: (_) =>
                              setModalState(() => postType = type),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Post Title',
                        hintText: 'e.g. Looking for teammates for AI Hackathon',
                      ),
                      validator: (v) => (v == null || v.trim().length < 5)
                          ? 'Enter a clear title (at least 5 characters)'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: contentController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Details',
                        hintText:
                            'Share your question, project showcase, or team idea...',
                        alignLabelWithHint: true,
                      ),
                      validator: (v) => (v == null || v.trim().length < 10)
                          ? 'Add a bit more detail so peers can respond'
                          : null,
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: tagsController,
                      decoration: const InputDecoration(
                        labelText: 'Tags (comma separated)',
                        hintText: 'Flutter, AI, Hackathon',
                      ),
                    ),
                    if (postType == CommunityPostType.teamIdea) ...[
                      const SizedBox(height: 12),
                      TextField(
                        controller: rolesController,
                        decoration: const InputDecoration(
                          labelText: 'Looking For Roles (comma separated)',
                          hintText: 'UI Designer, Backend Dev',
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: () {
                          if (!(formKey.currentState?.validate() ?? false)) {
                            return;
                          }
                          final tags = tagsController.text
                              .split(',')
                              .map((e) => e.trim())
                              .where((e) => e.isNotEmpty)
                              .toList();
                          final roles = rolesController.text
                              .split(',')
                              .map((e) => e.trim())
                              .where((e) => e.isNotEmpty)
                              .toList();

                          AppScope.read(context).createCommunityPost(
                            type: postType,
                            title: titleController.text,
                            content: contentController.text,
                            tags: tags,
                            lookingForRoles: roles,
                          );
                          Navigator.of(sheetContext).pop();
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content:
                                  Text('Published to CSE Student Community!'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.send_rounded),
                        label: const Text('Publish Post'),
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

  void _openCommentsSheet(BuildContext context, String postId) {
    final commentController = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            4,
            20,
            MediaQuery.of(sheetContext).viewInsets.bottom + 16,
          ),
          child: Builder(
            builder: (innerContext) {
              final appState = AppScope.of(innerContext);
              final post = appState.communityPosts.firstWhere(
                (p) => p.id == postId,
              );
              final theme = Theme.of(innerContext);

              return SizedBox(
                height: MediaQuery.of(innerContext).size.height * 0.62,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Comments (${post.comments.length})',
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: post.comments.isEmpty
                          ? const Center(
                              child: Text(
                                'No comments yet. Start the discussion!',
                              ),
                            )
                          : ListView.separated(
                              itemCount: post.comments.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 10),
                              itemBuilder: (context, index) {
                                final comment = post.comments[index];
                                return Container(
                                  padding: const EdgeInsets.all(13),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.surfaceContainer,
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Text(
                                            comment.authorName,
                                            style: theme.textTheme.titleSmall,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            '· ${comment.authorBatch}',
                                            style: theme.textTheme.bodySmall,
                                          ),
                                          const Spacer(),
                                          Text(
                                            comment.timeAgo,
                                            style: theme.textTheme.bodySmall,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        comment.content,
                                        style: theme.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: theme.colorScheme.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              },
                            ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: commentController,
                            textInputAction: TextInputAction.send,
                            decoration: const InputDecoration(
                              hintText: 'Write a helpful comment...',
                            ),
                            onSubmitted: (_) {
                              if (commentController.text.trim().isEmpty) return;
                              appState.addComment(
                                post.id,
                                commentController.text,
                              );
                              commentController.clear();
                            },
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton.filled(
                          tooltip: 'Post comment',
                          onPressed: () {
                            if (commentController.text.trim().isEmpty) return;
                            appState.addComment(
                              post.id,
                              commentController.text,
                            );
                            commentController.clear();
                          },
                          icon: const Icon(Icons.send_rounded),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final theme = Theme.of(context);

    final posts = _selectedType == null
        ? appState.communityPosts
        : appState.communityPosts
            .where((post) => post.type == _selectedType)
            .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('CSE Community'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreatePostSheet(context),
        icon: const Icon(Icons.edit_rounded),
        label: const Text('New Post'),
      ),
      body: Column(
        children: [
          // Filter chips
          SizedBox(
            height: 48,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              scrollDirection: Axis.horizontal,
              children: [
                ChoiceChip(
                  label: const Text('All Feed'),
                  selected: _selectedType == null,
                  onSelected: (_) => setState(() => _selectedType = null),
                ),
                const SizedBox(width: 8),
                ...CommunityPostType.values.map(
                  (type) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(type.label),
                      selected: _selectedType == type,
                      onSelected: (_) => setState(() => _selectedType = type),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),

          Expanded(
            child: posts.isEmpty
                ? EmptyStateView(
                    icon: Icons.forum_outlined,
                    title: 'No Posts in This Category',
                    message:
                        'Be the first to share a project idea or start a CSE discussion.',
                    actionLabel: 'Create Post',
                    onAction: () => _openCreatePostSheet(context),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 90),
                    itemCount: posts.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 14),
                    itemBuilder: (context, index) {
                      final post = posts[index];
                      final typeColor = _typeColor(post.type);
                      return Card(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Author header
                              Row(
                                children: [
                                  CircleAvatar(
                                    radius: 20,
                                    backgroundColor:
                                        typeColor.withValues(alpha: 0.2),
                                    child: Text(
                                      post.authorInitials,
                                      style: TextStyle(
                                        color: typeColor,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          post.authorName,
                                          style: theme.textTheme.titleSmall,
                                        ),
                                        Text(
                                          '${post.authorRole} · ${post.authorBatch} · ${post.timeAgo}',
                                          style: theme.textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                  ),
                                  StatusBadge(
                                    label: post.type.label,
                                    color: typeColor,
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                post.title,
                                style: theme.textTheme.titleMedium,
                              ),
                              const SizedBox(height: 6),
                              Text(
                                post.content,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.colorScheme.onSurface
                                      .withValues(alpha: 0.88),
                                ),
                              ),

                              if (post.lookingForRoles.isNotEmpty) ...[
                                const SizedBox(height: 12),
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(11),
                                  decoration: BoxDecoration(
                                    color: AppColors.accentPurple
                                        .withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: AppColors.accentPurple
                                          .withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 6,
                                    crossAxisAlignment:
                                        WrapCrossAlignment.center,
                                    children: [
                                      const Text(
                                        'Looking for:',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.accentPurple,
                                        ),
                                      ),
                                      ...post.lookingForRoles.map(
                                        (role) => StatusBadge(
                                          label: role,
                                          color: AppColors.accentPurple,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              const SizedBox(height: 12),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: post.tags
                                    .map(
                                      (tag) => Text(
                                        '#$tag',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                          color: theme.colorScheme.secondary,
                                        ),
                                      ),
                                    )
                                    .toList(),
                              ),
                              const Divider(height: 22),

                              // Action Bar (Likes & Comments)
                              Row(
                                children: [
                                  InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    onTap: () =>
                                        appState.togglePostLike(post.id),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 6,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            post.isLiked
                                                ? Icons.favorite_rounded
                                                : Icons.favorite_border_rounded,
                                            size: 20,
                                            color: post.isLiked
                                                ? const Color(0xFFEC4899)
                                                : theme.colorScheme
                                                    .onSurfaceVariant,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            '${post.likes}',
                                            style: theme.textTheme.titleSmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 14),
                                  InkWell(
                                    borderRadius: BorderRadius.circular(10),
                                    onTap: () =>
                                        _openCommentsSheet(context, post.id),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 6,
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            Icons.chat_bubble_outline_rounded,
                                            size: 19,
                                            color: theme
                                                .colorScheme.onSurfaceVariant,
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            '${post.comments.length} Comments',
                                            style: theme.textTheme.titleSmall,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                  const Spacer(),
                                  if (post.type == CommunityPostType.teamIdea)
                                    TextButton.icon(
                                      onPressed: () =>
                                          _openCommentsSheet(context, post.id),
                                      icon: const Icon(
                                        Icons.group_add_rounded,
                                        size: 17,
                                      ),
                                      label: const Text('Join Team'),
                                    ),
                                ],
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
