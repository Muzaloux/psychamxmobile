class CommunityPost {
  const CommunityPost({
    required this.id,
    required this.userId,
    required this.anonymousName,
    required this.content,
    required this.moodTag,
    required this.createdAt,
    this.flagged = false,
    this.flaggedWords = const [],
    this.reportCount = 0,
  });

  final String id;
  final String userId;
  final String anonymousName;
  final String content;
  final String moodTag;
  final DateTime createdAt;
  final bool flagged;
  final List<String> flaggedWords;
  final int reportCount;

  CommunityPost copyWith({
    bool? flagged,
    List<String>? flaggedWords,
    int? reportCount,
  }) {
    return CommunityPost(
      id: id,
      userId: userId,
      anonymousName: anonymousName,
      content: content,
      moodTag: moodTag,
      createdAt: createdAt,
      flagged: flagged ?? this.flagged,
      flaggedWords: flaggedWords ?? this.flaggedWords,
      reportCount: reportCount ?? this.reportCount,
    );
  }
}
