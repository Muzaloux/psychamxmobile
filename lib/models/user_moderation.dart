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

  factory UserModeration.fromMap(Map<String, dynamic> map, {String? email}) {
    return UserModeration(
      userId: map['user_id'] as String,
      email: email ?? '',
      violationCount: (map['violation_count'] as num?)?.toInt() ?? 0,
      banned: (map['banned'] as bool?) ?? false,
      bannedReason: map['banned_reason'] as String?,
      bannedAt: map['banned_at'] == null
          ? null
          : DateTime.parse(map['banned_at'] as String),
    );
  }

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
