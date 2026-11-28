class GroupEntity {
  final String id;
  final String name;
  final String slug;
  final String? description;
  final String? avatar;
  final String? coverImage;
  final String status; // 'active', 'pending', etc.
  final String visibility; // 'public', 'private'
  final String membershipPolicy; // 'open', 'request', 'invite'
  final int memberCount;
  final bool isMember;
  final String? userRole; // 'owner', 'admin', 'moderator', 'member' or null

  const GroupEntity({
    required this.id,
    required this.name,
    required this.slug,
    this.description,
    this.avatar,
    this.coverImage,
    this.status = 'active',
    this.visibility = 'public',
    this.membershipPolicy = 'open',
    this.memberCount = 0,
    this.isMember = false,
    this.userRole,
  });

  bool get isPublic => visibility == 'public';
  bool get isOpen => membershipPolicy == 'open';

  factory GroupEntity.fromJson(Map<String, dynamic> json) {
    final myMem = json['myMembership'];
    bool isMem = false;
    String? role;
    if (myMem is Map<String, dynamic>) {
      isMem = myMem['status'] == 'active';
      role = myMem['role'] as String?;
    }

    return GroupEntity(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      description: json['description'] as String?,
      avatar: json['avatar'] as String?,
      coverImage: json['coverImage'] as String?,
      status: json['status'] as String? ?? 'active',
      visibility: json['visibility'] as String? ?? 'public',
      membershipPolicy: json['membershipPolicy'] as String? ?? 'open',
      memberCount: json['memberCount'] as int? ?? 0,
      isMember: isMem,
      userRole: role,
    );
  }
}
