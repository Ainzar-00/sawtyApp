class NotificationEntity {
  final String id;
  final String recipient;
  final String? actor;
  final String type;
  final String title;
  final String message;
  final String? entityType;
  final String? entityId;
  final bool isRead;
  final DateTime? createdAt;

  const NotificationEntity({
    required this.id,
    required this.recipient,
    this.actor,
    required this.type,
    required this.title,
    required this.message,
    this.entityType,
    this.entityId,
    this.isRead = false,
    this.createdAt,
  });

  NotificationEntity copyWith({
    String? id,
    String? recipient,
    String? actor,
    String? type,
    String? title,
    String? message,
    String? entityType,
    String? entityId,
    bool? isRead,
    DateTime? createdAt,
  }) {
    return NotificationEntity(
      id: id ?? this.id,
      recipient: recipient ?? this.recipient,
      actor: actor ?? this.actor,
      type: type ?? this.type,
      title: title ?? this.title,
      message: message ?? this.message,
      entityType: entityType ?? this.entityType,
      entityId: entityId ?? this.entityId,
      isRead: isRead ?? this.isRead,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  factory NotificationEntity.fromJson(Map<String, dynamic> json) {
    final related = json['relatedEntity'];
    String? eType;
    String? eId;
    if (related is Map<String, dynamic>) {
      eType = related['entityType'] as String?;
      eId = related['entityId'] as String?;
    }

    return NotificationEntity(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      recipient: json['recipient'] as String? ?? '',
      actor: json['actor'] as String?,
      type: json['type'] as String? ?? 'general',
      title: json['title'] as String? ?? '',
      message: json['message'] as String? ?? '',
      entityType: eType,
      entityId: eId,
      isRead: json['isRead'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)
          : null,
    );
  }
}
