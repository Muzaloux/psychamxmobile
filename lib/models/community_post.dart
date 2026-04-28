import 'community_comment.dart';

class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.userId,
    required this.anonymousName,
    required this.content,
    required this.moodTag,
    required this.createdAt,
    this.category = 'Reflection',
    this.fileUrl,
    this.fileType,
    this.flagged = false,
    this.flaggedWords = const [],
    this.reportCount = 0,
    this.likeCount = 0,
    this.commentCount = 0,
    this.likedByCurrentUser = false,
    this.comments = const [],
  });

  final String id;
  final String userId;
  final String anonymousName;
  final String content;
  final String moodTag;
  final DateTime createdAt;
  final String category;
  final String? fileUrl;
  final String? fileType;
  final bool flagged;
  final List<String> flaggedWords;
  final int reportCount;
  final int likeCount;
  final int commentCount;
  final bool likedByCurrentUser;
  final List<CommunityComment> comments;

  factory CommunityPost.fromMap(Map<String, dynamic> map) {
    return CommunityPost(
      id: map['id'] as String,
      userId: (map['user_id'] as String?) ?? '',
      anonymousName: (map['anonymous_name'] as String?) ?? 'Anonymous User',
      content: (map['content'] as String?) ?? '',
      moodTag: (map['mood_tag'] as String?) ?? 'Reflective',
      category: (map['category'] as String?) ?? 'Reflection',
      fileUrl: map['file_url'] as String?,
      fileType: map['file_type'] as String?,
      flagged: (map['flagged'] as bool?) ?? false,
      flaggedWords: (map['flagged_words'] as List<dynamic>?)
              ?.map((word) => word.toString())
              .toList() ??
          const [],
      reportCount: (map['report_count'] as num?)?.toInt() ?? 0,
      likeCount: (map['like_count'] as num?)?.toInt() ?? 0,
      commentCount: (map['comment_count'] as num?)?.toInt() ?? 0,
      createdAt: map['created_at'] == null
          ? DateTime.now()
          : DateTime.parse(map['created_at'] as String),
    );
  }

  CommunityPost copyWith({
    bool? flagged,
    List<String>? flaggedWords,
    int? reportCount,
    int? likeCount,
    int? commentCount,
    bool? likedByCurrentUser,
    List<CommunityComment>? comments,
  }) {
    return CommunityPost(
      id: id,
      userId: userId,
      anonymousName: anonymousName,
      content: content,
      moodTag: moodTag,
      createdAt: createdAt,
      category: category,
      fileUrl: fileUrl,
      fileType: fileType,
      flagged: flagged ?? this.flagged,
      flaggedWords: flaggedWords ?? this.flaggedWords,
      reportCount: reportCount ?? this.reportCount,
      likeCount: likeCount ?? this.likeCount,
      commentCount: commentCount ?? this.commentCount,
      likedByCurrentUser: likedByCurrentUser ?? this.likedByCurrentUser,
      comments: comments ?? this.comments,
    );
  }
}
