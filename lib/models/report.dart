class Report {
  const Report({
    required this.postId,
    required this.reportedBy,
    required this.reason,
    required this.createdAt,
  });

  final String postId;
  final String reportedBy;
  final String reason;
  final DateTime createdAt;

  factory Report.fromMap(Map<String, dynamic> map) {
    return Report(
      postId: (map['post_id'] as String?) ?? '',
      reportedBy: (map['reported_by'] as String?) ?? '',
      reason: (map['reason'] as String?) ?? 'inappropriate content',
      createdAt: map['created_at'] == null
          ? DateTime.now()
          : DateTime.parse(map['created_at'] as String),
    );
  }
}
