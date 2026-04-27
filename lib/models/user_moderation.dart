class UserModeration {
  const UserModeration({
    required this.userId,
    required this.email,
    this.violationCount = 0,
    this.banned = false,
    this.bannedReason,
    this.bannedAt,
  });

  final String userId;
  final String email;
  final int violationCount;
  final bool banned;
  final String? bannedReason;
  final DateTime? bannedAt;

  UserModeration copyWith({
    int? violationCount,
    bool? banned,
    String? bannedReason,
    DateTime? bannedAt,
  }) {
    return UserModeration(
      userId: userId,
      email: email,
      violationCount: violationCount ?? this.violationCount,
      banned: banned ?? this.banned,
      bannedReason: bannedReason ?? this.bannedReason,
      bannedAt: bannedAt ?? this.bannedAt,
    );
  }
}
