class SignatureEntity {
  final String id;
  final String petitionId;
  final String userId;
  final DateTime? createdAt;

  const SignatureEntity({
    required this.id,
    required this.petitionId,
    required this.userId,
    this.createdAt,
  });

  factory SignatureEntity.fromJson(Map<String, dynamic> json) {
    return SignatureEntity(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      petitionId: json['petition'] is Map<String, dynamic>
          ? (json['petition'] as Map<String, dynamic>)['_id'] as String? ?? ''
          : json['petition'] as String? ?? '',
      userId: json['user'] is Map<String, dynamic>
          ? (json['user'] as Map<String, dynamic>)['_id'] as String? ?? ''
          : json['user'] as String? ?? '',
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }
}

class PetitionSignatoryEntity {
  final String id;
  final String userId;
  final String username;
  final String firstName;
  final String lastName;
  final DateTime? createdAt;

  const PetitionSignatoryEntity({
    required this.id,
    required this.userId,
    required this.username,
    required this.firstName,
    required this.lastName,
    this.createdAt,
  });

  String get fullName => '$firstName $lastName'.trim();
  String get displayName => fullName.isNotEmpty ? fullName : '@$username';

  factory PetitionSignatoryEntity.fromJson(Map<String, dynamic> json) {
    final userObj = json['user'];
    String uId = '';
    String uName = '';
    String fName = '';
    String lName = '';

    if (userObj is Map<String, dynamic>) {
      uId = userObj['_id'] as String? ?? userObj['id'] as String? ?? '';
      uName = userObj['username'] as String? ?? '';
      fName = userObj['firstName'] as String? ?? '';
      lName = userObj['lastName'] as String? ?? '';
    } else if (userObj is String) {
      uId = userObj;
    }

    return PetitionSignatoryEntity(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      userId: uId,
      username: uName,
      firstName: fName,
      lastName: lName,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }
}
