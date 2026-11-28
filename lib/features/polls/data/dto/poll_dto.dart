import '../../domain/entities/poll_entity.dart';

class PollDto {
  final String id;
  final String title;
  final String? description;
  final String createdBy;
  final List<PollOptionDto> options;
  final String status;
  final String visibility;
  final String resultVisibility;
  final String voterVisibility;
  final List<String> targetGroups;
  final bool includeSubgroups;
  final DateTime? startAt;
  final DateTime endAt;
  final DateTime? closedAt;
  final int totalVotes;
  final bool aiGenerated;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  const PollDto({
    required this.id,
    required this.title,
    this.description,
    required this.createdBy,
    required this.options,
    required this.status,
    required this.visibility,
    required this.resultVisibility,
    required this.voterVisibility,
    required this.targetGroups,
    required this.includeSubgroups,
    this.startAt,
    required this.endAt,
    this.closedAt,
    required this.totalVotes,
    required this.aiGenerated,
    this.createdAt,
    this.updatedAt,
  });

  factory PollDto.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'] as List<dynamic>? ?? [];
    final optionsList = rawOptions
        .map((opt) => PollOptionDto.fromJson(opt as Map<String, dynamic>))
        .toList();

    final rawTargetGroups = json['targetGroups'] as List<dynamic>? ?? [];
    final targetGroupsList = rawTargetGroups.map((g) {
      if (g is Map<String, dynamic>) {
        return g['_id'] as String? ?? g['id'] as String? ?? '';
      }
      return g.toString();
    }).toList();

    final createdByRaw = json['createdBy'];
    String createdById = '';
    if (createdByRaw is Map<String, dynamic>) {
      createdById = createdByRaw['_id'] as String? ?? createdByRaw['id'] as String? ?? '';
    } else if (createdByRaw is String) {
      createdById = createdByRaw;
    }

    final endAtString = json['endAt'] as String?;
    final endAtDate = endAtString != null
        ? (DateTime.tryParse(endAtString)?.toLocal() ??
            DateTime.now().add(const Duration(days: 7)))
        : DateTime.now().add(const Duration(days: 7));

    return PollDto(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      title: json['title'] as String? ?? '',
      description: json['description'] as String?,
      createdBy: createdById,
      options: optionsList,
      status: json['status'] as String? ?? 'draft',
      visibility: json['visibility'] as String? ?? 'public',
      resultVisibility: json['resultVisibility'] as String? ?? 'immediate',
      voterVisibility: json['voterVisibility'] as String? ?? 'hidden',
      targetGroups: targetGroupsList,
      includeSubgroups: json['includeSubgroups'] as bool? ?? false,
      startAt: json['startAt'] != null
          ? DateTime.tryParse(json['startAt'] as String)?.toLocal()
          : null,
      endAt: endAtDate,
      closedAt: json['closedAt'] != null
          ? DateTime.tryParse(json['closedAt'] as String)?.toLocal()
          : null,
      totalVotes: json['totalVotes'] as int? ?? 0,
      aiGenerated: json['aiGenerated'] as bool? ?? false,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'] as String)?.toLocal()
          : null,
      updatedAt: json['updatedAt'] != null
          ? DateTime.tryParse(json['updatedAt'] as String)?.toLocal()
          : null,
    );
  }

  PollEntity toEntity() {
    return PollEntity(
      id: id,
      title: title,
      description: description,
      createdBy: createdBy,
      options: options.map((opt) => opt.toEntity()).toList(),
      status: status,
      visibility: visibility,
      resultVisibility: resultVisibility,
      voterVisibility: voterVisibility,
      targetGroups: targetGroups,
      includeSubgroups: includeSubgroups,
      startAt: startAt,
      endAt: endAt,
      closedAt: closedAt,
      totalVotes: totalVotes,
      aiGenerated: aiGenerated,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}

class PollOptionDto {
  final String id;
  final String text;

  const PollOptionDto({
    required this.id,
    required this.text,
  });

  factory PollOptionDto.fromJson(Map<String, dynamic> json) {
    return PollOptionDto(
      id: json['_id'] as String? ?? json['id'] as String? ?? '',
      text: json['text'] as String? ?? '',
    );
  }

  PollOptionEntity toEntity() {
    return PollOptionEntity(
      id: id,
      text: text,
    );
  }
}

class PollListResponseDto {
  final List<PollEntity> polls;
  final int page;
  final int limit;
  final int? total;

  const PollListResponseDto({
    required this.polls,
    required this.page,
    required this.limit,
    this.total,
  });

  factory PollListResponseDto.fromJson(Map<String, dynamic> json) {
    final rawPolls = json['polls'] as List<dynamic>? ?? [];
    final polls = rawPolls
        .map((p) => PollDto.fromJson(p as Map<String, dynamic>).toEntity())
        .toList();

    return PollListResponseDto(
      polls: polls,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? 20,
      total: json['total'] as int?,
    );
  }
}
