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
}
