class PetitionEntity {
  final String id;
  final String title;
  final String description;
  final String createdBy;
  final String status; // 'draft' | 'pending' | 'published' | 'closed' | 'rejected' | 'suspended'
  final String visibility; // 'public' | 'groups' | 'private'
  final List<String> targetGroups;
  final bool includeSubgroups;
  final DateTime? startAt;
  final DateTime? endAt;
  final DateTime? closedAt;
  final int targetSignatures;
  final int totalSignatures;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PetitionEntity({
    required this.id,
    required this.title,
    required this.description,
    required this.createdBy,
    this.status = 'draft',
    this.visibility = 'public',
    this.targetGroups = const [],
    this.includeSubgroups = false,
    this.startAt,
    this.endAt,
    this.closedAt,
    this.targetSignatures = 0,
    this.totalSignatures = 0,
    this.createdAt,
    this.updatedAt,
  });

  bool get isPublished => status == 'published';
  bool get isClosed => status == 'closed';
  bool get isDraft => status == 'draft';
  bool get hasEndDate => endAt != null;
  bool get isExpired => endAt != null && DateTime.now().isAfter(endAt!);
  bool get isOpenForSigning => isPublished && !isExpired;
  bool get isGroupPetition => visibility == 'groups';
  bool get isPublicPetition => visibility == 'public';

  bool get hasTarget => targetSignatures > 0;
  double get progressPercent {
    if (!hasTarget) return 0.0;
    return (totalSignatures / targetSignatures * 100.0).clamp(0.0, 100.0);
  }

  bool get targetReached => hasTarget && totalSignatures >= targetSignatures;

  Duration get timeRemaining {
    if (endAt == null) return Duration.zero;
    final diff = endAt!.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  PetitionEntity copyWith({
    String? id,
    String? title,
    String? description,
    String? createdBy,
    String? status,
    String? visibility,
    List<String>? targetGroups,
    bool? includeSubgroups,
    DateTime? startAt,
    DateTime? endAt,
    DateTime? closedAt,
    int? targetSignatures,
    int? totalSignatures,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PetitionEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      createdBy: createdBy ?? this.createdBy,
      status: status ?? this.status,
      visibility: visibility ?? this.visibility,
      targetGroups: targetGroups ?? this.targetGroups,
      includeSubgroups: includeSubgroups ?? this.includeSubgroups,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      closedAt: closedAt ?? this.closedAt,
      targetSignatures: targetSignatures ?? this.targetSignatures,
      totalSignatures: totalSignatures ?? this.totalSignatures,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory PetitionEntity.fromJson(Map<String, dynamic> json) {
    final createdByRaw = json['createdBy'];
    String createdById = '';
    if (createdByRaw is Map<String, dynamic>) {
      createdById = createdByRaw['_id'] as String? ?? createdByRaw['id'] as String? ?? '';
    } else if (createdByRaw is String) {
      createdById = createdByRaw;
    }

    final rawTargetGroups = json['targetGroups'] as List<dynamic>? ?? [];
    final targetGroupsList = rawTargetGroups.map((g) {
      if (g is Map<String, dynamic>) return g['_id'] as String? ?? '';
      return g.toString();
    }).toList();

    return PetitionEntity(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      createdBy: createdById,
      status: json['status'] as String? ?? 'draft',
      visibility: json['visibility'] as String? ?? 'public',
      targetGroups: targetGroupsList,
      includeSubgroups: json['includeSubgroups'] as bool? ?? false,
      startAt: json['startAt'] != null
          ? DateTime.tryParse(json['startAt'] as String)?.toLocal()
          : null,
      endAt: json['endAt'] != null
          ? DateTime.tryParse(json['endAt'] as String)?.toLocal()
          : null,
      closedAt: json['closedAt'] != null
          ? DateTime.tryParse(json['closedAt'] as String)?.toLocal()
          : null,
      targetSignatures: json['targetSignatures'] as int? ?? 0,
      totalSignatures: json['totalSignatures'] as int? ?? 0,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)?.toLocal()
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)?.toLocal()
          : null,
    );
  }
}
