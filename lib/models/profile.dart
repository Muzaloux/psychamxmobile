enum AppUserRole {
  user,
  professional,
  admin;

  static AppUserRole fromString(String? value) {
    return AppUserRole.values.firstWhere(
      (role) => role.name == value,
      orElse: () => AppUserRole.user,
    );
  }
}

class Profile {
  const Profile({
    required this.id,
    required this.email,
    required this.role,
    this.fullName,
    this.phone,
    this.avatarUrl,
    this.nickname,
    this.isVerified = false,
    this.isBanned = false,
    this.communityGuidelinesAccepted = false,
    this.createdAt,
  });

  final String id;
  final String? fullName;
  final String email;
  final AppUserRole role;
  final String? phone;
  final String? avatarUrl;
  final String? nickname;
  final bool isVerified;
  final bool isBanned;
  final bool communityGuidelinesAccepted;
  final DateTime? createdAt;

  factory Profile.fromMap(Map<String, dynamic> map) {
    return Profile(
      id: map['id'] as String,
      fullName: map['full_name'] as String?,
      email: (map['email'] as String?) ?? '',
      role: AppUserRole.fromString(map['role'] as String?),
      phone: map['phone'] as String?,
      avatarUrl: map['avatar_url'] as String?,
      nickname: map['nickname'] as String?,
      isVerified: (map['is_verified'] as bool?) ?? false,
      isBanned: (map['is_banned'] as bool?) ?? false,
      communityGuidelinesAccepted:
          (map['community_guidelines_accepted'] as bool?) ?? false,
      createdAt: map['created_at'] == null
          ? null
          : DateTime.parse(map['created_at'] as String),
    );
  }
}
