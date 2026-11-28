enum SocketConnectionStatus {
  disconnected,
  connecting,
  connected,
  reconnecting,
  error,
}

class PollLifecycleEvent {
  final String pollId;
  final String status; // 'published' | 'closed'
  final DateTime? closedAt;

  const PollLifecycleEvent({
    required this.pollId,
    required this.status,
    this.closedAt,
  });

  factory PollLifecycleEvent.fromPublishedJson(Map<String, dynamic> json) {
    return PollLifecycleEvent(
      pollId: json['pollId']?.toString() ?? '',
      status: json['status'] as String? ?? 'published',
    );
  }

  factory PollLifecycleEvent.fromClosedJson(Map<String, dynamic> json) {
    return PollLifecycleEvent(
      pollId: json['pollId']?.toString() ?? '',
      status: 'closed',
      closedAt: json['closedAt'] != null
          ? DateTime.tryParse(json['closedAt'].toString())
          : null,
    );
  }
}

class PetitionSignatureEvent {
  final String petitionId;
  final int totalSignatures;
  final int? targetSignatures;

  const PetitionSignatureEvent({
    required this.petitionId,
    required this.totalSignatures,
    this.targetSignatures,
  });

  factory PetitionSignatureEvent.fromJson(Map<String, dynamic> json) {
    return PetitionSignatureEvent(
      petitionId: json['petitionId']?.toString() ?? '',
      totalSignatures: (json['totalSignatures'] as num?)?.toInt() ?? 0,
      targetSignatures: (json['targetSignatures'] as num?)?.toInt(),
    );
  }
}

class PetitionLifecycleEvent {
  final String petitionId;
  final String status; // 'published' | 'closed'
  final DateTime? closedAt;

  const PetitionLifecycleEvent({
    required this.petitionId,
    required this.status,
    this.closedAt,
  });

  factory PetitionLifecycleEvent.fromPublishedJson(Map<String, dynamic> json) {
    return PetitionLifecycleEvent(
      petitionId: json['petitionId']?.toString() ?? '',
      status: json['status'] as String? ?? 'published',
    );
  }

  factory PetitionLifecycleEvent.fromClosedJson(Map<String, dynamic> json) {
    return PetitionLifecycleEvent(
      petitionId: json['petitionId']?.toString() ?? '',
      status: 'closed',
      closedAt: json['closedAt'] != null
          ? DateTime.tryParse(json['closedAt'].toString())
          : null,
    );
  }
}

class CatalogInvalidateEvent {
  final String resourceType; // 'poll' | 'petition'

  const CatalogInvalidateEvent({required this.resourceType});

  factory CatalogInvalidateEvent.fromJson(Map<String, dynamic> json) {
    return CatalogInvalidateEvent(
      resourceType: json['resourceType']?.toString() ?? '',
    );
  }
}

class GroupMembershipRevokedEvent {
  final String groupId;

  const GroupMembershipRevokedEvent({required this.groupId});

  factory GroupMembershipRevokedEvent.fromJson(Map<String, dynamic> json) {
    return GroupMembershipRevokedEvent(
      groupId: json['groupId']?.toString() ?? '',
    );
  }
}

class SocketNotificationEvent {
  final String id;
  final String type;
  final String title;
  final String message;
  final String? entityType;
  final String? entityId;
  final DateTime? createdAt;

  const SocketNotificationEvent({
    required this.id,
    required this.type,
    required this.title,
    required this.message,
    this.entityType,
    this.entityId,
    this.createdAt,
  });

  factory SocketNotificationEvent.fromJson(Map<String, dynamic> json) {
    final related = json['relatedEntity'];
    String? entityType;
    String? entityId;
    if (related is Map<String, dynamic>) {
      entityType = related['entityType']?.toString();
      entityId = related['entityId']?.toString();
    }

    return SocketNotificationEvent(
      id: json['_id']?.toString() ?? json['id']?.toString() ?? '',
      type: json['type']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      message: json['message']?.toString() ?? '',
      entityType: entityType,
      entityId: entityId,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}

class SocketErrorEvent {
  final String code;

  const SocketErrorEvent({required this.code});

  factory SocketErrorEvent.fromJson(Map<String, dynamic> json) {
    return SocketErrorEvent(
      code: json['code']?.toString() ?? 'SOCKET_OPERATION_FAILED',
    );
  }
}
