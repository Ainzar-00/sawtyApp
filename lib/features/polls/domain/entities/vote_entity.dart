class VoteEntity {
  final String id;
  final String pollId;
  final String userId;
  final String? selectedOptionId;
  final DateTime? createdAt;

  const VoteEntity({
    required this.id,
    required this.pollId,
    required this.userId,
    this.selectedOptionId,
    this.createdAt,
  });

  factory VoteEntity.fromJson(Map<String, dynamic> json) {
    return VoteEntity(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      pollId: json['poll'] is Map<String, dynamic>
          ? (json['poll'] as Map<String, dynamic>)['_id'] as String? ?? ''
          : json['poll'] as String? ?? '',
      userId: json['user'] is Map<String, dynamic>
          ? (json['user'] as Map<String, dynamic>)['_id'] as String? ?? ''
          : json['user'] as String? ?? '',
      selectedOptionId: json['selectedOption'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }
}
