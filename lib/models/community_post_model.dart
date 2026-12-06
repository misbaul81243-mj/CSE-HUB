/// Represents a single comment on a student community post.
class PostComment {
  const PostComment({
    required this.id,
    required this.authorName,
    required this.authorBatch,
    required this.content,
    required this.timeAgo,
  });

  final String id;
  final String authorName;
  final String authorBatch;
  final String content;
  final String timeAgo;
}

/// Categories available in the CSE Student Community feed.
enum CommunityPostType {
  discussion('Discussion'),
  project('Project'),
  teamIdea('Team Idea');

  const CommunityPostType(this.label);
  final String label;
}

/// Represents a post in the CSE HUB student community.
class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.authorName,
    required this.authorBatch,
    required this.authorRole,
    required this.type,
    required this.title,
    required this.content,
    required this.tags,
    required this.timeAgo,
    required this.likes,
    required this.isLiked,
    required this.comments,
    this.lookingForRoles = const [],
  });

  final String id;
  final String authorName;
  final String authorBatch;
  final String authorRole;
  final CommunityPostType type;
  final String title;
  final String content;
  final List<String> tags;
  final String timeAgo;
  final int likes;
  final bool isLiked;
  final List<PostComment> comments;
  final List<String> lookingForRoles;

  String get authorInitials {
    final parts = authorName.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    return authorName.isNotEmpty ? authorName[0].toUpperCase() : 'U';
  }

  CommunityPost copyWith({
    int? likes,
    bool? isLiked,
    List<PostComment>? comments,
  }) {
    return CommunityPost(
      id: id,
      authorName: authorName,
      authorBatch: authorBatch,
      authorRole: authorRole,
      type: type,
      title: title,
      content: content,
      tags: tags,
      timeAgo: timeAgo,
      likes: likes ?? this.likes,
      isLiked: isLiked ?? this.isLiked,
      comments: comments ?? this.comments,
      lookingForRoles: lookingForRoles,
    );
  }
}
