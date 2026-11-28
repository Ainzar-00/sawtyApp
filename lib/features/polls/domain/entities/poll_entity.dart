class PollOptionEntity {
  final String id;
  final String text;

  const PollOptionEntity({
    required this.id,
    required this.text,
  });

  factory PollOptionEntity.fromJson(Map<String, dynamic> json) {
    return PollOptionEntity(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      text: json['text'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      '_id': id,
      'text': text,
    };
  }
}

class PollEntity {
  final String id;
  final String title;
  final String? description;
  final String createdBy;
  final List<PollOptionEntity> options;
  final String status; // 'draft' | 'pending' | 'published' | 'closed' | 'rejected' | 'suspended'
  final String visibility; // 'public' | 'groups' | 'private'
  final String resultVisibility; // 'immediate' | 'after_closure'
  final String voterVisibility; // 'public' | 'hidden'
  final List<String> targetGroups;
  final bool includeSubgroups;
  final DateTime? startAt;
  final DateTime endAt;
  final DateTime? closedAt;
  final int totalVotes;
  final bool aiGenerated;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PollEntity({
    required this.id,
    required this.title,
    this.description,
    required this.createdBy,
    required this.options,
    this.status = 'draft',
    this.visibility = 'public',
    this.resultVisibility = 'immediate',
    this.voterVisibility = 'hidden',
    this.targetGroups = const [],
    this.includeSubgroups = false,
    this.startAt,
    required this.endAt,
    this.closedAt,
    this.totalVotes = 0,
    this.aiGenerated = false,
    this.createdAt,
    this.updatedAt,
  });

  bool get isPublished => status == 'published';
  bool get isClosed => status == 'closed';
  bool get isDraft => status == 'draft';
  bool get isExpired => DateTime.now().isAfter(endAt);
  bool get isOpenForVoting => isPublished && !isExpired;
  bool get hasImmediateResults => resultVisibility == 'immediate';
  bool get hasResultsAfterClosure => resultVisibility == 'after_closure';
  bool get isVoterVisibilityHidden => voterVisibility == 'hidden';
  bool get isGroupPoll => visibility == 'groups';
  bool get isPrivatePoll => visibility == 'private';
  bool get isPublicPoll => visibility == 'public';

  Duration get timeRemaining {
    final diff = endAt.difference(DateTime.now());
    return diff.isNegative ? Duration.zero : diff;
  }

  PollEntity copyWith({
    String? id,
    String? title,
    String? description,
    String? createdBy,
    List<PollOptionEntity>? options,
    String? status,
    String? visibility,
    String? resultVisibility,
    String? voterVisibility,
    List<String>? targetGroups,
    bool? includeSubgroups,
    DateTime? startAt,
    DateTime? endAt,
    DateTime? closedAt,
    int? totalVotes,
    bool? aiGenerated,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return PollEntity(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      createdBy: createdBy ?? this.createdBy,
      options: options ?? this.options,
      status: status ?? this.status,
      visibility: visibility ?? this.visibility,
      resultVisibility: resultVisibility ?? this.resultVisibility,
      voterVisibility: voterVisibility ?? this.voterVisibility,
      targetGroups: targetGroups ?? this.targetGroups,
      includeSubgroups: includeSubgroups ?? this.includeSubgroups,
      startAt: startAt ?? this.startAt,
      endAt: endAt ?? this.endAt,
      closedAt: closedAt ?? this.closedAt,
      totalVotes: totalVotes ?? this.totalVotes,
      aiGenerated: aiGenerated ?? this.aiGenerated,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
