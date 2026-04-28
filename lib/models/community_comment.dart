class CommunityComment {
  const CommunityComment({
    required this.id,
    required this.postId,
    required this.userId,
    required this.anonymousName,
    required this.content,
    required this.createdAt,
    this.flagged = false,
    this.flaggedWords = const [],
  });

  final String id;
  final String postId;
  final String userId;
  final String anonymousName;
  final String content;
  final DateTime createdAt;
  final bool flagged;
  final List<String> flaggedWords;

  factory CommunityComment.fromMap(Map<String, dynamic> map) {
    return CommunityComment(
      id: map['id'] as String,
      postId: (map['post_id'] as String?) ?? '',
      userId: (map['user_id'] as String?) ?? '',
      anonymousName: (map['anonymous_name'] as String?) ?? 'Anonymous User',
      content: (map['content'] as String?) ?? '',
      flagged: (map['flagged'] as bool?) ?? false,
      flaggedWords: (map['flagged_words'] as List<dynamic>?)
              ?.map((word) => word.toString())
              .toList() ??
          const [],
      createdAt: map['created_at'] == null
          ? DateTime.now()
          : DateTime.parse(map['created_at'] as String),
    );
  }
}
