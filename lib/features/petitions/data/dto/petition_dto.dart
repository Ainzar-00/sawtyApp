import '../../domain/entities/petition_entity.dart';

class PetitionListResponseDto {
  final List<PetitionEntity> petitions;
  final int page;
  final int limit;
  final int? total;

  const PetitionListResponseDto({
    required this.petitions,
    required this.page,
    required this.limit,
    this.total,
  });

  factory PetitionListResponseDto.fromJson(Map<String, dynamic> json) {
    final rawPetitions = json['petitions'] as List<dynamic>? ?? [];
    final petitions = rawPetitions
        .map((p) => PetitionEntity.fromJson(p as Map<String, dynamic>))
        .toList();

    return PetitionListResponseDto(
      petitions: petitions,
      page: json['page'] as int? ?? 1,
      limit: json['limit'] as int? ?? 20,
      total: json['total'] as int?,
    );
  }
}
