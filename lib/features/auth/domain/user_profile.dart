class UserProfile {
  final String id;
  final String email;
  final String fullName;
  final String? avatarUrl;
  final String learningLevelId;
  final String preferredLanguage; // 'id' or 'en'
  final DateTime createdAt;

  const UserProfile({
    required this.id,
    required this.email,
    required this.fullName,
    this.avatarUrl,
    this.learningLevelId = 'A1',
    this.preferredLanguage = 'id',
    required this.createdAt,
  });

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: json['id'] as String,
      email: (json['email'] as String?) ?? '',
      fullName: (json['full_name'] as String?) ?? 'Student',
      avatarUrl: json['avatar_url'] as String?,
      learningLevelId: (json['learning_level_id'] as String?) ?? 'A1',
      preferredLanguage: (json['preferred_language'] as String?) ?? 'id',
      createdAt: json['created_at'] != null
          ? DateTime.parse(json['created_at'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'full_name': fullName,
      'avatar_url': avatarUrl,
      'learning_level_id': learningLevelId,
      'preferred_language': preferredLanguage,
    };
  }

  UserProfile copyWith({
    String? fullName,
    String? avatarUrl,
    String? learningLevelId,
    String? preferredLanguage,
  }) {
    return UserProfile(
      id: id,
      email: email,
      fullName: fullName ?? this.fullName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      learningLevelId: learningLevelId ?? this.learningLevelId,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      createdAt: createdAt,
    );
  }
}
