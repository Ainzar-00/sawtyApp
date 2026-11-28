class UserEntity {
  final String id;
  final String username;
  final String firstName;
  final String lastName;
  final String email;
  final String? avatar;
  final String? bio;
  final String globalRole; // 'user' | 'admin'
  final String status; // 'active' | 'suspended' | 'pending'
  final bool isEmailVerified;
  final String language; // 'fr' | 'ar' | 'en'
  final DateTime? lastLoginAt;
  final DateTime? createdAt;

  const UserEntity({
    required this.id,
    required this.username,
    required this.firstName,
    required this.lastName,
    required this.email,
    this.avatar,
    this.bio,
    this.globalRole = 'user',
    this.status = 'active',
    this.isEmailVerified = false,
    this.language = 'fr',
    this.lastLoginAt,
    this.createdAt,
  });

  String get fullName => '$firstName $lastName'.trim();
  bool get isAdmin => globalRole == 'admin';
  bool get isSuspended => status == 'suspended';
  bool get isPending => status == 'pending';

  factory UserEntity.fromJson(Map<String, dynamic> json) {
    return UserEntity(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      username: json['username'] as String? ?? '',
      firstName: json['firstName'] as String? ?? '',
      lastName: json['lastName'] as String? ?? '',
      email: json['email'] as String? ?? '',
      avatar: json['avatar'] as String?,
      bio: json['bio'] as String?,
      globalRole: json['globalRole'] as String? ?? 'user',
      status: json['status'] as String? ?? 'active',
      isEmailVerified: json['isEmailVerified'] as bool? ?? false,
      language: json['language'] as String? ?? 'fr',
      lastLoginAt: json['lastLoginAt'] != null
          ? DateTime.tryParse(json['lastLoginAt'] as String)
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'username': username,
      'firstName': firstName,
      'lastName': lastName,
      'email': email,
      'avatar': avatar,
      'bio': bio,
      'globalRole': globalRole,
      'status': status,
      'isEmailVerified': isEmailVerified,
      'language': language,
      'lastLoginAt': lastLoginAt?.toIso8601String(),
      'createdAt': createdAt?.toIso8601String(),
    };
  }
}
